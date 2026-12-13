<div align="center">

# naufalrf-portfolio

**A multi-app portfolio platform with one content authority and focused public surfaces.**

Six standalone apps, four shared source packages, and cross-app E2E tooling—coordinated by a lightweight integration repository.

[![Runtime](https://img.shields.io/badge/runtime-per--app-f9f1e7?style=flat-square&logo=bun&logoColor=000000)](https://bun.sh)
[![Admin](https://img.shields.io/badge/admin-Next.js%2016-111111?style=flat-square&logo=nextdotjs)](https://nextjs.org)
[![Public](https://img.shields.io/badge/public-Astro%205-ff5d01?style=flat-square&logo=astro)](https://astro.build)
[![Messaging](https://img.shields.io/badge/messaging-SvelteKit%202-ff3e00?style=flat-square&logo=svelte)](https://svelte.dev)
[![Database](https://img.shields.io/badge/database-PostgreSQL%20%2B%20pgvector-4169e1?style=flat-square&logo=postgresql&logoColor=white)](https://www.postgresql.org)

[**Quick start**](#quick-start) · [**Architecture**](#architecture) · [**Apps**](#apps) · [**Commands**](#commands) · [**Operations**](#operations)

</div>

---

## Why

The platform keeps content, validation, and public API contracts in one place: `apps/admin`. Public-facing apps consume those APIs instead of opening their own database connections. The RAG service is the deliberate exception: it reads approved RAG data directly from PostgreSQL and coordinates with Admin through internal APIs.

- **One authority** — Admin owns portfolio content, public contracts, moderation, and operations.
- **Independent experiences** — portfolio, links, anonymous messages, live presence, and AI retrieval can evolve without sharing a frontend runtime.
- **Independent builds** — each app is a Git submodule with its own repository, lockfile, dependencies, and build.
- **Shared foundations** — TypeScript configuration, design tokens, HTTP helpers, and API contracts are copied into app repos; root copies support cross-app tooling.
- **Clear boundaries** — browser apps never access the database directly; realtime presence stays ephemeral; RAG has an explicitly limited data role.

## Architecture

```text
public-astro ─┐
links-astro ──┼──▶ admin APIs ───▶ PostgreSQL + pgvector
ngl-svelte ───┘         ▲                  ▲
                         │                  │
                 rag-service ───────────────┘

public-astro ──▶ Admin RAG proxy ──▶ rag-service

public-astro ─┐
links-astro ──┼──▶ live-presence (ephemeral WebSocket state)
ngl-svelte ───┘
```

## Quick start

```sh
# Clone the integration repo and all six pinned app repos.
git clone --recurse-submodules https://github.com/naufalrf4/portfolio-nopal.git
cd portfolio-nopal

# Install root-only E2E/shared tooling, then each app from its own lockfile.
bun install
bun run install:apps

# Copy the local configuration needed for the apps you will run.
cp apps/admin/.env.example apps/admin/.env.local
cp apps/public-astro/.env.example apps/public-astro/.env
cp apps/links-astro/.env.example apps/links-astro/.env
cp apps/ngl-svelte/.env.example apps/ngl-svelte/.env
cp apps/live-presence/.env.example apps/live-presence/.env
cp apps/rag-service/.env.example apps/rag-service/.env

# Run the local multi-app stack.
bun run dev:all
```

To work on one surface, run its local command instead:

```sh
cd apps/public-astro && bun run dev
```

Never commit real credentials.

## Apps

| Surface | Path | Stack | Port | Responsibility |
|---|---|---|:---:|---|
| Public portfolio | `apps/public-astro` | Astro + React | 3000 | Portfolio, SEO, booking, guestbook, AI chat entrypoint |
| Admin | `apps/admin` | Next.js | 3001 | Content authority, CMS, dashboard, public and internal APIs; owns seed data |
| Links | `apps/links-astro` | Astro + React | 3002 | Link-in-bio profile |
| Anonymous messages | `apps/ngl-svelte` | SvelteKit | 3003 | Turnstile-protected anonymous messaging |
| RAG service | `apps/rag-service` | Bun + Hono | 3005 | Retrieval, embeddings, grounding, AI workflows |
| Live presence | `apps/live-presence` | Bun WebSocket | 3006 | Ephemeral presence and cursor state |

## Standalone service repositories

Every app under `apps/*` is an independent Git submodule. Admin, RAG, and Live Presence source repos publish immutable GHCR images; the Astro/Svelte apps deploy independently to Cloudflare Pages. [`portfolio-deploy`](https://github.com/naufalrf4/portfolio-deploy) owns the image-only VPS Compose stack. Runtime connections remain Admin↔RAG on private APIs, RAG↔Postgres for approved retrieval work, and browser↔Presence over WebSocket. Root owns only cross-app tooling, shared integration packages, and pinned app references.

## Commands

```sh
# Development and builds
bun run dev:all
cd apps/admin && bun run build

# Install app dependencies once, independently per repository
bun run install:apps
bun run install:apps admin

# Build only the app you changed
bun run build:admin
bun run build:public
bun run build:links
bun run build:ngl
bun run build:rag
bun run build:all       # explicit sequential build of all buildable apps

# Quality gates
bun run lint:admin
bun run lint:ngl
bun run typecheck:admin
bun run typecheck:ngl
bun run typecheck:rag
bun run test:e2e
bun run test:e2e:specs       # services must already be running
bash scripts/test-prod-rollback.sh  # Docker stub, no daemon required

# Local database lifecycle
bun run docker:dev
bun run docker:dev:down
bun run docker:dev:migrate
bun run docker:dev:seed
bun run reset:seed
```

App-specific verification remains available where applicable:

```sh
cd apps/admin && bun run lint && bun run typecheck && bun run build
cd apps/public-astro && bun run build
cd apps/links-astro && bun run build
cd apps/ngl-svelte && bun run lint && bun run check && bun run build
cd apps/rag-service && bun run typecheck && bun test && bun run build
```

## Workspace layout

```text
apps/                 pinned standalone application repositories
packages/             root copies for E2E and integration tooling
apps/admin/data/      Admin-owned seed and RAG-ingest content
e2e/                  Cross-app API and browser checks (see e2e/README.md)
scripts/              Docker and deployment orchestration
```

## Operations

### Data and service boundaries

- `apps/admin` is the content and API authority.
- `public-astro`, `links-astro`, and `ngl-svelte` are API-only consumers; they must not access PostgreSQL directly.
- `rag-service` is an approved PostgreSQL actor for RAG responsibilities and may use Admin internal APIs for coordination.
- `live-presence` holds only in-memory, elapsed-time state.

### Deployment

Cloudflare Pages publishes Public, Links and NGL independently from their own repositories. A direct upload does not update Git. Before the next push to Public `main`, include the [responsive chat launcher](https://github.com/naufalrf4/portfolio-public/commit/9abcb743f66f526d8b1bbc472c23627f742cf7d0) or an equivalent fix. Otherwise the automatic build can replace the working upload with the older behavior.

Dokploy at `cloud.nrflabs.net` deploys immutable GHCR images from `portfolio-deploy/main` using `docker-compose.yml`. Auto-deploy is enabled. This repository's `docker-compose.prod.yml` and helper scripts are for manual local rehearsal. The development reset uses a shared login and cannot establish runtime privilege separation. Presence stays under the Admin domain.

#### Database role cutover

The [deployment role-split patch](docker/portfolio-deploy-role-split.patch) targets [portfolio-deploy at b008ff3](https://github.com/naufalrf4/portfolio-deploy/tree/b008ff3b9fe869dba6dce198a2cb1468e0dc85db). Review its Compose file, environment example, migration helper and rollback script together. **Dokploy auto-deploys `portfolio-deploy/main`. Keep the patch off that branch until the database and release gates pass.** This repository's build-based Compose file is separate from the Dokploy stack.

**1. Agree on the interruption.** Get owner approval for the role change, ownership, grants, credentials, maintenance window, notification delay and promotion. Require a successful isolated restore of an approved backup and an inventory of the actual target. The lab cannot establish either.

The `dispatch` profile controls one sidecar. Its [Admin cron endpoint](https://github.com/naufalrf4/portfolio-admin/blob/11d894eef61eb81fc596d2eed5df496518de4803/src/app/api/cron/dispatch-notifications/route.ts) processes Telegram and Web Push from `notification_outbox` and email, Calendar and RAG from `integration_outbox`. Pausing it delays **all five**, including pending confirmations and cancellations. Set a maximum pause and an alternative way to monitor time-sensitive messages. If the delay is unacceptable, postpone cutover. Explicitly stop the existing sidecar and any other cron callers before handoff or rollback. Wait for in-flight requests to finish. Disabling a [Compose profile](https://docs.docker.com/compose/how-tos/profiles/) alone does not stop a running container, block a direct cron call or prevent an explicitly targeted service from starting.

**2. Rehearse before publication.** Use a disposable local Docker daemon with a Unix socket. From a clean checkout with both submodules initialized, build local candidates with fixture values. The [test](scripts/test-db-cutover.sh) uses an internal network, generated logins and no published ports. It checks the candidate and previous Admin, both RAG contracts, isolated migration and the five dispatch attempts without provider credentials.

```bash
set -euo pipefail
previous=89c7949bda843e16bdf7f4b47a0b7845b4e6574f
docker pull "ghcr.io/naufalrf4/portfolio-admin:$previous"
docker pull "ghcr.io/naufalrf4/portfolio-admin-migrator:$previous"
docker pull ghcr.io/naufalrf4/portfolio-rag:00444f8ecc8ce88fd5177ac376c3e55c76c63eed
docker pull pgvector/pgvector:0.8.2-pg17-bookworm
docker build --target prod -t local/portfolio-admin:lab --build-arg ADMIN_R2_ACCOUNT_ID=fixture --build-arg ADMIN_R2_BUCKET_NAME=fixture apps/admin
docker build --target migrator -t local/portfolio-admin-migrator:lab apps/admin
docker build --target prod -t local/portfolio-rag:lab apps/rag-service
bash scripts/test-db-cutover.sh local/portfolio-admin:lab local/portfolio-admin-migrator:lab local/portfolio-rag:lab
```

**3. Verify published images and repeat.** The [Admin](https://github.com/naufalrf4/portfolio-admin/blob/11d894eef61eb81fc596d2eed5df496518de4803/.github/workflows/image.yml) and [RAG](https://github.com/naufalrf4/portfolio-rag/blob/e2c6b469773b0896f5465d48481ed46b905cb130/.github/workflows/image.yml) workflows build PRs with registry pushes disabled. Their [build records](https://docs.docker.com/build/ci/github-actions/build-summary/) cannot be pulled as images. A push to the respective app's main branch or an authorized manual workflow run can publish GHCR tags. The current manual workflows also move the mutable `main` tag, even for a branch build. Treat a manual run as a release requiring owner approval. A reviewer can inspect the local candidates, migration journal and unrendered template without publishing anything. The earlier `89c7949` migrator lacks the required preflight and role commands. Never pair it with the proposed stack. Wait for approved releases, verify all three registry manifests against the builds and record their digests. Use the same full published SHA for Admin and its migrator. Never substitute a floating tag or local image ID.

Set `ADMIN_SHA` and `RAG_SHA` from the published releases. Set `DEPLOY_CHECKOUT` to a separate clean checkout of the reviewed deployment commit. Run on the same lab daemon with the previous images already pulled.

```bash
set -euo pipefail
: "${ADMIN_SHA:?published Admin SHA required}" "${RAG_SHA:?published RAG SHA required}"
: "${DEPLOY_CHECKOUT:?separate clean portfolio-deploy checkout required}"
[[ $ADMIN_SHA =~ ^[0-9a-f]{40}$ && $RAG_SHA =~ ^[0-9a-f]{40}$ ]]
[[ $(git -C "$DEPLOY_CHECKOUT" rev-parse HEAD) == b008ff3b9fe869dba6dce198a2cb1468e0dc85db ]]
[[ -z $(git -C "$DEPLOY_CHECKOUT" status --porcelain) ]]
images=("ghcr.io/naufalrf4/portfolio-admin:$ADMIN_SHA" "ghcr.io/naufalrf4/portfolio-admin-migrator:$ADMIN_SHA" "ghcr.io/naufalrf4/portfolio-rag:$RAG_SHA")
for image in "${images[@]}"; do
  docker buildx imagetools inspect "$image"
  docker pull "$image"
done
bash scripts/test-db-cutover.sh "${images[@]}"
sed -e "s/__ADMIN_SHA__/$ADMIN_SHA/g" -e "s/__RAG_SHA__/$RAG_SHA/g" \
  docker/portfolio-deploy-role-split.patch | git -C "$DEPLOY_CHECKOUT" apply -
bash "$DEPLOY_CHECKOUT/scripts/validate-image-pins.sh"
docker compose --env-file "$DEPLOY_CHECKOUT/.env.example" -f "$DEPLOY_CHECKOUT/docker-compose.yml" --profile dispatch config --quiet
```

**4. Prepare the database before automatic startup.** During the approved window, freeze promotion and stop dispatch, cron, Admin, RAG and old sessions. Follow the [Admin handoff](https://github.com/naufalrf4/portfolio-admin/blob/11d894eef61eb81fc596d2eed5df496518de4803/README.md#handoff-from-one-shared-owner-at-0018). The DBA must restrict the network, revoke PUBLIC CONNECT, close legacy access and transfer only approved objects. A different baseline or draft `0025` requires review. Keep runtime CONNECT revoked until grants pass isolation checks.

On the approved maintenance host, set `DEPLOY_CHECKOUT` to the reviewed candidate and `PROTECTED_ENV` to the operator-supplied file with the six role and password inputs in [.env.docker.prod.example](.env.docker.prod.example). Encode passwords once. Leave `dispatch` off. Run each job separately. The combined migration helper cannot pause for first-time grants.

```bash
set -euo pipefail
: "${DEPLOY_CHECKOUT:?reviewed candidate checkout required}" "${PROTECTED_ENV:?protected environment file required}"
[[ -r "$PROTECTED_ENV" ]]
candidate=(docker compose --env-file "$PROTECTED_ENV" -f "$DEPLOY_CHECKOUT/docker-compose.yml")
"${candidate[@]}" pull admin-preflight rag-bootstrap admin-migrate admin-verify
"${candidate[@]}" run --rm --no-deps admin-preflight bun run db:preflight --isolated-cutover
"${candidate[@]}" run --rm --no-deps rag-bootstrap
"${candidate[@]}" run --rm --no-deps admin-migrate
```

Stop for the DBA to apply reviewed object grants and disconnect. Run `"${candidate[@]}" run --rm --no-deps admin-verify bun run db:verify --isolated-cutover`. Only after that passes, grant CONNECT directly to the two runtime logins without grant options. Keep PUBLIC revoked. Run `"${candidate[@]}" run --rm --no-deps admin-verify` and the Admin README probes as each login. Require all 29 migrations through `0028` and verified runtime privileges. The previous verifier rejects this journal with `AHEAD`.

**5. Promote and monitor.** Only after verification and approval may the candidate reach `portfolio-deploy/main`. Dokploy then starts the [ordered jobs](https://docs.docker.com/compose/how-tos/startup-order/) before the runtimes. Verify running digests, both health checks, an Admin database read and the RAG ingest contract. Old RAG also answers health. Enable the `dispatch` profile separately, confirm exactly one caller and compare these counts before and after resumption on schema 29. Do not log payloads.

```sql
SELECT channel AS delivery, status, count(*), min("createdAt") AS oldest
FROM public.notification_outbox WHERE status <> 'sent' GROUP BY channel, status
UNION ALL
SELECT event_type, status, count(*), min(created_at)
FROM public.integration_outbox WHERE status <> 'sent' GROUP BY event_type, status
ORDER BY 1, 2;
```

Confirm each pending backlog drains and review failed or dead deliveries. The notification worker claims pending rows only. Review failed Telegram and Web Push deliveries individually before manual retry. Integration failures retry with backoff until dead. Investigate stalled processing leases and possible duplicate sends before replay. Leave queue rows intact.

**Rollback.** Before ownership or schema changes, abort and retain the previous deployment. If connection permissions changed, restore only the reviewed previous access before resuming it. Once ownership transfer starts, keep clients stopped on failure. After migration, stop dispatch and leave the profile disabled, including during Admin rollback. Pause booking mutations and manual or full ingestion until the current Admin exporter and queued Calendar workflow are restored. Keep the approved notification workaround active. Run the current verifier, then change only the Admin runtime pin to the tested `89c7949bda843e16bdf7f4b47a0b7845b4e6574f`. Retain restricted logins, current RAG and bootstrap, new migrator, verifier and schema. Check Admin reads again. Reverting the full deployment restores a verifier that reports `AHEAD`. If verification or the old Admin fails, keep traffic closed and escalate for reviewed recovery. The manual helper stops the requested targets when it has no safe rollback image. Confirm their state before retrying.

### Time

Server-decided calendar behavior is pinned to `Asia/Jakarta` in application code, database sessions, containers, and deployment scripts. Visitor timezone telemetry intentionally remains visitor-local.

## Documentation

- [AGENTS.md](AGENTS.md) — repository rules and operational constraints
- [DESIGN.md](DESIGN.md) — cross-app visual contract
- [.context/README.md](.context/README.md) — durable architecture and workflow context
- [PROGRESS.md](PROGRESS.md) — project timeline and current discoveries

## License

Private project. All rights reserved.
