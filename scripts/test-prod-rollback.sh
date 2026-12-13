#!/usr/bin/env bash
# Simulate the manual helper in a blank checkout. Never call a real Docker daemon.
set -euo pipefail
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir "$work/scripts"
scripts="$(cd "$(dirname "$0")" && pwd)"
cp "$scripts/docker-prod-up.sh" "$work/scripts/"
if [[ -f "$scripts/validate-image-pins.sh" ]]; then
  cp "$scripts/validate-image-pins.sh" "$work/scripts/"
  cp "$scripts/../docker-compose.yml" "$work/"
fi
export PROD_ENV_FILE="$work/test.env" TRACE="$work/trace" PATH="$work:$PATH" PROD_HEALTH_WAIT_TIMEOUT=240
: > "$PROD_ENV_FILE"
cat > "$work/docker" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
if [[ $1 == inspect ]]; then echo "sha256:previous-${!#}"; exit 0; fi
[[ $1 == compose ]] || exit 90
shift
while [[ $1 == --env-file || $1 == -f || $1 == --profile ]]; do shift 2; done
echo "$*" >> "$TRACE"
case "$1" in
  ps)
    if [[ ${2:-} == -q ]]; then
      if [[ " $PREVIOUS " == *" $3 "* ]]; then echo "$3"; fi
    elif [[ ${FAIL_PS:-0} == 1 ]]; then exit 9; fi ;;
  up)
    # Initial health gate always fails. Only an explicit no-deps rollback succeeds.
    [[ " $* " == *" --no-deps "* ]] || exit 8 ;;
  run) [[ ${FAIL_VERIFY:-0} == 0 ]] || exit 7 ;;
  stop) if [[ $2 == notification-dispatch && ${FAIL_DISPATCH:-0} == 1 ]]; then exit 6; fi ;;
esac
STUB
chmod +x "$work/docker"
[[ "$(command -v docker)" == "$work/docker" ]]

failed_rollout() {
  : > "$TRACE"
  if bash "$work/scripts/docker-prod-up.sh" "$@" > "$work/output" 2>&1; then
    echo "Failed rollout returned success" >&2
    exit 1
  fi
  [[ ! -e "$work/.docker-prod-rollback.yml" ]]
}

PREVIOUS='' failed_rollout admin rag
grep -Fx 'stop admin rag' "$TRACE"
PREVIOUS=rag failed_rollout rag
grep -Fx 'stop rag' "$TRACE"
PREVIOUS=rag FAIL_PS=1 failed_rollout rag
grep -Fx 'stop rag' "$TRACE"
PREVIOUS='admin rag' failed_rollout admin rag notification-dispatch
grep -Fx 'stop notification-dispatch' "$TRACE"
grep -Fx 'run --rm --no-deps admin-verify' "$TRACE"
grep -E '^up -d --no-deps --no-build --wait --wait-timeout [0-9]+ admin$' "$TRACE"
PREVIOUS=admin FAIL_VERIFY=1 failed_rollout admin
grep -Fx 'run --rm --no-deps admin-verify' "$TRACE"
grep -Fx 'stop admin' "$TRACE"
if grep -q '^up .*--no-deps' "$TRACE"; then exit 1; fi
PREVIOUS=admin FAIL_DISPATCH=1 failed_rollout admin
grep -Fx 'stop admin' "$TRACE"
if grep -q '^up .*--no-deps' "$TRACE"; then exit 1; fi
echo 'Rollback simulations passed.'
