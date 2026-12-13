#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WAIT_TIMEOUT="${PROD_HEALTH_WAIT_TIMEOUT:-240}"
# Build each service separately: Compose/BuildKit may overlap image stages even
# with --parallel 1. Admin's Next.js build can exhaust memory on the VPS.
ROLLBACK_FILE="$ROOT_DIR/.docker-prod-rollback.yml"
ENV_FILE="${PROD_ENV_FILE:-$ROOT_DIR/.env.docker.prod}"
if [ ! -f "$ENV_FILE" ] && [ -f "$ROOT_DIR/.env" ]; then
  # Dokploy writes its Compose variables to .env in the deployed checkout.
  ENV_FILE="$ROOT_DIR/.env"
fi
if [ ! -f "$ENV_FILE" ]; then
  echo "production env file not found: set PROD_ENV_FILE or provide .env.docker.prod" >&2
  exit 1
fi

# Public/Links/NGL are hosted on Cloudflare Pages. Keep their Node containers
# opt-in as VPS fallbacks; they are not part of the normal production deploy.
ALL_SERVICES=(admin admin-cron notification-dispatch rag live-presence)
if [ "$#" -gt 0 ]; then
  TARGETS=("$@")
else
  TARGETS=("${ALL_SERVICES[@]}")
fi

compose() {
  docker compose \
    --env-file "$ENV_FILE" \
    -f "$ROOT_DIR/docker-compose.prod.yml" \
    "$@"
}

running_image() {
  local cid
  cid="$(compose ps -q "$1" 2>/dev/null | head -1)"
  [ -n "$cid" ] || return 0
  docker inspect --format '{{.Image}}' "$cid" 2>/dev/null || true
}

declare -A PREVIOUS_IMAGE=()
for svc in "${TARGETS[@]}"; do
  PREVIOUS_IMAGE["$svc"]="$(running_image "$svc")"
done

cleanup() {
  rm -f "$ROLLBACK_FILE"
}
trap cleanup EXIT

rollback() {
  # Database changes are forward-only. Never restart an old verifier or RAG,
  # or enable dispatch against the previous Admin.
  if [[ " ${TARGETS[*]} " == *" admin "* || " ${TARGETS[*]} " == *" rag "* ]]; then
    if ! compose stop notification-dispatch; then
      compose stop "${TARGETS[@]}" || return 1
      return 1
    fi
  fi
  local -a restore=()
  printf 'services:\n' >"$ROLLBACK_FILE"
  for svc in "${TARGETS[@]}"; do
    if [[ " ${TARGETS[*]} " == *" admin "* && "$svc" != admin ]]; then continue; fi
    case "$svc" in
      rag|rag-bootstrap|admin-migrate|admin-verify|notification-dispatch) continue ;;
    esac
    local image="${PREVIOUS_IMAGE[$svc]:-}"
    [ -n "$image" ] || continue
    if [ "$svc" = admin ]; then
      if ! compose run --rm --no-deps admin-verify; then
        compose stop "${TARGETS[@]}" || return 1
        return 1
      fi
    fi
    printf '  %s:\n    image: %s\n' "$svc" "$image" >>"$ROLLBACK_FILE"
    restore+=("$svc")
  done

  if [ "${#restore[@]}" -eq 0 ]; then
    # A previously running target may already have been replaced by the failed up.
    compose stop "${TARGETS[@]}" || return 1
    echo "no safe runtime rollback available; inspect services before retry" >&2
    return 1
  fi

  if docker compose \
    --env-file "$ENV_FILE" \
    -f "$ROOT_DIR/docker-compose.prod.yml" \
    -f "$ROLLBACK_FILE" \
    up -d --no-deps --no-build --wait --wait-timeout "$WAIT_TIMEOUT" "${restore[@]}"; then
    echo "restored ${restore[*]}; keep dispatch stopped until the forward rollout" >&2
  else
    echo "ROLLBACK DEGRADED: previous images did not become healthy either; prod needs manual attention" >&2
    compose ps >&2 || true
  fi

  return 1
}

for svc in "${TARGETS[@]}"; do
  case "$svc" in
    admin|rag|admin-cron|notification-dispatch|public|links|ngl)
      compose build admin-verify
      break
      ;;
  esac
done
for svc in "${TARGETS[@]}"; do
  compose build "$svc"
done

if ! compose up -d --no-build --wait --wait-timeout "$WAIT_TIMEOUT" "${TARGETS[@]}"; then
  compose ps || true
  compose logs --tail 50 "${TARGETS[@]}" || true
  rollback
fi

echo "deploy healthy: ${TARGETS[*]}"
