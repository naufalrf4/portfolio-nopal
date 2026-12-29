# Service Boundaries

## Cross-app contract model

- `apps/admin` is the central HTTP API authority.
- `apps/public-astro`, `apps/3d-astro`, `apps/links-astro`, and `apps/ngl-svelte` are consumers of Admin APIs.
- `apps/live-presence` is a standalone websocket service consumed by Public, 3D, Links, and NGL from their independent deployments. The clients use `wss://admin.naufalrf.net/presence/ws`; its health check is `https://admin.naufalrf.net/presence/health` so Traefik can strip the `/presence` prefix for both routes.
- Public image API values use `https://assets.naufalrf.net/<key>`; a Cloudflare Worker reads approved image prefixes from the private R2 bucket, while resumes stay on signed URLs and DB keys remain canonical.
- `apps/rag-service` is both a direct database actor and an internal API consumer.

## Observed API consumers

- `apps/public-astro/src/lib/api.ts` -> Admin public endpoints for about, projects, blogs, achievements, guestbook
- `apps/public-astro/src/pages/api/auth/guestbook-start.ts` -> Admin sign-in and `/api/v1/public/auth/complete` redirect back to Public
- `apps/public-astro/src/pages/api/rag/chat.ts` and `chat/confirm.ts` -> Admin public RAG proxy; only Admin calls the private RAG service
- `apps/public-astro`, `apps/3d-astro`, `apps/links-astro`, and `apps/ngl-svelte` -> `apps/live-presence` websocket rooms for cross-project presence
- `apps/3d-astro/src/services/api.js` calls the same-origin Pages Worker in `src/server`. It forwards allowlisted public reads, contact, meetings, anonymous messages, analytics and RAG actions. The Worker sets `x-portfolio-source-app` to `3d-astro` so Admin can distinguish the game from Public. The 3D client encodes ephemeral poses in the existing Presence protocol.
- The 3D wall and hologram read visible notes via `GET /api/guestbook` → Admin `GET /api/v1/public/guestbook`. On the canonical site only the Guestbook composer posts to the same route with a fresh Turnstile challenge. The Worker takes the signed subject from an HttpOnly host cookie and rejects identity fields supplied by the client. Chat can link to the wall.
- Anonymous Message keeps the `/ngl` route and uses `POST /api/messages` with Turnstile. It requires no sign-in. Admin still stores the submission context from `src/lib/api/submission-context.ts` alongside the private message, including the network address and its hash, available location fields and browser metadata. Keep those fields out of public responses and analytics.
- The 3D Worker creates state and a verifier at `/api/auth/guestbook-start`. Admin authenticates the visitor and issues a 90-second code at `/api/v1/public/auth/3d`. Only the fixed 3D callback exchanges the code and S256 verifier with Admin. The Worker calls Admin `auth/sync` to resolve the signed subject before displaying the name and allowed image. Old bearer links are scrubbed. No 3D signing key or new migration is needed.
- The 3D `/cv` reader retrieves individual page previews through `GET /api/cv?page=N` from Admin `GET /api/v1/public/cv?page=N`. Only Admin reads the private résumé object. Keep the raw PDF, storage links and signed query strings out of the 3D client. Public keeps its own CV route.
- Studio games run local practice or call Admin through the 3D Worker. `GET /api/v1/public/games/{rush,echo,circuit,sprint}` returns the visible leaderboard. `POST /api/v1/public/games/start` requires a fresh Turnstile proof. `POST /api/v1/public/games/turn` accepts a round's moves using the session secret held in a 3D HttpOnly cookie. Admin locks each round, checks the moves and timing, and computes the score. Runs end at eight rounds or zero lives. Hide or restore runs in Admin at `/logs/games`. Never send or trust a client score.
- `apps/links-astro/src/lib/api.ts` -> Admin public about and links endpoints
- `apps/ngl-svelte/src/lib/api.ts` -> Admin public messages endpoint
- `apps/admin/src/lib/services/ragIngest.ts` -> RAG `/ingest` endpoint using `X-Service-Token` carrying `RAG_INGEST_SERVICE_TOKEN` (env alias `ADMIN_SERVICE_TOKEN` also accepted)
- `apps/rag-service/src/admin-client.ts` -> Admin internal APIs using `X-Service-Token` carrying `ADMIN_INTERNAL_API_TOKEN`

## Boundary rules

- Public, 3D, Links, and NGL must stay API-only consumers.
- Live presence must stay ephemeral and must not become a database actor or Admin API proxy.
- Admin owns public, admin, and internal API contracts.
- RAG may use direct database access only for approved retrieval and ingestion paths plus internal Admin coordination.
- Internal service-to-service calls must use explicit tokens, not anonymous trust.
- Keep `3d.naufalrf.net` in `ADMIN_TURNSTILE_HOSTNAMES` and the exact HTTPS origin in `ADMIN_PUBLIC_API_ALLOWED_ORIGINS`. Only Admin holds the verification secret.
- Dokploy's `PRESENCE_ALLOWED_ORIGINS` must list each production Pages origin exactly (`https://naufalrf.net`, `https://3d.naufalrf.net`, `https://links.naufalrf.net`, `https://ngl.naufalrf.net`); add an exact origin whenever another app hostname is introduced.
- Check movement with two clients. Public, Links and NGL display remote cursors. The 3D app displays remote pilots and supports joining another pilot's location.
- When changing an Admin API contract, update every known consumer app in the same task.

## Contract-sensitive areas

- `/api/v1/public/*` response envelopes and content models
- `/api/v1/public/auth/complete` for Public guestbook sign-in
- `GET` and `POST /api/v1/public/auth/3d` for the one-time 3D handoff, then `POST /api/v1/public/auth/sync` for verified session display
- `GET` and `POST /api/v1/public/guestbook` for the public wall and verified notes
- `/api/v1/public/messages`
- Presence WebSocket `/presence/ws` and health `/presence/health` (Traefik strips `/presence` before forwarding)
- RAG `/chat`, `/chat/confirm`, and `/ingest` request/response envelopes
- `X-Service-Token` handling between Admin and RAG (`RAG_INGEST_SERVICE_TOKEN` for Admin->RAG, `ADMIN_INTERNAL_API_TOKEN` for RAG->Admin)
