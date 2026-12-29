# Architecture

## Style

Lightweight Bun integration workspace with seven independent app repositories pinned under `apps/*`, root integration packages under `packages/*`, and shared project truth documented at the root.

## Execution model

- Root `bun install` installs integration/E2E tooling and packages only. Each app owns its manifest, lockfile, dependency install, and build.
- All seven apps are pinned as Git submodules at their `apps/*` paths. Clone with `--recurse-submodules`; initialize all modules before app install/build.
- Admin, RAG, and Live Presence publish immutable GHCR images: `naufalrf4/portfolio-admin`, `portfolio-rag`, and `portfolio-presence`. `naufalrf4/portfolio-deploy` owns VPS Compose and image promotion; it contains no app source or workspace install.
- Public, Links, and NGL choose Cloudflare adapters when Pages injects `CF_PAGES=1`; their standalone Docker builds use Node adapters where needed. Docker contexts are app-local.
- Each app owns its own scripts, runtime, and environment file.
- Cross-app communication happens through HTTP APIs and service tokens, except for the direct database actors and websocket presence service documented below.
- Chat model/provider settings, JEv routing/safety rules, tool access, and the TypeSafe key are managed in Admin. Admin encrypts the JEv key at rest and releases it only to RAG through the service-authenticated internal config endpoint; the old RAG environment key is compatibility fallback only.

## App boundaries

- `apps/admin`
  - Next.js 16 app.
  - Primary content authority.
  - Hosts the admin dashboard plus `/api/v1/public`, `/api/v1/admin`, and `/api/v1/internal` routes.
  - Uses Drizzle and `postgres` directly against the centralized Postgres database.
- `apps/public-astro`
  - Astro 5 + React public portfolio.
  - Reads portfolio content from Admin public APIs.
  - Proxies chat requests through Admin's public RAG API; it never calls the private RAG service directly.
  - Talks to `apps/live-presence` for ephemeral websocket presence.
  - Must not connect directly to the database.
- `apps/3d-astro`
  - Independent playable portfolio on Cloudflare Pages. Astro 7 emits static HTML and a separate Worker handles same-origin API and CMS routes.
  - Admin renders private CV pages and scores ranked arcade moves. Local practice and adaptive graphics remain in the game.
  - Reads Admin and reuses Presence in the `nauatdev-city` room. The original Public deployment stays independent.
- `apps/links-astro`
  - Astro 5 + React links hub.
  - Reads profile/about/link data from Admin public APIs.
  - Must not connect directly to the database.
- `apps/ngl-svelte`
  - SvelteKit 2 anonymous message app.
  - Submits public messages to Admin public APIs.
  - Must not connect directly to the database.
- `apps/live-presence`
  - Bun websocket service.
  - Supplies ephemeral room-based cursor presence for the public site.
  - Must not connect to the database or route presence traffic through Admin APIs.
- `apps/rag-service`
  - TypeScript Bun + Hono service.
  - Uses `postgres` (postgres.js) with direct Postgres access for the `rag` schema with pgvector.
  - Also calls Admin internal APIs using `X-Service-Token` for coordination such as chat log persistence.

## Database ownership

- The repository uses one centralized Postgres database (dockerized `pgvector/pgvector` locally, Dokploy-managed in production).
- Admin owns the primary application schema and operational content flows.
- RAG is the only non-admin service allowed to connect directly to the database, and that access should stay scoped to RAG-specific schemas/tables plus explicitly approved reads.
- Public, 3D, Links, and NGL stay API-only consumers.
- Live presence stays persistence-free and outside the database boundary entirely.

## Data flow

1. Admin stores and exposes portfolio content through public and admin APIs.
2. Public, 3D and Links fetch read models from Admin public endpoints.
3. 3D reads the moderated guestbook via `GET /api/v1/public/guestbook`. After Admin login and a single-use code exchange at `/api/v1/public/auth/3d`, the Worker submits public notes with a signed identity and Turnstile via `POST /api/v1/public/guestbook`. The 3D NGL reader and standalone NGL app submit private anonymous messages to `POST /api/v1/public/messages`.
4. Public site clients exchange ephemeral websocket presence updates with `apps/live-presence`.
5. Admin can trigger ingest requests to the RAG service through `dispatchRagIngest()` using `X-Service-Token`.
6. RAG stores vectors and ingest state in Postgres and can send service-to-service updates back to Admin.

## Design baseline

- Root `DESIGN.md` defines the shared dark-first tokens for Admin, Public, Links and NGL. The separate playable portfolio owns an isolated palette and HUD.

## Repo truth notes

- Root `README.md` now reflects that RAG has direct database access.
- Root orchestration includes Presence on 3006 and the game on 3007.
- App-local manifests and env examples are more authoritative than broad root summaries when they disagree.
