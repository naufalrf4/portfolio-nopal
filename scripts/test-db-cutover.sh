#!/usr/bin/env bash
# Rehearse only on a local Docker daemon. No external DB input, bind mount or published port.
set -euo pipefail
if [[ $# != 2 ]]; then
  echo "usage: bash scripts/test-db-cutover.sh NEW_MIGRATOR_IMAGE NEW_RAG_IMAGE" >&2
  exit 2
fi
endpoint="$(docker context inspect --format '{{.Endpoints.docker.Host}}')"
[[ "$endpoint" == unix://* ]] || { echo 'Use a local Docker socket.' >&2; exit 2; }
migrator="$1"
rag="$2"
previous=89c7949bda843e16bdf7f4b47a0b7845b4e6574f
old_migrator="ghcr.io/naufalrf4/portfolio-admin-migrator:$previous"
old_admin="ghcr.io/naufalrf4/portfolio-admin:$previous"
old_rag=ghcr.io/naufalrf4/portfolio-rag:00444f8ecc8ce88fd5177ac376c3e55c76c63eed
pg=pgvector/pgvector:0.8.2-pg17-bookworm
for image in "$migrator" "$rag" "$old_migrator" "$old_admin" "$old_rag" "$pg"; do
  docker image inspect --format '{{.Id}}' "$image"
done
work="$(mktemp -d)"
net="portfolio-test-$(openssl rand -hex 8)"
db="$net-db"
admin="$net-admin"
service="$net-rag"
cleanup() {
  docker rm -fv "$service" "$admin" "$db" >/dev/null 2>&1 || true
  docker network rm "$net" >/dev/null 2>&1 || true
  rm -rf -- "$work"
}
trap cleanup EXIT
docker network create --internal "$net" >/dev/null
run() { docker run --pull=never --rm --network "$net" "$@"; }
sql() { docker exec -i "$db" psql -XqAt -v ON_ERROR_STOP=1 -U postgres -d cutover_test "$@"; }
reject() {
  local expected="$1"
  shift
  if "$@" >"$work/failure" 2>&1 || ! grep -Fq "$expected" "$work/failure"; then
    echo "Expected failure containing $expected" >&2
    exit 1
  fi
  echo "Rejected as expected: $expected"
}
legacy_key="$(openssl rand -hex 20)"
owner_key="$(openssl rand -hex 20)"
admin_key="$(openssl rand -hex 20)"
rag_key="$(openssl rand -hex 20)"
POSTGRES_PASSWORD="$(openssl rand -hex 20)"
ADMIN_INTERNAL_API_TOKEN="$(openssl rand -hex 20)"
RAG_INGEST_SERVICE_TOKEN="$(openssl rand -hex 20)"
NEXTAUTH_SECRET="$(openssl rand -hex 32)"
export POSTGRES_PASSWORD ADMIN_INTERNAL_API_TOKEN RAG_INGEST_SERVICE_TOKEN NEXTAUTH_SECRET
export LEGACY_ROLE=fixture_old MIGRATION_ROLE=fixture_migrate ADMIN_APP_ROLE=fixture_admin RAG_APP_ROLE=fixture_rag
export DATABASE_URL="postgres://fixture_migrate:$owner_key@db:5432/cutover_test"
legacy_url="postgres://fixture_old:$legacy_key@db:5432/cutover_test"
owner_job() {
  run -e DATABASE_URL -e LEGACY_ROLE -e MIGRATION_ROLE -e ADMIN_APP_ROLE -e RAG_APP_ROLE "$migrator" bun run "$1"
}
run -d --name "$db" --network-alias db -e POSTGRES_PASSWORD -e POSTGRES_DB=cutover_test "$pg" >/dev/null
for attempt in {1..60}; do
  if docker exec "$db" pg_isready -h 127.0.0.1 -U postgres -d cutover_test >/dev/null; then break; fi
  sleep 0.5
done
sql <<SQL
SELECT version();
CREATE EXTENSION vector;
SELECT extversion FROM pg_extension WHERE extname='vector';
CREATE ROLE fixture_old LOGIN PASSWORD '$legacy_key';
CREATE ROLE fixture_migrate LOGIN PASSWORD '$owner_key';
CREATE ROLE fixture_admin LOGIN PASSWORD '$admin_key';
CREATE ROLE fixture_rag LOGIN PASSWORD '$rag_key';
REVOKE CONNECT ON DATABASE cutover_test FROM PUBLIC;
GRANT CREATE, CONNECT ON DATABASE cutover_test TO fixture_old, fixture_migrate;
GRANT CREATE ON SCHEMA public TO fixture_old, fixture_migrate;
CREATE TABLE public.unrelated(id int);
ALTER TABLE public.unrelated OWNER TO fixture_old;
SQL

# Reproduce the shared-owner baseline using the actual previous release.
DATABASE_URL="$legacy_url" run -e DATABASE_URL "$old_migrator" bun run db:migrate
DATABASE_URL="$legacy_url" run -e DATABASE_URL "$old_migrator" bun run db:verify
reject 'permission denied for schema drizzle' owner_job db:preflight
sql -c 'ALTER TYPE public."BookingStatus" OWNER TO postgres'
DATABASE_URL="$legacy_url" reject 'unexpected owner' owner_job db:ownership-plan
sql -c 'ALTER TYPE public."BookingStatus" OWNER TO fixture_old'
DATABASE_URL="$legacy_url" owner_job db:ownership-plan >"$work/ownership.sql"
echo "Proposed transfers: $(grep -c '^ALTER ' "$work/ownership.sql")"
if grep -Eq 'unrelated|REASSIGN OWNED|ALTER DATABASE|ALTER EXTENSION' "$work/ownership.sql"; then exit 1; fi
sql --single-transaction -f - <"$work/ownership.sql"
[[ "$(sql -c "SELECT tableowner FROM pg_tables WHERE schemaname='public' AND tablename='unrelated'")" == fixture_old ]]
sql -c 'ALTER ROLE fixture_old NOLOGIN'
owner_job db:preflight
RAG_DATABASE_URL="$DATABASE_URL" run -e RAG_DATABASE_URL "$rag" bun run dist/db-bootstrap.js
owner_job db:migrate
reject 'AHEAD' run -e DATABASE_URL "$old_migrator" bun run db:verify
reject 'need CONNECT' owner_job db:verify
sql -c 'GRANT CONNECT ON DATABASE cutover_test TO fixture_admin, fixture_rag'
reject 'needs SELECT, INSERT and UPDATE' owner_job db:verify
sql -c 'REVOKE CONNECT ON DATABASE cutover_test FROM fixture_admin, fixture_rag'
owner_job db:role-plan >"$work/grants.sql"
sql --single-transaction -f - <"$work/grants.sql"
sql -c 'GRANT CONNECT ON DATABASE cutover_test TO fixture_admin, fixture_rag'
owner_job db:verify
# Repeat the automatic jobs after the manually gated first migration.
owner_job db:preflight
RAG_DATABASE_URL="$DATABASE_URL" run -e RAG_DATABASE_URL "$rag" bun run dist/db-bootstrap.js
owner_job db:migrate
owner_job db:verify
sql -c "INSERT INTO public.projects(id,title,slug,summary,description,category,\"updatedAt\") VALUES ('test','test','fixture-project','s','d','test',now())"

# Exercise the real previous Admin and both RAG images against the migrated DB.
DATABASE_URL="postgres://fixture_admin:$admin_key@db:5432/cutover_test" run -d --name "$admin" --network-alias admin \
  -e DATABASE_URL -e ADMIN_INTERNAL_API_TOKEN -e NEXTAUTH_SECRET -e AUTH_TRUST_HOST=true "$old_admin" >/dev/null
docker exec "$admin" node -e '
  (async () => {
    for(let retry=0;retry<40;retry++){
      const res=await fetch("http://127.0.0.1:3001/api/v1/public/projects").catch(()=>null);
      if (res?.ok && (await res.text()).includes("fixture-project")) return;
      await new Promise(resolve=>setTimeout(resolve,500));
    }
    throw Error("Previous Admin could not read projects");
  })();'
echo 'Previous Admin reads schema 28 with the restricted login.'
export RAG_DATABASE_URL="postgres://fixture_rag:$rag_key@db:5432/cutover_test"
for image in "$old_rag" "$rag"; do
  run -d --name "$service" -e RAG_DATABASE_URL -e RAG_INGEST_SERVICE_TOKEN -e ADMIN_INTERNAL_API_TOKEN \
    -e ADMIN_API_URL=http://admin:3001 "$image" >/dev/null
  docker exec "$service" bun -e '
    const old=process.argv[1]==="old";
    const url="http://127.0.0.1:3005";
    for(let retry=0;retry<30;retry++){
      if ((await fetch(url+"/health").catch(()=>null))?.ok) break;
      await Bun.sleep(300);
    }
    const send=async(type,expected)=>{
      const result=await fetch(url+"/ingest",{method:"POST",
        headers:{"Content-Type":"application/json","X-Service-Token":process.env.RAG_INGEST_SERVICE_TOKEN,
          "Idempotency-Key":"cutover-"+type},
        body:JSON.stringify({type,sourceType:"project",documentId:"fixture-missing",sourceRevision:"2026-01-01T00:00:00.000Z"})});
      const body=await result.json();
      console.log(process.argv[1],type,result.status,body.error?.code??"ok");
      if (result.status!==expected || (expected===200 && !body.success)) throw Error("Unexpected ingestion result");
    };
    if (old) {
      await send("project",400);
      await send("project",400);
    }
    await send("delete",old?400:200);
    if (!old) await send("delete",200);
  ' "$(if [ "$image" = "$old_rag" ]; then echo old; else echo current; fi)"
  docker rm -f "$service" >/dev/null
done
[[ "$(sql -c "SELECT count(*) FROM rag.ingestion_runs WHERE trigger_type='project' AND status='failed' AND idempotency_key IS NULL")" == 2 ]]
[[ "$(sql -c "SELECT count(*) FROM rag.ingestion_runs WHERE idempotency_key='cutover-delete' AND status='completed'")" == 1 ]]
[[ "$(sql -c "SELECT count(*) FROM rag.documents WHERE source_ref='fixture-missing' AND status='deleted'")" == 1 ]]
owner_job db:verify
echo 'Image cutover passed. Old RAG ignored the key twice and rejected deletion. Keep current RAG on rollback.'
