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

Dokploy at `cloud.nrflabs.net` deploys immutable GHCR images from `portfolio-deploy/main` using `docker-compose.yml`. Auto-deploy is enabled. This repository's `docker-compose.prod.yml` and helper scripts are for manual local rehearsal. The development reset uses a shared login and cannot establish runtime privilege separation. Presence stays under the Admin domain.

#### Database role cutover

The [image-only Compose template](docker/portfolio-deploy-role-split.patch) targets [portfolio-deploy at b008ff3](https://github.com/naufalrf4/portfolio-deploy/tree/b008ff3b9fe869dba6dce198a2cb1468e0dc85db). **Keep it off the auto-deploy branch during preparation.** Owner approval is required for the role transition, object ownership, grants, credentials, maintenance window and eventual promotion. A successful restore of an approved backup in isolation is still required. The fixture below cannot establish the live journal or prove backup recovery.

**1. Verify release images.** PR builds produce [build records](https://docs.docker.com/build/ci/github-actions/build-summary/). The [Admin](https://github.com/naufalrf4/portfolio-admin/blob/492338d6c1f75910be5fd2c72b55f17da74cbe81/.github/workflows/image.yml) and [RAG](https://github.com/naufalrf4/portfolio-rag/blob/42d0acf37070dcf0e8a04523c6b0002578b6997e/.github/workflows/image.yml) workflows skip registry pushes for pull requests. Wait for approved application releases and their successful registry publications. Use the full **published** Git SHAs. The Admin runtime and migrator must come from the same release. Do not use a PR SHA, a floating tag or a local image ID for promotion.

From this repository, set `DEPLOY_CHECKOUT` to a clean, separate checkout at the reviewed base. The following Bash commands only inspect manifests and prepare a local diff. Record the manifest digests and reconcile them with the published builds.

```bash
set -euo pipefail
[[ $ADMIN_SHA =~ ^[0-9a-f]{40}$ && $RAG_SHA =~ ^[0-9a-f]{40}$ ]]
[[ $(git -C "$DEPLOY_CHECKOUT" rev-parse HEAD) == b008ff3b9fe869dba6dce198a2cb1468e0dc85db ]]
[[ -z $(git -C "$DEPLOY_CHECKOUT" status --porcelain) ]]
for image in "portfolio-admin:$ADMIN_SHA" "portfolio-admin-migrator:$ADMIN_SHA" "portfolio-rag:$RAG_SHA"; do
  docker buildx imagetools inspect "ghcr.io/naufalrf4/$image"
done
sed -e "s/__ADMIN_SHA__/$ADMIN_SHA/g" -e "s/__RAG_SHA__/$RAG_SHA/g" \
  docker/portfolio-deploy-role-split.patch | git -C "$DEPLOY_CHECKOUT" apply -
bash "$DEPLOY_CHECKOUT/scripts/validate-image-pins.sh"
docker compose --env-file "$DEPLOY_CHECKOUT/.env.example" -f "$DEPLOY_CHECKOUT/docker-compose.yml" --profile dispatch config --quiet
```

**2. Rehearse.** With the prior three GHCR images and PostgreSQL image listed in [the disposable test](scripts/test-db-cutover.sh) pulled locally, run the following before release. The script uses an internal Docker network, generated test logins and no published ports. Before publication use locally built Admin `migrator` and RAG `prod` targets as its arguments. Repeat with the release images after publication.

```bash
bash scripts/test-db-cutover.sh "ghcr.io/naufalrf4/portfolio-admin-migrator:$ADMIN_SHA" "ghcr.io/naufalrf4/portfolio-rag:$RAG_SHA"
```

**3. Prepare the database before the first automatic startup.** In the approved window, freeze deployment changes and stop dispatch, cron, Admin, RAG and old database sessions. Follow the [Admin handoff procedure](https://github.com/naufalrf4/portfolio-admin/blob/492338d6c1f75910be5fd2c72b55f17da74cbe81/README.md#handoff-from-one-shared-owner-at-0018) to inventory the actual baseline and transfer only the approved objects. A different baseline or a draft `0025` requires a separate review. Set the six role and password inputs in the protected environment as shown in [.env.docker.prod.example](.env.docker.prod.example). Percent-encode passwords once. Keep the `dispatch` profile off.

Run these jobs individually from the reviewed candidate checkout on an approved maintenance host with private database access. Use the protected environment supplied by the operator. Do not trigger Dokploy or run the combined migration helper for this first pass. The grant step must happen between migration and verification.

```bash
set -euo pipefail
candidate=(docker compose --env-file "$PROTECTED_ENV" -f "$DEPLOY_CHECKOUT/docker-compose.yml")
"${candidate[@]}" pull admin-preflight rag-bootstrap admin-migrate admin-verify
"${candidate[@]}" run --rm --no-deps admin-preflight
"${candidate[@]}" run --rm --no-deps rag-bootstrap
"${candidate[@]}" run --rm --no-deps admin-migrate
```

Stop here for the DBA to apply the reviewed table grants, then allow both restricted logins to connect on the maintenance network. Run `"${candidate[@]}" run --rm --no-deps admin-verify` and the Admin README probes as each login. Require 28/28 and verified runtime privileges. Stop on failure, preserve the current schema and correct the cause before retrying.

**4. Promote in stages.** Only after approval and successful verification may the reviewed candidate reach `portfolio-deploy/main`. Its [Compose dependencies](https://docs.docker.com/compose/how-tos/startup-order/) repeat the jobs before starting Admin and RAG. Confirm both image digests and health, a database-backed Admin response and the new RAG ingest contract before enabling the `dispatch` profile in a separate controlled rollout. The old RAG health endpoint also returns 200. Verify queue progress after enabling dispatch.

**Rollback.** Before ownership or schema changes, abort and retain the previous deployment. Once ownership changes begin, keep clients stopped if a gate fails. After migration, stop dispatch and keep its profile disabled. Run the current verifier. Prepare a new deployment revision changing only the Admin runtime pin to the previously tested `89c7949bda843e16bdf7f4b47a0b7845b4e6574f`. Retain the restricted logins, updated RAG and bootstrap, new migrator, verifier and schema. Check Admin reads again and leave queued events intact for the forward rollout. Reverting the whole deployment restores an incompatible verifier that reports `AHEAD`. If the current verifier or previous Admin fails, keep traffic closed and escalate for reviewed recovery.

### Time

Server-decided calendar behavior is pinned to `Asia/Jakarta` in application code, database sessions, containers, and deployment scripts. Visitor timezone telemetry intentionally remains visitor-local.

## Documentation

- [AGENTS.md](AGENTS.md) — repository rules and operational constraints
- [DESIGN.md](DESIGN.md) — cross-app visual contract
- [.context/README.md](.context/README.md) — durable architecture and workflow context
- [PROGRESS.md](PROGRESS.md) — project timeline and current discoveries

## License

Private project. All rights reserved.
