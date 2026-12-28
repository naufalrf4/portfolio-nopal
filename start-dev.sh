#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

for app in admin public-astro 3d-astro links-astro ngl-svelte rag-service; do
  if [[ ! -d "$ROOT_DIR/apps/$app/node_modules" ]]; then
    echo "Dependencies are missing in apps/$app; run 'bun run install:apps' from the repo root." >&2
    exit 1
  fi
done

# Keep explicit local overrides and include both loopback forms for each frontend.
local_origins="http://localhost:3000,http://127.0.0.1:3000,http://localhost:3002,http://127.0.0.1:3002,http://localhost:3003,http://127.0.0.1:3003,http://localhost:3007,http://127.0.0.1:3007"
# Startup order matters: admin + rag first (data/api providers), then consumers.
providers=(
  "admin|$ROOT_DIR/apps/admin|bun run dev|http://localhost:3001"
  "rag|$ROOT_DIR/apps/rag-service|bun run dev|http://localhost:3005/health"
  "presence|$ROOT_DIR/apps/live-presence|bun run dev|http://localhost:3006"
  "links|$ROOT_DIR/apps/links-astro|bun run dev|http://localhost:3002"
  "ngl|$ROOT_DIR/apps/ngl-svelte|bun run dev|http://localhost:3003"
  "public|$ROOT_DIR/apps/public-astro|bun run dev|http://localhost:3000"
  "3d|$ROOT_DIR/apps/3d-astro|ADMIN_API_URL=http://127.0.0.1:3001 PUBLIC_CURSOR_WS_URL=ws://127.0.0.1:3006/ws bun run dev --ignore-lock|http://127.0.0.1:3007"
)

pids=()

cleanup() {
  for pid in "${pids[@]:-}"; do
    if kill -0 "$pid" 2>/dev/null; then
      kill "$pid" 2>/dev/null || true
    fi
  done
  wait || true
}

trap cleanup EXIT INT TERM

start_service() {
  local name="$1" workdir="$2" command="$3"
  (
    cd "$workdir"
    if [[ "$name" == presence ]]; then
      export ALLOWED_ORIGINS="${ALLOWED_ORIGINS:-$local_origins}"
    fi
    bash -o pipefail -lc "$command" 2>&1 | sed "s/^/[$name] /"
  ) &
  pids+=("$!")
}

wait_ready() {
  local name="$1" url="$2"
  local attempts=60
  for ((i = 0; i < attempts; i++)); do
    if curl -s -o /dev/null --max-time 2 "$url" 2>/dev/null; then
      echo "[dev] $name ready ($url)"
      return 0
    fi
    sleep 1
  done
  echo "[dev] $name did not become ready after ${attempts}s; continuing" >&2
  return 1
}

for service in "${providers[@]}"; do
  IFS='|' read -r name workdir command health <<<"$service"
  start_service "$name" "$workdir" "$command"
  if [[ "$name" == "admin" || "$name" == "rag" ]]; then
    wait_ready "$name" "$health" || true
  else
    sleep 1
  fi
done

wait
