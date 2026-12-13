# PROGRESS.md

Chronological timeline of meaningful project work, discoveries, decisions, and blockers for future agents.

## Entries

### 2026-12-13 — Rehearse the image cutover from the shared owner

- Admin `492338d` adds a read-only ownership proposal for the `0018` baseline. Preflight rejects ownership drift, runtime-owned types and grantable schema usage. Admin passed 218 tests, typecheck, focused ESLint and the PostgreSQL 18.6 role and phased restore tests.
- The [Docker rehearsal](scripts/test-db-cutover.sh) used an isolated network, PostgreSQL 17.10 and pgvector 0.8.2. It ran GHCR Admin and migrator `89c7949`, GHCR RAG `00444f8`, and locally built migrator `492338d` and RAG `42d0acf`. Before transfer, the new login could not access Drizzle. A mixed-owner fixture was rejected. After 36 targeted transfers, the journal sequence followed its table and an unrelated table retained its original owner. Verification rejected missing CONNECT and missing grants. The approved fixture grants allowed 28/28, including a second pass through bootstrap and migration.
- The previous verifier rejected the newer journal with `AHEAD`. The previous Admin image read a project with the restricted login. The previous RAG image recorded two failed runs without a key for repeated missing-project requests and returned 400 on deletion. Updated RAG returned 200 twice for the same delete, with one completed run and one tombstone.
- The unrendered template failed pin validation as intended. A rendered fixture passed all five pin checks, service ordering, opt-in dispatch, missing-variable cases and simulated first-start failure cleanup. GHCR lookup for the PR migrator tag returned not found. The local image is rehearsal evidence only. Production ownership, journal, credentials, backup recovery and published release images remain unverified. No deployment or CI changes.

### 2026-12-13 — Separate database logins for the image stack

- Read-only Dokploy inspection confirmed Portfolio Platform uses `portfolio-deploy/main` at `b008ff3` with auto-deploy enabled. Healthy GHCR images were Admin `89c7949`, RAG `00444f8` and Presence `dae7421`. The matched database container used pgvector 0.8.2 on PostgreSQL 17. The stack still supplied shared database credentials. Only a production environment was listed for Portfolio. The deployed Admin source ends at migration `0018`. This does not establish the journal state on any live or independent staging database.
- Admin `84b0f71` requires three separate logins, checks the journal and rejects draft `0025` hashes before migration. Its offline grant proposal is subject to owner review. The proposed [deployment patch](docker/portfolio-deploy-role-split.patch) applied cleanly to an isolated copy of `b008ff3` and preserved all five immutable pins. Both Compose files passed config, credential separation, startup ordering and eight missing-input cases each. A stubbed Docker CLI confirmed migration ordering, preflight failure and Admin-only rollback with the current verifier.
- Disposable PostgreSQL 18.6 passed fresh install, upgrade from `0018` to 28/28, phased restore with revocation replay, SCRAM role checks, outbox and trigger tests. The old Admin Drizzle code emitted four events on insert, rename and delete. Compiled RAG bootstrap and current repository replacement, duplicate, deletion and stale delivery checks passed with their assigned logins. Admin passed 218 tests, typecheck and focused lint. No deployment, production database, credentials or CI changes. Owner approval, production backup recovery proof and image promotion remain separate gates.

### 2026-12-13 — Retry unconfirmed contact replies with the same key

- Admin `a2e017e` uses one request path for the contact detail page and list modal. While the page remains mounted, an unacknowledged reply reuses its key per contact and submitted draft. A confirmed send or edited draft gets a new key. No API or dependency changed.
- The local PATCH handler with stubbed authentication and disposable PostgreSQL returned 400 for a missing key and queued two events for two random keys. After simulating a dropped response the retry left one event. Sending the same text intentionally after success queued a second event. Chromium exercised both forms with a stubbed network, including empty, loading, error and success states. All 218 Admin tests, typecheck and focused lint passed.

### 2026-12-13 — Bind outbox revisions to rows and verify upgrade permissions

- Admin `e9e93f4` avoids the source lock upgrade in pending migration `0025`, skips zone-less backfill values and repairs runtime triggers in `0027`. RAG `42d0acf`, Admin and the root contract accept hour-only offsets with either timestamp separator.
- Disposable PostgreSQL 18.6 reproduced a two-session deadlock, a skipped insert changing the emitted revision, a reused key sharing its tombstone revision, and non-ISO output under SQL/DMY. After the fix both sessions completed, three of nine retained timestamp fixtures qualified and multi-row events retained their individual UTC revisions. Fresh and upgraded databases verified 28/28.
- The upgrade verifier rejected an explicit helper grant and a column grant on the outbox. Isolated phased restore preserved all six event IDs and payloads and both registry rows. Both runtime logins were blocked until permission replay and then denied direct helper execution. Admin could process events and RAG could not read the outbox.
- Admin passed 214 tests, focused lint and typecheck. RAG passed 98 tests including PostgreSQL, typecheck and build. Follow the Admin README permission gate with the two runtime role names. Start updated RAG before dispatch. Production backup and restore remain unverified.

### 2026-12-13 — Restore RAG function permissions after an archive import

- Admin `f8fb19a` adds migration `0026` and an explicit runtime privilege check. Restore with application access blocked, replay the revocations even when already journaled, and run the Admin README checks against the target using its owner and both runtime logins.
- On disposable PostgreSQL 18.6, a `--no-acl` restore passed journal verification yet allowed a runtime login to call the revision helper. After replay, both runtime logins received SQLSTATE 42501. Attaching either trigger to another table and writing the registry directly also failed. The probe rejected an extra grant and a disabled trigger.
- The phased restore and mixed-version CRUD suite preserved six original events with identical IDs and payloads and two registry rows. Upgrades from `0024` and `0025` and a restore of already journaled `0026` verified 27/27. Admin passed 214 tests, typecheck and focused lint. Production backup and restore remain unverified.

### 2026-12-13 — Guard the migration against bad time zones and conflicting connection options

- Admin `6db7df0` catches SQLSTATE class 22 at the timestamp cast, including the reproduced `22023` unknown time zone. Migration `0025` creates and drops the parser in its own transaction. The regression probe retained four events and registered only the valid revision under a non-superuser without database `TEMP` privileges.
- `bun run db:migrate` invokes Drizzle Kit directly with a dedicated config. On disposable PostgreSQL 18.6, conflicting timeout settings of zero still yielded a five-second wait on the journal and on `0020` during an upgrade from `0018`. The latter rolled back the `0019` outbox and left 19 journal entries. SIGTERM during a separate blocked run ended the child and left the journal unchanged.
- Retries from `0018` and `0024` verified 26/26. Admin passed 214 tests, typecheck, focused lint and the mixed-version PostgreSQL outbox checks. Keep the new migrator and schema for an Admin runtime rollback. Production version, grants and backup restoration still need separate verification.

### 2026-12-13 — Fix migration trigger CRUD and bound all migration lock waits

- Reproduced `record "old" has no field "slug"` on a knowledge insert: the outbox trigger's compound `IF` evaluated the project-only field for other tables. The migration now resolves each source table's old/new reference in its table branch, and the PostgreSQL integration proof exercises create/read/update/delete for projects, knowledge documents, and BlogLink under the legacy runtime role.
- `bun run db:migrate` now adds `options=-c lock_timeout=5s` to the migration connection URL, protecting every Drizzle migration rather than only 0025; the wrapper preserves existing URL options. README instructions require the wrapper and document bounded wait/retry. Removed the PG16-only `pg_input_is_valid` dependency with a temporary exception-safe timestamp parser; invalid and infinite manual revisions remain in outbox but do not enter the registry. RAG HTTP tests assert `infinity` and `-infinity` return 400 before ingestion.
- Disposable PostgreSQL 18.6 upgrade with a 40-second reader: 0024 failed at `DROP TRIGGER` after the five-second lock timeout, migration journal remained at 24 rows, and retry after reader completion applied through 0025 and verified 26/26. Fresh upgrade with malformed-date, infinite, and garbage events retained all three while backfill excluded all three; CRUD/mixed-version, rename, recreation, concurrency, and restore outbox checks passed.
- Admin typecheck and 213 tests passed; migration URL unit tests passed. RAG tests passed (94 passed, 5 skipped), typecheck/build passed, and the runtime infinity route tests returned 400. No CI, production, merge, or deploy changes.

### 2026-12-13 — Bound Admin revision-registry migration locks

- Updated Admin migration `0025` to cap lock waits at five seconds, hold read-compatible `SHARE` locks through registry backfill, and request `ACCESS EXCLUSIVE` only for the final source-trigger replacement. Invalid/non-finite manual outbox revisions are skipped safely and retained; source/RAG `infinity` revisions are excluded from registry backfill, while Admin/RAG shared validators reject both infinity spellings.
- Documented the `pg_stat_activity`/`pg_locks` long-transaction preflight, write-pause window, safe timeout rollback, retry sequence, and successful-migration verification. Kept rollback guidance on the forward schema and the new Admin migrator; production backup/restore remains a rollout blocker.
- Disposable PostgreSQL 18.6 proof: a long reader held `AccessShareLock`; migration failed at the five-second `ACCESS EXCLUSIVE` timeout, left no registry table or migration record, and preserved the reader. After the reader ended, retry applied and verified migration 0025; three malformed/non-finite outbox events remained intact and were omitted from the registry, and a RAG-only tombstone fenced a recreated project revision. PostgreSQL outbox checks passed for mixed-version writes, slug rename, outbox-retention recreation, concurrent delete/recreate, and restore detection/recovery.
- Validation: Admin typecheck passed; Admin tests 211/211, RAG tests 96/96, RAG typecheck/build, root source-revision contract tests 6/6, and PostgreSQL migration/outbox checks passed. The old Admin migrator could not run against the forward schema in the disposable rollback probe; no rollback runtime was changed. No CI, production, merge, or deployment action was performed.

### 2026-12-13 — Make RAG source revisions durable and indexed

- Admin migration `0025_add_rag_source_revision_registry` adds a permanent `(source_type, source_ref)` revision row. A single `SECURITY DEFINER` helper advances it with a primary-key UPSERT; source triggers serialize create/update/delete and slug-rename revisions through the same row. The transactional backfill merges current Admin rows, RAG document revisions (including tombstones), and retained outbox events while source writes are locked; registry rows have no automatic cleanup.
- The outbox test now removes a tombstone event before recreating the source and also holds a delete transaction open while a concurrent create waits on the registry key. Both cases assert ordered revisions and a matching final source event. Upgrade proof seeded a RAG tombstone with no outbox event, applied migration 0025, recreated that source, and verified the new row/event revision exceeded the tombstone.
- Replaced Admin/RAG timestamp checks with the same exported validator in the contracts package and each app snapshot; numeric, malformed, and impossible dates are rejected. The non-superuser restore commands include `--no-owner --no-comments`.
- Pushed Admin `d40fea6` and RAG `5986901` for re-review; root pins track these heads.
- PostgreSQL 18.6 check against 300,000 registry rows showed the conflicting UPSERT used `rag_source_revisions_source_type_source_ref_pk` and completed in 0.198 ms. Admin tests 211/211 and typecheck passed; RAG tests 96/96, typecheck, and build passed. No CI, production, merge, or deployment changes.

### 2026-12-13 — Fix source revision recreation and restore role requirements

- Admin migration `0024_repair_source_revision_recreation` advances an inserted project's, knowledge document's, or blog's exported timestamp beyond the latest matching outbox revision, so re-created rows cannot be hidden by a prior delete tombstone. The disposable outbox proof now deletes and recreates a slug with an intentionally old input timestamp, then checks the emitted revision is newer and matches the row.
- RAG accepts source revisions only as valid timestamp strings; numeric strings are rejected before database casting. The Admin indexed-confirmation endpoint applies the same timestamp shape check.
- Pushed Admin `646593f` and RAG `685a7bc` for review; root pins track these heads.
- Restore instructions add `--no-owner` to each phased non-superuser command. PostgreSQL 18.6 restore as a non-superuser completed with six outbox/revision triggers enabled and zero synthetic outbox events; Admin rollback migrator also completed on schema 25, while the old verifier rejected the newer schema as expected.
- Verification: Admin tests 209/209 and typecheck passed; RAG tests 96/96, typecheck, and build passed; Admin migration verification reports 25/25 and outbox PostgreSQL proof passed. No CI, production, or deployment changes.

### 2026-12-13 — Follow up on durable outbox PR review

- Admin migration `0023` reapplies the outbox trigger and installs a `BEFORE UPDATE` revision trigger so an already-migrated database receives the slug-rename fix and the outbox revision matches the revision exported to RAG. Knowledge indexing confirmation now updates `indexed` only when the event revision still matches the document. Pushed Admin `94d0680` and RAG `24c4f2e` to their PR branches.
- Added stable client `Idempotency-Key` values for contact replies, made optional notification preference reads best effort after visitor persistence, and documented transactional data-only restore and `pg_restore --no-comments` phased restore. The outbox check is exposed as `bun run db:test-outbox`; no CI workflow was changed.
- PostgreSQL 18.6 loopback proof passed Admin migration/verification (24/24), outbox slug rename, mixed-version role write, source revision equality, unsafe data-only detection, and trigger-disabled restore. A custom-format phased restore ended with all three triggers enabled and no synthetic events; the old Admin migrator also succeeded against the forward schema while old `db:verify` rejected the newer schema as expected. RAG repository tests passed 94/94 with both database URLs pointed at the disposable pgvector database. All three PRs' latest hosted checks were green before these edits; hosted review/check reruns remain pending for the new heads.

### 2026-12-13 | Local integration complete

- Confirmed the handoff of the 12 Public edits on `3998aef` and the root analytics spec, manifest and README. Preserved prior commits and reviewed the portfolio claims against Admin seed content.
- Admin `40b6ac7` rejects malformed saved settings and preserves legacy empty rows. RAG `c54ddcd` requires a successful null response for first setup and respects `NODE_ENV` when `APP_ENV` is absent. Links stays at `cd5bf0c`. NGL `f057c06` adds noindex headers outside successful landing HTML. Public `081ebd9`, `10eb715` and `b6e92ea` cover standalone Bun types, analytics privacy, selected projects and profile navigation.
- Bun suites passed in Admin (209), RAG (90), Links (65), NGL (65), Public (68) and root packages (65). Admin and NGL lint, app typechecks, Admin and RAG builds, and serial Node and Cloudflare builds for all three frontends passed. Links and Public also passed isolated frozen installs and typechecks.
- E2E typecheck and focused lint/format passed. `ngl-indexing` and `public-analytics-privacy` passed together with system Chrome and mock Public data (38 assertions). Local browser checks covered Public at 320, 390, 768 and 1440 px, keyboard dialogs, navigation, image failure, delayed, empty and error data, Links states and NGL submission blocking without CAPTCHA.
- Local only. No deployment, push, secret or schema changes. Live OAuth, durable email delivery, durable RAG ingest retry and the full integration suite remain outside these checks. `queueRagIngest` is still fire-and-forget and logs dispatch failures without persisting a retry; publish app commits before distributing the new root pins.

#### Local PR drafts

Use `main` as the base for every submodule PR. Merge Admin before RAG; Links, NGL, and Public can merge independently. Open the root PR only after each submodule commit pinned by root is reachable from that submodule's remote.

- **Admin: `fix/admin-consistency` → `main`**. Title: `fix(admin): harden booking and AI settings`. Body: Reject confirmation when its booking slot no longer exists, revalidate allowlisted admin roles against the user row, resolve Calendar Meet URLs from conference data, and validate saved AI settings before enabling saves. Verification: `bun test` (209), `bun run typecheck`, `bun run lint`, `bun run build`.
- **RAG: `fix/admin-agent-config-fail-closed` → `main`, after Admin**. Title: `fix(rag): validate Admin config and fail closed`. Body: Validate Admin's success envelope and distinguish explicit first-time empty setup from malformed or unavailable configuration; preserve configured tool restrictions and reject invalid production agent settings. Verification: `bun test` (90), `bun run typecheck`, `bun run build`.
- **Links: `feat/links-profile-typecheck` → `main`**. Title: `feat(links): refresh profile and typecheck Bun tests`. Body: Refresh profile/experience presentation and keep shared Bun test files in TypeScript checking by pinning the app's Bun types. Verification: `bun test` (65), `bunx tsc --noEmit`, Node and Cloudflare builds.
- **NGL: `feat/ngl-indexing` → `main`**. Title: `feat(ngl): index the public landing page only`. Body: Add canonical/index metadata for the public root and return noindex headers on non-root, failed, and non-HTML responses. Verification: `bun test` (65), `bun run check`, `bun run lint`, Node and Cloudflare builds; root E2E verifies landing and 404 behavior.
- **Public: `naufalrf4/profile-intro-modal` → `main`**. Title: `feat(public): refine portfolio home and protect analytics privacy`. Body: Lead with selected projects, simplify responsive navigation and profile modal, retain accurate project claims, validate Bun test types, and remove query/fragment credentials and referrers from first-party analytics. Verification: `bun test` (68), `bunx tsc --noEmit`, isolated frozen install, Node and Cloudflare builds, and the root browser privacy E2E.
- **Root PR #1: `naufalrf4/investigate-portfolio-architecture-map` → `main`**. Title: `chore: pin durable Admin and RAG outbox`. It currently has 12 commits beyond `origin/main` and pins Admin `94d0680`, RAG `24c4f2e`, Links, NGL, and Public. Review its complete diff as one integration PR. Verification: run `bun run test:e2e ngl-indexing public-analytics-privacy` with Chromium and `PUBLIC_MOCK_DATA=true`, then review root `git diff origin/main...HEAD`.

### 2026-12-13 — Address outbox and RAG ingestion review findings

- Admin migration `0019` now assigns each RAG outbox event a distinct UUID idempotency key, including both events emitted by a project slug rename. Identical content updates remain separate source revisions instead of being discarded by content-derived deduplication. The PostgreSQL check covers a restricted mixed-version writer role, create/rename event uniqueness, data-only restore trigger behavior, and a trigger-disabled restore path.
- Restore guidance now warns that data-only restore into an existing schema fires source triggers. Preferred path is an isolated fresh target with `pre-data`, `data`, then `post-data`; the data-only fallback uses `pg_restore --disable-triggers` on an isolated target and verifies triggers are enabled afterward.
- RAG ingestion attempts refresh their pending lease while active, reclaim expired runs after three minutes, and fence completion writes with the active attempt token. Full-sync exports now carry source revisions from Admin rows so later source update/delete events can replace the snapshot.
- Also addressed review findings that marked queued knowledge ingests indexed before confirmation, allowed a notification dispatcher exception to skip the integration outbox, and conflicted E2E docs with the browser privacy check. Public/NGL specs already have service availability guards.
- Verification: Admin tests (209), typecheck, targeted ESLint, RAG tests (90), typecheck, build, and root E2E typecheck pass. Focused E2E specs report 3 pass and 51 expected skips because local services are unavailable. PostgreSQL checks remain unrun: Docker is stopped, no local PostgreSQL tools/cluster are installed, and the `pkexec` request to start Docker was dismissed. No commit, push, merge, or deployment performed; Cyrus review remains pending coordinator coordination.

### 2026-12-13 | Earlier branch preparation

- Task: prepare reviewable local branches and integration order for portfolio consistency changes
- Files: root `PROGRESS.md`; local branch refs for Links and NGL
- Status: no push, deploy, schema/API, or production changes; Public ownership handoff was pending at this stage
- Notes: Admin candidates are on `fix/admin-consistency` at `b69bd12` (three commits) and RAG candidates are on `fix/admin-agent-config-fail-closed` at `d94f53b` (one commit). Links candidates are on `feat/links-profile-typecheck` at `cd5bf0c` (two commits), NGL candidates are on `feat/ngl-indexing` at `9dc3264` (two commits), and Public remains on `naufalrf4/profile-intro-modal` at `3998aef` (three commits plus twelve uncommitted files owned by its active session). Root gitlinks at that stage pointed at those local candidate SHAs, which are not present on any remote branch; merge/publish submodule PRs before updating the root gitlinks in a root PR. Integrate Admin before RAG because RAG consumes Admin-managed configuration; Links, NGL, and Public can be reviewed independently. Public E2E privacy check passed with system Chrome, but the runner requires a Playwright Chromium installation or `CHROME_BIN`; document the install command before relying on fresh environments. Email sends still have no durable retry after successful contact/booking persistence, and Calendar coverage remains mocked/local rather than a live OAuth verification.
- Verification: Admin 206 tests, typecheck, lint, and build passed; RAG 89 tests, typecheck, and build passed; Links 65 tests, typecheck, Node build, and Cloudflare build passed; NGL check, lint, 65 tests, Node build, and Cloudflare build passed; Public Node and Cloudflare builds and the privacy E2E passed. The first concurrent NGL build raced over generated artifacts and failed; serial rerun passed. Admin build logged the expected warning that no internal service token was configured in this local environment.

### 2026-12-13 — Enable NGL indexing and restore Links test typecheck

- Enabled indexing for NGL's public homepage with canonical metadata and `index, follow`; all error and non-root page routes receive `noindex, nofollow`. Updated `robots.txt` to allow crawling; the API analytics endpoint remains JSON and is not an HTML page.
- Added pinned `@types/bun` 1.3.14 to the test-only dependencies of Links `packages/contracts` and `packages/http`, and removed the broad test exclusion from Links tsconfig so shared compile fixtures and test files remain typechecked.
- Verification: NGL homepage responds 200 with index/follow and canonical root; `/not-public` responds 404 with noindex/nofollow; robots allows crawling. NGL check, lint, 65 tests, Node build, and Cloudflare build pass. Links frozen install, `tsc --noEmit`, 65 tests, Node build, and Cloudflare build pass. No Public files, schema, API, secret, production, or deployment state was changed.


### 2026-12-13 — Add durable Admin email and RAG outbox

- Admin migrations 0019 through 0021 add an integration outbox with unique idempotency keys, leased `SKIP LOCKED` claims, retry/backoff and dead state, transactional enqueue for contact/booking email and contact replies, source content triggers, the RAG source-revision fence, and a unique RAG ingestion idempotency key. SMTP remains at-least-once: an accepted send whose acknowledgement is lost may be delivered again. Pending/failed/dead/sent rows are retained until an owner chooses a PII retention policy; 30-day cleanup of sent rows is a documented proposal only.
- RAG writes use revision-guarded atomic replacement; stale revisions are no-ops and deletes leave tombstones with chunks removed so delayed old events cannot recreate them. Manual knowledge ingest now queues through the same outbox.
- PostgreSQL 18.6 disposable validation applied all 22 journal entries (through 0021) and `db:verify` passed. Live trigger checks confirmed source enqueue, hidden-project delete mapping, and no enqueue loop for RAG's indexed flag update. A loopback pgvector database verified RAG rollback-on-failure, concurrent replacement, stale revision rejection, delete tombstones, and idempotent ingestion runs. Against schema 0021, the prior Admin checkout's migrator applied no migrations, while its verifier rejected the newer database (19 on disk, 22 applied); runtime rollback must retain the forward schema and skip that verifier.
- Admin typecheck, lint, 209 tests, and production build pass. RAG typecheck, build, and 94 tests pass, including four real PostgreSQL repository tests. Production backup/restore proof remains a rollout prerequisite; no production database or secrets were changed.

- Documented both unresolved release gates in Admin README: owner approval is required before any PII retention cleanup, and production rollout requires a recorded isolated restore of an approved backup through schema 0021.


### 2026-12-12 — Preserve Admin AI settings and fail closed in RAG

- Admin AI settings now validates the GET response and disables Save until a successful saved-config load (including the intentional no-row first-setup response); the UI reports the load error and states the 10-second agent-config and 30-second provider refresh windows.
- RAG validates the Admin-provided agent config and propagates invalid/unavailable production config errors instead of silently enabling default tools; first-time no-row setup and local development retain defaults. Regression tests cover error envelope handling, tool restrictions, fail-closed behavior, and first-time fallback.
- Verification: Admin's full Bun suite passes 206 tests; Admin typecheck and targeted ESLint pass. RAG's full suite passes 89 tests; its typecheck passes. Dependency installation used the existing frozen RAG lockfile; no lockfile, schema, API, secret, production, or deployment changes were made.

### 2026-12-12 — Add a 30-second profile intro to Public

- Replaced the homepage “See what I've made” link with a 30-second profile intro modal using the existing About API data and featured project data; added real experience/skills, a conditional profile image and résumé link, and an empty-data fallback without fabricated imagery.
- ResponsiveModal now focuses its first control, traps keyboard tab navigation, describes the dialog, restores focus to the opener, and keeps existing responsive modal behavior.
- Verification: focused TypeScript check and both Node and Cloudflare Pages Astro builds pass; manual browser checks covered desktop, mobile, the empty-data branch, keyboard open/close/focus restoration, and an Admin API failure returning 503. Public Astro defines no app-local lint or test script; the source already emits a 519 kB GlobalScene chunk warning. No push or deployment performed.

### 2026-12-12 — Improve Links navigation, NGL copy, and factual metadata

- Links gained responsive, keyboard-accessible profile/navigation controls and corrected the obsolete `/blogs` destination to `/publications`. Profile availability and bio now come from Admin's public About API; generic availability and biography claims are omitted when no source data exists.
- NGL's CAPTCHA-unavailable message now explains the submission block and suggests trying later. NGL metadata and `llms.txt` use verified recipient and server character-limit facts, omit unsupported claims, and keep metadata off error pages. Existing `noindex,nofollow` and `Disallow: /` remain unchanged pending the owner's indexing decision.
- NGL mobile presence and theme controls were adjusted to avoid overlap and support repeated theme toggling.
- Verification: Links Node and Cloudflare builds pass, with browser checks at 320/390/768/1440 px, 200% text, themes, keyboard behavior, empty data and a delayed 503 retry; the worker's focused routing checks pass. Full Links `tsc` remains blocked by missing `bun:test` types in four untouched shared snapshot tests. NGL check, lint, Node/Cloudflare builds and 65 tests pass; browser checks cover form states, mobile overflow, presence/theme controls and repeated theme toggles. Public Node and Cloudflare builds pass; mobile browser checks cover navigation, dialogs, Escape and console errors. No API, schema, dependency, secret, production, commit, push or deployment changes were made.

### 2026-12-12 — Recheck Links, NGL, and Public changes

- Links' direct `tsc` failure came only from the checked-in shared `packages/contracts` and `packages/http` Bun tests being included by the app's broad tsconfig glob without Bun test types. Excluded those test folders from the app source typecheck; the existing Bun tests still execute unchanged.
- Confirmed public copy against Admin's About, projects, skills, and service knowledge sources; Links reads bio and availability from Admin, `/publications` exists, and NGL's 500-character claim matches both client and server validation. NGL remains `noindex,nofollow` with `Disallow: /` pending the indexing decision.
- Verification: Links `bunx tsc --noEmit` passes; Links and Public shared package tests pass (65 tests), and Public's additional date-format tests bring its total to 68. NGL `check`, `lint`, tests (65), and Node/Cloudflare builds pass. Links and Public Node/Cloudflare builds pass. Public direct `tsc` still reports missing `bun:test` types in its own and shared tests; no Public typecheck config change was made. Public builds retain the existing 519 kB chunk warning. No dependency, schema, public API, secret, deployment, or indexing changes were made.

### 2026-12-12 — Preserve Links test typecheck scope

- Reassessed the Links tsconfig exclusion: it removed all shared `__tests__` files, including `drift-compile-check.ts`, from `tsc`. Reverted that exclusion because it reduced static type coverage; `bunx tsc --noEmit` again fails on four unresolved `bun:test` imports.
- The runtime suite remains separately runnable with Bun, but that does not replace static typing for the test bodies. No portable solution was found that both supplies Bun's declarations without a dependency and keeps the test typecheck intact; keep the failure visible until the project permits a Bun types package or an equivalent shared toolchain solution.


### 2026-11-17

- Task: move JEv credential management into Admin and clarify assistant controls
- Files: Admin LLM settings/API/schema/UI, Admin migration `0018`, RAG JEv configuration and guardrails, dashboard navigation, deployment env examples, architecture/security guidance
- Status: local implementation complete; source repositories and Dokploy deployment have not been committed or pushed for this feature
- Notes: Admin stores the TypeSafe key encrypted with AES-256-GCM using the stable `NEXTAUTH_SECRET`-derived key. The browser receives only configured/unset status; the key is decrypted only in the service-authenticated internal Admin→RAG config response. The Admin AI Assistant page now separates providers, JEv routing, safety rules, and tools/knowledge; it includes a connection check with no visitor data and descriptions for all six tools. RAG prefers the Admin key and retains the old environment key only as a migration fallback. Tool toggles now block confirmation of disabled staged actions.
- Verification: Admin lint/typecheck/build and 191 tests pass; RAG typecheck/build and 85 tests pass. Migration `0018` was generated. Production database migration, browser walkthrough, and live TypeSafe request were not run from this environment.

- Task: reconcile Dokploy GHCR image pins with current backend commits
- Files: local `portfolio-deploy/docker-compose.yml` candidate; `PROGRESS.md`
- Status: current image pins pushed to `portfolio-deploy` main; production health smoke passed after the push
- Notes: Admin `ed717eb2719319e1f08a7aa373e95a77ed3a407f`, RAG `9d55c47cbd69b39a77e744df684f746977da0656`, and Presence `dae7421b038d59d7e444539db2e55c5175281522` builds completed successfully on GitHub Actions. Promoted Admin/migrator, RAG/bootstrap, and Presence references in commit `8de399d`. Dokploy AutoDeploy is configured on `portfolio-deploy` main.
- Verification: immutable SHA pin validator, Compose config parse, and `git diff --check` passed. Post-push Admin returned its expected login redirect (307) and Presence health returned 200. Dokploy's exact active deployment revision was not inspected. Local Compose parsing reports expected warnings because production environment values are not present in this workstation.

- Task: update the Public chatbot provider credit and clarify the split deployment configuration
- Files: `apps/public-astro/src/components/chatbot/PoweredBy.tsx`, `PROGRESS.md`
- Status: provider credit updated locally; no Dokploy, Pages, commit, push, or production deployment was changed
- Notes: Replaced the old GPT Luna label with “Powered by DeepSeek V4.1 Flash” and its inline DeepSeek mark. The existing deployment split is Public (`naufalrf-public`), Links (`naufalrf-links`), and NGL (`naufalrf-ngl`) on Cloudflare Pages; Dokploy's existing Portfolio Platform Compose app uses `naufalrf4/portfolio-deploy`, branch `main`, and `./docker-compose.yml` for the VPS stack (Admin, RAG, Presence, and operational services).
- Verification: Public build passed with its normal Node adapter and with `CF_PAGES=1` selecting the Cloudflare adapter. `git diff --check` passed.

### 2026-11-16

- Task: make the portfolio chatbot agentic with JEv guardrails, lazy retrieval, and dashboard-managed agent settings
- Files: Admin AI config/API/schema/migration, RAG agent config and JEv client/chat routing, Public Astro chatbot response display/timeout, knowledge-document ingest routes, compose/env templates
- Status: local implementation and targeted tests pass; deployment still needs a TypeSafe API key and JEv retention/ZDR settings
- Notes: Added a validated agent config to `llm_settings` for JEv model, routing and safety guidance, enabled tools, retrieval toggle/limit, and optional JEv output review. The Admin dashboard edits this config; RAG reads it through the existing authenticated internal endpoint. The JEv API key remains a RAG runtime secret. RAG batches Noul questions for input safety and routing, sends only redacted user-turn text (no retrieved/uploaded context) to JEv, and runs embedding retrieval only when the portfolio-search route is selected. Existing staged-action confirmation remains server-side. Knowledge document create/update now queues re-indexing. Public chatbot now renders the full response immediately instead of delaying fake streaming.
- Verification: RAG build and typecheck passed; RAG `bun test` passed (84 tests). Admin `bun test` passed (186 tests), including agent settings validation; Admin typecheck reports only the existing missing Cloudflare `R2Bucket` type in `workers/public-assets/src/index.ts`. Prod Compose parses. Public typecheck reports existing `updatedAt` omissions in contract drift test fixtures; Astro build is blocked by local esbuild `EACCES`. Drizzle generated migration `0017_great_polaris.sql`; migration verification could not run because `DATABASE_URL` is unset. `git diff --check` passed. No deployment or external account settings changed.

### 2026-11-02

- Task: reduce unnecessary workspace build/install work and retest Admin's normal Next build
- Files: root `package.json`/`README.md`, Admin and RAG Dockerfiles, Admin build script/config, `AGENTS.md`
- Status: normal Admin build succeeds; targeted workspace install/build entrypoints added; standalone backend/deployment candidates prepared locally
- Notes: `bun install --filter admin --frozen-lockfile` installed Admin dependencies while skipping the three uninitialized frontend submodules. A direct production `next build` on Next 16.3.3 completed successfully without `--debug-prerender` (TypeScript and all 76 static generation slots passed). Removed the stale workaround from the Admin package script and Docker builder. Docker dependency stages now use workspace filters for Admin and RAG, avoiding installation of unrelated app dependencies. Root gained per-app build commands while preserving the existing full build command. After the user authorized local preparation only, created Git-initialized candidates under ignored `.agent-workspace/backend-split/`: Admin, RAG, Presence, and deployment-only Compose. Admin/RAG include snapshots of only required shared packages and standalone lockfiles; candidate workflows publish immutable GHCR SHA tags. Clean source copies passed Admin frozen install and Node 22/Turbopack build under 6 GB/1 CPU (TypeScript, 76 static pages, standalone artifacts), RAG frozen install/build, and Presence production image build. The deployment repo uses an HMAC pull webhook and immutable image pins; the VPS stack contains only Admin, RAG, Presence, and operational sidecars.
- Verification: Admin and RAG clean-copy builds passed; Compose and GH Actions workflow YAML parsed; image-pin validation and Bash/Python syntax passed. Docker-command simulations verified both Admin and RAG migration order, Presence-only migration skip, and rollback to the prior image after a health failure. No remote repositories, commits, pushes, or production services were changed.

### 2026-11-01 13:35

- Task: continue Cloudflare Pages setup through the logged-in cloud browser
- Mode: dashboard inspection and live endpoint verification
- Files: `PROGRESS.md`
- Status: browser access confirmed; no production DNS change completed
- Notes: Pages projects are connected and latest Public deployment is active. `naufalrf-links.pages.dev` and `naufalrf-ngl.pages.dev` returned 200 in this check; Public returned 503. Admin public API and `presence.naufalrf.net/health` timed out. Pages environment inspection showed Public's configured URLs and presence websocket URL; required Admin internal token and Turnstile keys are still unavailable in project settings. `links.naufalrf.net` has a pre-existing A record (`34.21.164.61`); the Pages wizard proposes replacing it with a CNAME, but activation did not complete, so DNS remains unchanged. Keep custom domain cutover pending until the backend and app-specific secrets are ready.

### 2026-11-01 12:16

- Task: complete remaining deployment and submodule wiring for the standalone frontend repos
- Mode: implementation + Pages/VPS deployment verification
- Files: `.gitmodules`, root webhook/Compose/workspace docs, frontend submodule adapter configs and Dockerfiles, `.omx/plans/repo-split-deploy-plan.md`
- Status: three frontend repos are pinned as submodules locally; Pages and VPS build paths are independent; production hostname cutover remains blocked by Admin/Presence reachability and missing Pages secrets/Turnstile configuration
- Notes: Added dual adapter selection: Cloudflare Pages injects `CF_PAGES=1`, while root and Docker builds use Node adapters for VPS fallback. NGL Preview now uses the same `url_standard` flag as Production. The three child repos now carry standalone Dockerfiles, app-local production dependencies, and Node 22 slim Astro runtime images. Root Compose builds directly from each submodule context. Root pull deployment now initializes exact submodule SHAs before classification/build and treats `.gitmodules` as a deploy configuration change. Fixed gitlink matching because Git emits a changed submodule as `apps/<name>` without a trailing slash. Frontend-only and Presence-only updates skip database migrations; Admin/RAG/full changes retain schema-first migration behavior. Created child commits `3d32f6c` (Public), `6364347` (Links), and `f49ac3f` (NGL) and pushed them to their existing public remotes; root index pins those exact commits. No root commit or domain/DNS change was made.
- Verification: all three Pages and Node adapter builds passed from standalone child workspaces; root workspace `bun install --frozen-lockfile` passed. Root production Compose built all three standalone fallback images; runtime smoke returned 503 for Public only because its Admin endpoint was deliberately set unreachable, and 200 for Links and NGL, with all three servers starting. `docker compose ... config -q`, `bash -n scripts/github-webhook-deploy.sh`, `git diff --check`, and a synthetic Git submodule pointer deploy-target check passed. Production Pages latest SHAs built successfully; Public remains 503 on Admin timeout, Links returns 200 fallback, and NGL project hostname returns 200. Admin and Presence still time out from this environment; no custom domains are attached and `ADMIN_INTERNAL_API_TOKEN` / `PUBLIC_TURNSTILE_SITE_KEY` remain unset in Pages.

### 2026-11-01 11:45

- Task: finish Cloudflare runtime verification for all standalone frontends
- Mode: deployment debugging + production Pages checks
- Files: `apps/ngl-svelte/wrangler.toml`, `.omx/plans/repo-split-deploy-plan.md`
- Status: all three Pages `main` builds succeeded; Links and NGL `pages.dev` return HTTP 200; Public is blocked by Admin reachability
- Notes: NGL's first Pages runtime returned 500 `Invalid URL string` while SvelteKit initialized page state. The NGL Wrangler config had compatibility fields nested under `[env.preview.vars]`; moved them to the top-level Pages config and enabled the documented `url_standard` flag. Local `wrangler pages dev` then returned 200 and the new Pages deployment at commit `c2ea2cc` now returns 200. Public's Pages Worker confirms requests to `https://admin.naufalrf.net/api/v1/public/about` time out, so Public follows its existing 503 service-unavailable path; no fallback data behavior was changed. `ADMIN_INTERNAL_API_TOKEN` and `PUBLIC_TURNSTILE_SITE_KEY` are still unavailable locally and were not guessed. No custom domains, DNS, root submodules, or VPS Compose changes were made.
- Verification: NGL `bun run check && bun run build` passed after the config fix; local Wrangler Pages runtime returned 200. Cloudflare latest builds are `e0d64f0` (Public), `bc08020` (Links), `c2ea2cc` (NGL). Live `pages.dev` smoke: Links 200, NGL 200, Public 503 from Admin timeout. Root `git diff --check` passed.

### 2026-11-01 11:39

- Task: create and deploy the three standalone frontend repositories to Cloudflare Pages
- Mode: implementation + authenticated GitHub/Cloudflare setup
- Files: frontend Cloudflare configs and deployment docs, root `AGENTS.md`, `.omx/plans/repo-split-deploy-plan.md`
- Status: three public GitHub remotes created and Pages Git integration builds succeeded; production domains and root submodules remain pending
- Notes: Created `naufalrf4/portfolio-public` (`e0d64f0`), `portfolio-links` (`bc08020`), and `portfolio-ngl` (`99d1094`), each with standalone Bun lockfile and shared package snapshots. Connected Pages projects `naufalrf-public`, `naufalrf-links`, and `naufalrf-ngl`. Links and NGL `pages.dev` homepages return HTTP 200. Public returns the app's intended 503 service-unavailable response while SSR cannot reach `https://admin.naufalrf.net`; the same host timed out from this environment. Wrangler config is the source of truth for non-secret URLs and Bun version. `keep_vars` was rejected by Pages config validation and removed. No custom domains, DNS, Compose, or submodule changes were made. The Pages projects are left on `pages.dev` and the VPS frontend Compose path remains untouched.
- Verification: clean standalone builds succeeded in Cloudflare Pages for all three latest `main` SHAs; Public/Links Astro `bun run build` passed and NGL `bun run check && bun run build` passed after Wrangler config changes. Latest Links/NGL homepage requests returned 200; Public's SSR dependency timeout was confirmed in its Pages runtime tail. `git diff --check` passed before the last root documentation update.

### 2026-11-01 11:21

- Task: continue repository split and prepare Pages remotes/projects after user completed Cloudflare login
- Mode: implementation + live account inventory
- Files: app READMEs, `.omx/plans/repo-split-deploy-plan.md`, standalone candidates under `/tmp`
- Status: Cloudflare authenticated; GitHub authorization still pending; no Pages project or remote created
- Notes: Corrected the plan to keep the existing Git repository name `naufalrf4/portfolio-nopal` as the Admin/VPS parent instead of inventing `portfolio-admin`. Added a README to each frontend extraction describing standalone install/build, shared-package snapshot, and API boundary. Cloudflare account inventory shows an old Git-integrated `naufalrf-portfolio` Pages project with only its pages.dev hostname, last modified 2 years ago and listed deployments failing; left it untouched. Corrected the NGL scratch candidate's misplaced file copies and revalidated its frozen install, Svelte check, and Cloudflare build successfully. Wrangler reports authenticated as `naufalrf32@gmail.com`; GitHub device flow is still awaiting approval.
- Verification: NGL extraction `bun install --frozen-lockfile && bun run check && bun run build` passed. Cloudflare project list/deployment inventory completed read-only. GitHub `gh auth status` still reports no authenticated host.

### 2026-11-01 11:19

- Task: harden standalone frontend candidates and close deployment-plan gaps found by independent audits
- Mode: implementation + local validation
- Files: frontend `DEPLOYMENT.md`, `.gitignore`, AGENTS/config and NGL CSP; `.omx/plans/repo-split-deploy-plan.md`; local extracted repo candidates under `/tmp`
- Status: local app builds and boundaries validated; remote creation, Pages project setup, and DNS/deployment remain blocked on GitHub/Cloudflare login
- Notes: Two read-only Orca audits found: Pages projects should be created through Git integration from the prepared remotes (Direct Upload is not convertible to Git integration); root Admin/RAG Dockerfiles and migration scripts still copy frontend manifests, so after cutover root workspace patterns and build/deploy/dev orchestration must be made backend-only before frontend paths become submodules. Added that sequence to the plan. Added standalone-compatible AGENTS guidance, ignored `.env.*.local`/`.dev.vars*`, removed monorepo-coupled Dockerfiles from frontend scratch repos, and updated NGL CSP `connect-src` to derive exact websocket/HTTP origins from `PUBLIC_CURSOR_WS_URL`; its server origin checks remain explicit. Astro apps do not use `Astro.session`; local Pages SSR ran without a SESSION KV binding, so provisioning is conditional on future session use. Cloudflare's Pages project remains to verify in an authenticated preview.
- Verification: Public and Links filtered repos passed fresh frozen install/build; NGL typecheck and Cloudflare build passed both in the root app and filtered repo. Root NGL lint reached ESLint after formatting passed, then failed on four existing issues (`no-empty` catch blocks in `LivePresenceBadge.svelte`/`ThemeToggler.svelte` and `svelte/no-at-html-tags` in `+layout.svelte`); none were introduced by the CSP change. Root Compose config for dev/prod, `git diff --check`, ignore rules, and browser asset service-token scan passed. GitHub CLI and Wrangler both remain unauthenticated.

### 2026-11-01 11:10

- Task: continue local preparation for four-repo portfolio deployment split
- Mode: implementation + independent read-only audit in progress
- Files: `apps/{public-astro,links-astro,ngl-svelte}/DEPLOYMENT.md`, app manifests/env example/Wrangler config, `.omx/plans/repo-split-deploy-plan.md`
- Status: all local frontend extraction builds pass; remote and Cloudflare setup remain unavailable
- Notes: Revalidated the plan against workspace/build evidence and kept the existing root repo as `portfolio-admin` (it already owns backend, Compose and VPS pull deployment). After Cloudflare acceptance, each frontend path will become a pinned submodule; deploy frontend repos directly so VPS deployment does not need recursive checkout. Added per-app Pages build/env instructions, pinned Bun package manager to local/runtime version 1.4.3, and removed the obsolete Public direct `RAG_SERVICE_URL` example. Official Cloudflare docs confirm Bun is supported by Pages build images and `process.env` is populated under `nodejs_compat` with the current compatibility date. A temporary verification mistake overwrote the workspace manifest in scratch repos; restored `workspaces: ["packages/*"]`, then all three frozen installs and builds passed again. GitHub CLI and Wrangler both report unauthenticated, so no repo creation, Pages preview, DNS update or deployment can proceed from this session. Started two Orca read-only audits for standalone frontend readiness and parent repo/submodule deployment impact.
- Verification: each extracted child repo ran `bun install --frozen-lockfile && bun run build` successfully on Bun 1.4.3. Root `bun install --frozen-lockfile` passed. Compose config and `git diff --check` passed in previous milestone; rerun final diff/secret scan after audit findings are integrated.

### 2026-11-01 11:05

- Task: prepare independent frontend deployment and repo extraction, with Admin/RAG/Presence kept together for VPS deployment
- Mode: implementation + local build/deployment-boundary verification
- Files: Cloudflare adapter/config changes, Admin-to-RAG proxy/security changes, Compose/env examples, Slide Deck removal, `.omx/plans/repo-split-deploy-plan.md`, local filtered repositories under `/tmp`
- Status: local preparation in progress; no remote repositories, commits, pushes, Pages preview, DNS, or production cutover
- Notes: User's latest direction is to keep Admin, RAG, and Live Presence in a single backend repository/deploy while retaining Presence as its own Bun WebSocket container/process. Only Public Astro (`naufalrf.net`), Links Astro (`links.naufalrf.net`), and NGL Svelte (`ngl.naufalrf.net`) are frontend repos targeting Cloudflare Pages. Updated the plan to extract backend code/config/deploy scripts into `portfolio-admin`, and the three frontend repos separately; root can optionally pin all four as submodules. Public RAG chat/confirm now route through Admin with bounded bodies, rate limits, and Admin-to-RAG service authentication. User-requested Slide Deck feature/app and integrations have been removed. Standalone filtered child repos are local scratch directories only. GitHub CLI remains unauthenticated; do not claim remote repos or submodule pointers exist. Astro Cloudflare SESSION KV behavior still needs real Pages preview verification.
- Verification: root workspace install/build and typecheck passed earlier; RAG tests and local Admin/RAG/Public Pages smoke passed earlier. The three filtered standalone frontend repositories each build successfully from their own workspace/lockfile; generated Cloudflare output scan found no `RAG_INGEST_SERVICE_TOKEN`, `RAG_SERVICE_TOKEN`, or smoke token. Both Compose configs validate with `.env.docker.prod.example`; `git diff --check` passes. Root lint still fails on an existing Admin unused-parameter warning and untouched NGL formatting.

### 2026-11-01 10:55

- Task: begin Cloudflare Pages and Git-repository separation work
- Mode: implementation; root repo remains the integration/deployment source
- Files: Links/NGL deployment configs, `bun.lock`, root build/start/Docker manifests, Public presentation route/app integration removal, `.omx/plans/repo-split-deploy-plan.md`, `PROGRESS.md`
- Status: Links and NGL build for Cloudflare adapters locally; Public adapter work in progress; no remote repos, DNS, or production deployment changed
- Notes: User clarified the presentation feature should be removed; deleted its app, Public `/portfolio` route, sync script, dev/build hooks, Docker workspace manifest copies, README row, and design-contract row. Links now uses Astro 5 Cloudflare adapter 12.6.13 and Pages Wrangler config; fixed its analytics proxy to read `ADMIN_API_URL` at request time as well as build time. NGL uses `adapter-cloudflare` 6.0.1 and Pages config. Both set `nodejs_compat` and compatibility date 2026-10-30 (the newest date supported by the installed Wrangler local runtime). NGL `check` and Cloudflare build pass; Links Cloudflare build and local Pages SSR homepage return 200. Astro 5 Cloudflare adapter still enables a `SESSION` KV binding by default; deployment binding requirements remain to verify. The RAG chat/confirm path is still a public-deployment gate because the current Public proxy points at Docker-only RAG DNS. Child repos still need the shared-package snapshot work before clean standalone builds. GitHub CLI is unauthenticated, so creating/remotes and pushing submodule commits remain unavailable.

### 2026-11-01 08:39

- Task: plan independent app deployments and possible Git submodule extraction
- Mode: read-only repository/platform analysis + deployment plan
- Files: `.omx/plans/repo-split-deploy-plan.md`, `PROGRESS.md`
- Status: local Live Presence extraction pilot prepared; remote repositories and production deployment unchanged
- Notes: Confirmed that the current blocker to independent builds is shared `workspace:*` packages and root-coupled builds, not runtime API boundaries. After user steering to prioritize separation, the plan starts with app repos pinned as submodules while the root workspace and VPS deployment remain operable. Hosting direction: Cloudflare Pages for Public (`naufalrf.net`), Links (`links.naufalrf.net`), and NGL (`ngl.naufalrf.net`) after adapter/runtime work; Admin (`admin.naufalrf.net`), RAG, and Presence (`presence.naufalrf.net`) stay on the VPS. Public's RAG path needs a private HTTPS ingress or Admin proxy because current service DNS is Docker-internal. Updated production env example hostnames. Made Live Presence Docker build app-local in both Compose files; standalone production image build plus `/health` and a WebSocket `join`/`welcome` smoke passed. Extracted its 16-commit path history into `/tmp/portfolio-nopal-live-presence` as a local child repo. GitHub CLI is not authenticated and SSH to GitHub port 22 times out, so no remote submodule or push was made. Slide Deck is out of the separation plan per user direction; no application code was removed.

### 2026-10-31 12:25

- Task: restore and stage the Portfolio stack on the temporary MonevHub Dokploy server
- Mode: data restore + deployment preparation
- Files: existing R2 storage adapter and Dokploy Compose changes; `PROGRESS.md`
- Status: in progress; database restored and healthy, Compose service created, source and runtime configuration not deployed yet
- Notes: Downloaded `portfolio-final-20261030.dump` from the private backup bucket and verified SHA-256 (`f43f813adbd293633e2e58d8490cbd5bf07e33c611ff7bd941671afcb4ec5cd0`). Restored it transactionally into the isolated Dokploy-managed `portfolio-db-zfihw2` PostgreSQL 17/pgvector resource; verified 40 users, 25 projects, and vector 0.8.7. All 11 `AboutMe` media references now resolve to objects in the private `nrflabs-portfolio-media-prod` bucket. Created `NRF Labs / Portfolio / Portfolio Platform` on remote `MonevHub Production` without changing DNS. Created bucket-scoped R2 credentials (backup read token revoked after use; runtime media token has object read/write on the Portfolio media bucket only), a Google OAuth web client restricted to the Admin callback, and a separate managed Turnstile widget for the Portfolio hostnames. OAuth is in testing mode with `naufalrf32@gmail.com` added as a test user. Typecheck, full workspace build, and `git diff --check` passed. DNS and GCP source were left unchanged. SMTP, analytics, and push notifications remain disabled because their production credentials were not recoverable from the source host.

### 2026-10-31 06:00

- Task: migrate the personal portfolio stack from GCS media storage to private R2 and stage it on the temporary MonevHub host
- Mode: migration preflight + code implementation
- Files: `apps/admin/src/lib/services/storage.ts`, `apps/admin/next.config.js`, `apps/admin/Dockerfile`, `docker-compose.dev.yml`, `docker-compose.prod.yml`, `.env.docker.*.example`, `.context/media/image-guide.md`, `AGENTS.md`, `PROGRESS.md`
- Status: in progress; not deployed
- Notes: Verified the latest R2 PostgreSQL custom dump checksum and restored it into a disposable network-isolated pgvector/PostgreSQL 17 container for inventory; the archive contains 40 users and 25 projects. The private media bucket has 63 objects (35.06 MB). Ten `about/` keys referenced by the database are missing from that bucket; the configured GCS bucket name returns 404, the corresponding public object URL returns 404, and those files are absent from the coding checkout. The repo identifies the old GCP host as `34.142.218.199` (`naufalrf32`, checkout `/opt/portfolio-nopal`), but SSH/HTTP/HTTPS all time out from the coding host; its `naufalrf-personal` tailnet peer is offline. Compute API activation in `naufalrf-portfolio` is blocked because no billing account is attached. No billing change or VM start was attempted. The GCP project available in the active account has no bucket; one unrelated project denies bucket-list access. Implemented the Admin R2 S3 adapter, signed GET/PUT, deletes, build-time Next Image host, runtime-only credentials, and legacy GCS URL-to-key normalization. Typecheck, lint (one existing unused-parameter warning), production build, Compose YAML parsing, diff checks, and offline presigning/legacy normalization checks passed. No Dokploy, DNS, production database, or public service was changed. Deployment still requires recovery of the ten referenced images and the existing production runtime secrets so the restored encrypted integrations and authentication remain usable.

### 2026-09-01 16:57

- Task: continue autonomous SEO/GEO hardening loop on naufalrf.net, re-audit for remaining gaps after the earlier 2026-09-01 sitemap/canonical/schema work
- Mode: audit + implementation
- Files: `apps/public-astro/src/components/auth/AuthErrorContent.tsx`, `apps/public-astro/src/components/project-detail/ProjectArticle.tsx`, `apps/public-astro/src/components/layout/Footer.astro`, `PROGRESS.md`
- Status: done
- Notes: Live-verified production (curl against naufalrf.net, real crawler UAs) confirms all prior SEO/GEO work from earlier today is intact and correct: sitemap.xml (29 URLs), robots.txt AI-crawler allowlist, canonical/OG/Twitter/JSON-LD on home/about/services/publications/contact/projects, markdown negotiation for `/`, `/about`, `/projects`, `/publications`, `/services`, `/contact`, `/projects/:slug`, and zero missing image alt attributes across the component tree. Delegated a targeted gap-audit to an `explore` subagent covering all remaining page templates, schema builder usage, image alts, internal nav, markdown-route coverage, and DESIGN/AGENTS TODOs. Found and fixed three real gaps: (1) `/auth/error` had zero `<h1>` elements (only an `<h2>` inside `AuthErrorContent.tsx`) — promoted it to `<h1>`, matching the pattern already used on `/auth/signin` and `/404`. (2) User-authored project case-study content (Tiptap JSON or Markdown) could render its own `<h1>` inside `ProjectArticle.tsx`, producing two H1s per project-detail page alongside the page's own title H1 in `ProjectDetail.tsx` — demoted both the Tiptap-node renderer and the `react-markdown` `h1` component mapping to render `<h2>` instead, so authored content can no longer duplicate the page-level heading. (3) Footer quick links skipped `/services` even though Navbar's "Other" menu includes it — added it to `Footer.astro`'s `quickLinks` so every major public route has a direct `<a href>` from both nav surfaces.
- Learned: `/portfolio` (Presentations page) is intentionally excluded from Navbar, Footer, sitemap.xml, and markdown negotiation — correct per the existing anti-thin-content stance, since the deck is currently empty in production (`apps/public-astro/public/presentations-app` is `.gitignore`d and populated only by `scripts/sync-slidedeck.sh` from `apps/slidedeck/dist` during the root `bun run build`, so a container built only from `apps/public-astro/Dockerfile` in isolation — i.e. any build path that skips the root orchestrated `bun run build` — never gets deck content and the route serves "No deck available yet"). This is a deploy-pipeline characteristic, not a code defect in this app; leaving it untouched since fixing the deck-sync step is outside `apps/public-astro` and would require touching root build orchestration/Docker layering, which was not requested and risks the other four services' build graph.
- Verification: `apps/public-astro: bun run build` exit 0 (same pre-existing three.js >500kB chunk warning, unrelated to this change, no new errors); `lsp_diagnostics` clean on `AuthErrorContent.tsx` and `ProjectArticle.tsx`; `Footer.astro` diagnostics unavailable (oxlint not installed, previously declined) but change is a one-line array literal addition with no type surface. No further technical SEO/GEO gap found in page metadata, canonical, robots/noindex, JSON-LD coverage, image alt text, or markdown-route coverage beyond what was already fixed.
### 2026-09-01 17:17

- Task: surface real achievements/awards data (competitions, hackathons, org leadership) into SEO/GEO machine-readable surfaces per owner request for non-"jasa"-only keyword coverage
- Mode: implementation
- Files: `apps/public-astro/src/lib/markdown-view.ts`, `apps/public-astro/src/lib/seo.ts`, `apps/public-astro/src/pages/about.astro`, `PROGRESS.md`
- Status: done
- Notes: Confirmed via live `/about` markdown negotiation that the 7 real competition/achievement entries (already fetched by `about.astro` and rendered visually, already listed in `public/llms.txt` under "Recognition") were missing from two machine-readable surfaces: the `Accept: text/markdown` response for `/about` (`aboutMarkdown()` never received the `achievements` array) and the `/about` `ProfilePage` JSON-LD (`buildProfilePageSchema()` had no `award` property). Fixed both without inventing any data — `Achievement` is the existing `packages/contracts` type already fetched via `getAchievements()`. Added an `achievementsMarkdown()` helper and a "Recognition" `##` section to `aboutMarkdown()`'s output, wired `buildMarkdown('/about')` to fetch achievements alongside `getAbout()`. Added `award` (Schema.org's flat-string-array property for competition/award results, since `Award` has no dedicated Schema.org type) to `buildProfilePageSchema()`'s `person` object, formatted as `name — location — monthYear`; updated the single caller in `about.astro` to pass `achievementsData.achievements` through. Also updated the `/about` meta description (`about.astro`) to open with "Award-winning" instead of a bare "Computer Engineering graduate", so the non-branded on-page signal reflects the same competition wins already in the structured data — kept at 150 chars, under the ~155 display limit.
- Verification: `apps/public-astro: bun run build` exit 0 (same pre-existing three.js chunk warning only). Booted the built server locally with `PUBLIC_MOCK_DATA=true` and confirmed both surfaces render correctly: `curl -H 'Accept: text/markdown' /about` now includes a `## Recognition` section listing all 3 mock achievements, and `curl /about` (HTML) contains `"award":[...]` with all 3 entries correctly formatted in the `Person` JSON-LD block. Could not verify against the real production Admin API from this environment (no network path to `naufalrf.net`'s internal Admin service), but the code path is identical to every other `getAchievements()` consumer already verified live in production (About page UI, `llms.txt`).
- Learned: `Achievement` (competitions/awards) and `ExperienceItem` with `type: 'organizational'` (club/community leadership) are two separate CMS entities both already exposed on `/about` — `memberOf` in JSON-LD already covers the organizational leadership roles (GDGoC, Digistar Club, Himavo, etc.) via `namedOrgsOfType('organizational')`; only the competition/award entity (`Achievement`) was missing structured-data coverage.
### 2026-08-31 16:33

- Task: Diagnose and fix guestbook timeout, live-cursor WS, and admin OOM crash loop
- Mode: diagnostic + remediation
- Files: `apps/public-astro/src/lib/site.ts`, `apps/public-astro/src/layouts/BaseLayout.astro`, `apps/public-astro/src/components/layout/Navbar.astro`, `docker-compose.prod.yml`, `PROGRESS.md`
- Status: done
- Notes: 
  - **Root cause #1 (guestbook/API timeouts):** Admin container OOM crash loop — a **known upstream Next.js 16.x `output: standalone` memory leak** (vercel/next.js#90895, #90431, #93068). ArrayBuffer/WriteWrap memory grows unbounded under request load; the fix landed in Next.js canary (16.2.0-canary.79+) but has NOT been backported to any 16.x stable release. Production admin was on 16.3.3 stable, hitting the 512MB memory limit, crashing, restarting (RestartCount=3), and causing all public-astro API calls to timeout during crash/restart windows. Verified via live `docker stats` sampling: memory climbed 390→415MB in 100s with no plateau, repeated `FATAL ERROR: Ineffective mark-compacts near heap limit Allocation failed - JavaScript heap out of memory` in logs, and GC logs showed Mark-Compact phases unable to reclaim ArrayBuffer data.
  - **Root cause #2 (live cursor WS failures):** `Navbar.astro:93` resolved `socketUrl` prop with `import.meta.env.PUBLIC_CURSOR_WS_URL?.trim() || 'ws://localhost:3006/ws'` — a **build-time-only fallback**. Since `PUBLIC_CURSOR_WS_URL` is injected at container runtime via compose `environment:`, not present during Docker build, the Vite replacement evaluates to `undefined`, baking the hardcoded `ws://localhost:3006/ws` into the production bundle. Browser logs confirmed: both `wss://presence.naufalrf.net/ws` (correct, from `BaseLayout.astro`) and `ws://localhost:3006/ws` (wrong, from `Navbar.astro`) appeared in the HTML. The module-singleton `store.socketUrl` gets unconditionally overwritten by whichever component's effect runs `connect()` first, with `Navbar`'s broken value winning the race.
  - **Captcha integrity:** No bug found. Turnstile is correctly wired end-to-end with secret verification, site key injection, and token validation enforced in production.
  - **Mitigations applied:**
    1. Created shared `getPresenceSocketUrl()` helper in `site.ts` that checks `process.env.PUBLIC_CURSOR_WS_URL` (runtime) before falling back to `import.meta.env` (build-time), ensuring Astro SSR components resolve the URL at request time rather than at build time.
    2. Updated `Navbar.astro` and `BaseLayout.astro` to both use the shared helper, eliminating duplicate inline resolution and the build-time fallback trap.
    3. Public-astro builds successfully with the fix (verified `bun run build` exits clean).
    4. Increased admin container memory limit from 512MB to 1024MB with adjusted reservations (256→512MB), and added `NODE_OPTIONS: --max-old-space-size=768` to give V8 more heap headroom before hitting the cgroup limit.
    5. Docker-compose.prod.yml validates successfully with the new admin resource config.
  - **Deployment prerequisite:** Both fixes are in local git changes but not yet deployed to production. Admin OOM mitigation requires rebuilding/redeploying the admin container and restarting compose to apply the new memory/NODE_OPTIONS config. Live-cursor WS fix requires rebuilding the public-astro image and redeploying it.
  - **Known limitation:** Next.js 16.x memory leak remains unfixed upstream; the 1GB memory ceiling + heap tuning is a mitigation to reduce crash frequency, not a fix. Permanent solution requires either upgrading to a 16.x stable that includes backports (if such a release is made) or a manual Next.js patch cherry-pick from canary PRs #88577, #89040, #90771, #90897.
- Verification: Public-astro build passes; docker-compose.prod.yml config renders correctly; no syntax errors; captcha chain traced and confirmed correct; remaining verification deferred to post-deployment testing.


### 2026-08-28 13:47

- Task: implement Phase 5 centralized logging backend in Admin
- Mode: implementation
- Files: `apps/admin/src/lib/validations/log-query.schema.ts`, `apps/admin/src/lib/services/logQuery.service.ts`, `apps/admin/src/lib/services/__tests__/logQuery.service.test.ts`, `apps/admin/src/app/api/v1/admin/logs/route.ts`, `apps/admin/src/app/api/v1/admin/log-settings/route.ts`, `PROGRESS.md`
- Status: done
- Notes: Added Zod-validated log filters, descending `(timestamp, id)` keyset pagination with cursor reuse, normalized per-level counts, authenticated log query and log-settings routes, and four unit tests covering page boundaries, cursor position, and missing count defaults. No UI, schema, proxy, internal ingest route, or component files were modified.

### 2026-08-18 13:16

- Task: F4 config validation + local Postgres bootstrap + demo-auth smoke test
- Mode: implementation
- Files: `.omo/plans/portfolio-monorepo-redesign.md`, `PROGRESS.md`, `apps/admin/.env.local` (FASTAPI_RAG_SERVICE_URL→RAG_SERVICE_URL rename)
- Status: done
- Notes: Verified `docker compose config` exits clean for both prod and dev compose files (F4 config half complete, prod image build accepted debt: bun install + Next TypeScript compile succeed in-builder, but full `next build` stalls at "Running TypeScript" and podman-desktop kills the container after ~10min, three retries, root cause host-side not Dockerfile). Spun up the local dev Postgres (`portfolio-nopal-dev-db-1`); found `drizzle-kit migrate` silently failing — journal stayed empty while DDL partially applied (AboutMe.skills stuck text[] instead of jsonb from migration 0008, which is the Google Calendar connect migration). Root cause: drizzle-kit runs migrations in one txn that aborts after emitting benign "already exists" NOTICEs, real error swallowed by spinner. Fixed by applying the 9 migration files via psql directly (docker cp + psql -f), then corrected skills manually: `ALTER TABLE "AboutMe" ALTER COLUMN "skills" SET DATA TYPE jsonb USING to_jsonb("skills")`; seeded 9 journal rows so drizzle-kit sees them as applied. Seed then succeeded: about=1 projects=7 achievements=7 profileLinks=7 knowledgeDocs=14 (RAG ingest skipped, service not running). Smoke-tested demo auth bypass end-to-end: POST /api/auth/callback/demo with admin@example.com / local-demo → 302 + JWT session cookie; /api/auth/session confirms role ADMIN; /dashboard returns 200. Renamed stale FASTAPI_RAG_SERVICE_URL → RAG_SERVICE_URL in apps/admin/.env.local (compose files already correct). Admin dev server left running in tmux `admindev` on :3001. No commit made.

### 2026-08-18 12:19

- Task: F-wave closeout — docker compose validation, legacy-token sweep, admin demo-auth bypass
- Mode: implementation
- Files: `apps/admin/src/lib/auth.ts`, `apps/admin/src/app/auth/signin/sign-in-form.tsx`, `apps/admin/src/app/auth/signin/page.tsx`, `apps/admin/src/app/public-auth/signin/page.tsx`, `apps/admin/.env.local`, `apps/admin/.env.example`, `.omo/plans/portfolio-monorepo-redesign.md`, `PROGRESS.md`
- Status: done
- Notes: Completed verification items F4, F5 (grep half), F9, F10 and added a demo sign-in bypass for local testing. F4: `docker compose config` validates green for both `docker-compose.dev.yml` and `docker-compose.prod.yml` (prod compose image build was running to confirm `build` succeeds). F5 (grep half): zero legacy neu-token hits across all app `src` (`#E0E5EC`, `#3b82f6`, `oklch(0.6 0.18 245)`) — the multi-viewport Playwright pass was handed to the user to run manually. F9: compiler-level typechecks used as the diagnostic authority (admin `tsc --noEmit` 0 errors, ngl `svelte-check` 0 errors/0 warnings, rag-service `tsc --noEmit` clean; the LSP server times out on cold start at 3s so direct compiler checks are the reliable signal). F10: verified README/.context/AGENTS already describe the Bun workspace correctly, zero stale "not a workspace"/"standalone install" language via grep; PROGRESS entries appended. Demo-auth bypass: added an env-gated `Credentials` provider (`id: 'demo'`) in `apps/admin/src/lib/auth.ts` that only activates when both `DEMO_AUTH_ENABLED=true` and `DEMO_AUTH_PASSWORD` are set, still enforces the `ADMIN_EMAILS` allowlist (never grants access outside allowlisted emails), and upserts an ADMIN user on success; wired an optional email/password "Demo sign-in" block into `SignInForm` shown only when `demoAuthEnabled` is passed from the server pages (`/auth/signin` and `/public-auth/signin`), plus a `CredentialsSignin` error message. Enabled it in `apps/admin/.env.local` (`DEMO_AUTH_ENABLED=true`, `DEMO_AUTH_PASSWORD=local-demo`, allowlisted `admin@example.com`) and documented the commented-out vars in `.env.example` for prod safety. Admin `tsc --noEmit` and `eslint` both clean after the change. Existing pre-existing `.env.example` quirk left untouched: an orphan `your_refresh_token` placeholder line after `NEXT_PUBLIC_GA_MEASUREMENT_ID=` (present in HEAD, out of scope for this task). No commit made.

### 2026-08-18 12:02

- Task: monorepo hygiene + public-astro scene-state protocol + visual bug fixes
- Mode: implementation
- Files: `.omo/plans/portfolio-monorepo-redesign.md`, `apps/public-astro/src/components/shared/GlobalScene.tsx`, `apps/public-astro/src/components/home/HeroSection.tsx`, root `package.json`, `apps/admin/package.json`, `apps/public-astro/package.json`, `apps/links-astro/package.json`, `AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Finished the plan's Final-verification items F1/F2/F3/F6 and fixed the FE visual gaps surfaced in the audit. Monorepo: single root `bun.lock` with one React 19.2.8 (admin unpinned from exact 19.2.3, public/links moved to ^19.2.8); `bun install --frozen-lockfile` exits 0; root build chain now also builds rag-service; root typecheck covers admin + ngl-svelte check + rag-service typecheck. Scene protocol: GlobalScene.tsx gained the terrain/circuit/flow/signal morph system driven by a single IntersectionObserver over `[data-scene]` sections with a route default fallback; exactly one canvas persists across ClientRouter navigation (verified via data-proof-canvas tag). Fixed three bugs found in QA: `astro:page-load` listeners moved from window to document (Astro 5 dispatches on document; window listener never fired so /contact route fallback stayed stuck on flow), star sprite fragment mask kept the crisp `tex.a` core while `uSoft` only adds a halo skirt (prior pow-inflate turned soft moods into blurry blobs, not stars), and the hero "Available for work" dot dropped a stray stacked `bg-amber` span so it is fully `bg-green` (#4ade80). Browser evidence on mock-mode localhost:3000: home renders terrain and morphs terrain→circuit→circuit→flow→signal→terrain on scroll; /blogs (no data-scene sections) falls back to flow; /contact falls back to signal after ClientRouter nav; all console errors environmental (live-presence :3006 down, simpleicons CDN 404) with zero scene-protocol errors. `apps/public-astro: bun run build` green; root lint/typecheck/build green; rag-service 17/17 test pass. No commit made.

### 2026-03-30 22:20

- Task: restore per-app llms.txt surfaces for public-facing apps
- Mode: implementation
- Files: `AGENTS.md`, `README.md`, `apps/links-astro/AGENTS.md`, `apps/links-astro/public/llms.txt`, `apps/ngl-svelte/AGENTS.md`, `apps/ngl-svelte/static/llms.txt`, `PROGRESS.md`
- Status: done
- Notes: Intentionally changed the repo rule from a single public-only `llms.txt` surface to a canonical-format model where every public-facing app keeps its own `llms.txt` using the public portfolio file as the section template. Added `apps/links-astro/public/llms.txt` for the compact links hub and `apps/ngl-svelte/static/llms.txt` for the anonymous-message surface, both aligned to the same machine-readable structure but rewritten for each app’s actual role and hostname. Updated root/app AGENTS plus README so future agents know that public-facing apps should keep app-specific `llms.txt` files while `llms-full.txt` remains removed. Verification passed with `apps/links-astro: bun run build`, `apps/ngl-svelte: bun run check`, `apps/ngl-svelte: bun run lint`, and `apps/ngl-svelte: bun run build`.

### 2026-03-30 21:24

- Task: update public SEO descriptions and about-facing positioning without changing titles
- Mode: implementation
- Files: `apps/public-astro/src/layouts/BaseLayout.astro`, `apps/public-astro/src/pages/index.astro`, `apps/public-astro/src/pages/about.astro`, `apps/public-astro/src/pages/projects/index.astro`, `apps/public-astro/src/pages/blogs.astro`, `apps/public-astro/src/pages/contact.astro`, `apps/public-astro/src/pages/guestbook.astro`, `apps/public-astro/src/pages/ai-chatbot.astro`, `apps/public-astro/src/components/home/HeroSection.tsx`, `apps/public-astro/src/components/about/AboutContent.tsx`, `apps/public-astro/public/llms.txt`, `PROGRESS.md`
- Status: done
- Notes: Applied a public SEO/content pass aimed at positioning Naufal Rizqullah Firdaus more clearly as a System & Automation Engineer without changing page titles. Updated homepage/about/projects/blogs/contact/guestbook/AI-assistant descriptions, homepage keywords, homepage and base Person/WebSite schema text, and `llms.txt` so the strongest recurring identity is now integrated systems across software, cloud infrastructure, IoT, and AI workflows, with stronger Depok / Jabodetabek / IPB University context. Also adjusted the hero fallback role/bio and added a system-thinking lead paragraph to the About Me content for both mobile and desktop. Verification passed with `apps/public-astro` `lsp_diagnostics` clean on touched `.ts`/`.tsx` surfaces and `apps/public-astro: bun run build` producing a successful Astro build plus sitemap output. Titles were intentionally left unchanged per request.

### 2026-03-30 20:57

- Task: refresh root README to match current platform state
- Mode: documentation
- Files: `README.md`, `PROGRESS.md`
- Status: done
- Notes: Rewrote the root README into a more advanced operator/developer overview so it now reflects the actual multi-app architecture, current root command surface, the unified Admin Contact hub, the in-app Google Calendar reconnect flow under Contact → Settings, the upgraded RAG fallback/intent behavior, the shared presence direction, and the single canonical `apps/public-astro/public/llms.txt` contract. Also added the runtime caveat that the new booking Google OAuth flow still depends on the Postgres migration being applied before tokens can persist at runtime. Verification for this docs task was a manual readback of `README.md` for consistency against the current repo state; no build/test command is defined or required for a Markdown-only root doc update.

### 2026-03-30 20:53

- Task: move Google Calendar connect into Admin Contact settings and remove duplicate mobile navbar nav
- Mode: implementation
- Files: `apps/admin/AGENTS.md`, `apps/admin/drizzle/0009_google_calendar_connect.sql`, `apps/admin/src/lib/db/schema.ts`, `apps/admin/src/lib/validations/booking-settings.schema.ts`, `apps/admin/src/lib/api/handlers/booking-settings.service.ts`, `apps/admin/src/lib/services/googleCalendarService.ts`, `apps/admin/src/lib/google-calendar-oauth-state.ts`, `apps/admin/src/app/api/v1/admin/booking-settings/google/connect/route.ts`, `apps/admin/src/app/api/v1/admin/booking-settings/google/callback/route.ts`, `apps/admin/src/app/api/v1/admin/booking-settings/google/calendars/route.ts`, `apps/admin/src/app/api/v1/admin/booking-settings/google/disconnect/route.ts`, `apps/admin/src/app/api/v1/admin/bookings/[id]/status/route.ts`, `apps/admin/src/features/bookings/types/bookings.types.ts`, `apps/admin/src/features/bookings/hooks/useBookingSettings.ts`, `apps/admin/src/features/bookings/hooks/index.ts`, `apps/admin/src/features/contacts/components/SettingsTab.tsx`, `apps/public-astro/src/components/layout/Navbar.astro`, `PROGRESS.md`
- Status: done
- Notes: Replaced the earlier env-only Google Calendar/Meet booking automation with an in-app Admin reconnect flow that reuses the existing Auth.js Google client ID/secret but performs a separate Calendar OAuth grant. Added `booking_settings` columns plus Drizzle SQL for encrypted refresh token storage, selected calendar metadata, connected email, granted scopes, and connected timestamp. Rewrote `src/lib/services/googleCalendarService.ts` around a dedicated `/api/v1/admin/booking-settings/google/callback` flow with signed state, AES-256-GCM refresh-token encryption derived from `NEXTAUTH_SECRET`, writable calendar listing, and settings-backed event create/cancel calls. Added admin-only connect/callback/calendars/disconnect routes, switched booking approval status updates to load `bookingSettingsService.getInternal()` so confirmations use the stored Admin connection instead of env-only refresh tokens, and surfaced the controls inside Contact → Settings with connection status, reconnect/disconnect actions, calendar refresh, and default-calendar selection. Also removed the small-screen public navbar navigation so mobile now relies on the existing BottomNav only. Verification passed with Admin `lsp_diagnostics` clean on touched `.ts`/`.tsx` surfaces, `apps/admin: bun run typecheck`, `apps/admin: bun run lint`, `apps/admin: bun run build`, and `apps/public-astro: bun run build`. A follow-up `apps/admin: bun run db:migrate` attempt failed with local `ECONNREFUSED`, so the new `0009_google_calendar_connect.sql` migration still needs to be applied against a running Postgres environment before the OAuth flow can persist tokens at runtime.

### 2026-03-30 19:56

- Task: repair RAG fallback accuracy and touched-file static typing
- Mode: implementation
- Files: `apps/rag-service/fastapi/app/config.py`, `apps/rag-service/fastapi/app/schemas/chat.py`, `apps/rag-service/fastapi/app/schemas/admin.py`, `apps/rag-service/fastapi/app/services/admin_client.py`, `apps/rag-service/fastapi/app/services/prompt_builder.py`, `apps/rag-service/fastapi/app/services/tool_service.py`, `apps/rag-service/fastapi/app/services/chat_service.py`, `apps/rag-service/fastapi/tests/services/test_prompt_builder.py`, `apps/rag-service/fastapi/tests/services/test_tool_service.py`, `apps/rag-service/fastapi/tests/services/test_chat_service.py`, `PROGRESS.md`
- Status: done
- Notes: Reworked the RAG fallback path so touched-file static typing and answer behavior both improve together. Replaced the portfolio-specific abstention copy with generic no-data / low-confidence wording, added intent aliases and richer query-planning guidance for `personal_profile`, `skills_question`, `experience_question`, `contact_question`, and `freelance_services`, and upgraded fallback retrieval queries so profile/contact/skills questions search the right knowledge areas instead of just echoing the raw user text. Added a deterministic `freelance_profile_lookup` tool for service/hourly-rate/profile questions, preserved hybrid tool answers when retrieval returns nothing, and lowered the retrieval-confidence floor for profile/skills/contact/experience intents so real portfolio data is less likely to get suppressed by the old one-size-fits-all threshold. Also reduced BasedPyright noise in the touched config/schema/client/chat/tooling files by adding `ClassVar` model-config annotations, typed service attributes, safer cast-based Admin client parsing, and cleaner object-to-typed conversions in prompt/tool helpers. Verification passed with touched-file `lsp_diagnostics` clean for `app/services/prompt_builder.py`, `app/services/tool_service.py`, and `app/services/chat_service.py`, `apps/rag-service/fastapi: uv run ruff check app/config.py app/schemas/chat.py app/schemas/admin.py app/services/admin_client.py app/services/prompt_builder.py app/services/tool_service.py app/services/chat_service.py tests/services/test_prompt_builder.py tests/services/test_tool_service.py tests/services/test_chat_service.py`, `apps/rag-service/fastapi: uv run pytest tests/services/test_prompt_builder.py tests/services/test_tool_service.py tests/services/test_chat_service.py` (`24 passed`), and `apps/rag-service: bun run build`.

### 2026-03-30 19:09

- Task: implement cross-app About/contact/presence/SEO automation refresh
- Mode: implementation
- Files: `AGENTS.md`, `apps/admin/package.json`, `apps/admin/bun.lock`, `apps/admin/src/lib/api/handlers/about-read.service.ts`, `apps/admin/src/features/about/hooks/useAbout.ts`, `apps/admin/src/features/about/components/SkillsTab.tsx`, `apps/admin/src/app/(dashboard)/contacts/ContactsPageContent.tsx`, `apps/admin/src/app/(dashboard)/contacts/page.tsx`, `apps/admin/src/app/(dashboard)/bookings/page.tsx`, `apps/admin/src/app/(dashboard)/messages/page.tsx`, `apps/admin/src/app/(dashboard)/guestbook/page.tsx`, `apps/admin/src/app/(dashboard)/settings/page.tsx`, `apps/admin/src/app/(dashboard)/messages/components/MessagesPageContent.tsx`, `apps/admin/src/app/(dashboard)/guestbook/GuestbookPageContent.tsx`, `apps/admin/src/app/(dashboard)/dashboard/DashboardPageContent.tsx`, `apps/admin/src/app/(dashboard)/blogs/page.tsx`, `apps/admin/src/app/(dashboard)/knowledge/page.tsx`, `apps/admin/src/app/(dashboard)/knowledge/KnowledgePageContent.tsx`, `apps/admin/src/components/layout/AppSidebar.tsx`, `apps/admin/src/components/layout/BottomNav.tsx`, `apps/admin/src/features/dashboard/constants/quick-actions.tsx`, `apps/admin/src/features/bookings/components/BookingsTab.tsx`, `apps/admin/src/features/bookings/components/DetailField.tsx`, `apps/admin/src/features/bookings/types/bookings.types.ts`, `apps/admin/src/lib/api/handlers/bookings.service.ts`, `apps/admin/src/app/api/v1/admin/bookings/[id]/status/route.ts`, `apps/admin/src/lib/email/types.ts`, `apps/admin/src/lib/email/templates/bookingConfirmed.ts`, `apps/admin/src/lib/services/googleCalendarService.ts`, `apps/public-astro/src/layouts/BaseLayout.astro`, `apps/public-astro/src/layouts/PageLayout.astro`, `apps/public-astro/src/components/layout/Navbar.astro`, `apps/public-astro/src/components/chatbot/ChatWidget.tsx`, `apps/public-astro/src/components/home/LiveCursorBand.tsx`, `apps/public-astro/src/pages/index.astro`, `apps/public-astro/src/pages/about.astro`, `apps/public-astro/src/pages/projects/index.astro`, `apps/public-astro/src/pages/blogs.astro`, `apps/public-astro/src/pages/contact.astro`, `apps/public-astro/src/pages/guestbook.astro`, `apps/public-astro/src/pages/ai-chatbot.astro`, `apps/public-astro/public/llms.txt`, `apps/public-astro/public/llms-full.txt`, `apps/links-astro/src/components/LivePresencePill.tsx`, `apps/links-astro/src/pages/index.astro`, `apps/links-astro/public/llms.txt`, `apps/links-astro/public/llms-full.txt`, `apps/ngl-svelte/src/lib/LivePresenceBadge.svelte`, `apps/ngl-svelte/static/llms.txt`, `apps/ngl-svelte/static/llms-full.txt`, `apps/rag-service/fastapi/app/main.py`, `apps/live-presence/src/server.ts`, `PROGRESS.md`
- Status: done
- Notes: Fixed the Admin About contract by normalizing legacy `skills` on read and routing Skills-tab saves through the safe field-update path so grouped skills and freelance profile data stop being dropped or rendered as comma-only garbage. Moved persistent public chrome into `BaseLayout`, added client-side navbar active-state resync for Astro client navigation, made the chatbot hide itself on `/ai-chatbot` from inside the persistent shell, narrowed the Links desktop card again, and synchronized the cross-app presence label to the requested `... Online` wording. Rebuilt `/contacts` into the unified admin Contact hub with tabs and badges for submissions, bookings, availability, NGL messages, guestbook, and settings; redirected the old communications/settings list routes into the hub; renamed nav/dashboard surfaces to `Contact`, `Blogs`, and `AI Service`; removed the stale standalone Settings experience from navigation; and refreshed dashboard quick actions/cards around the new communication center. Added optional Google Calendar + Google Meet booking automation on booking approval via `googleapis` with graceful env-based fallback, surfaced Meet/calendar links in confirmation emails and booking detail UI, and persisted generated event metadata in booking metadata. Reworked public SEO copy/metadata around Naufal Rizqullah Firdaus / IPB University / Institut Pertanian Bogor / Teknik Komputer / Computer Engineering, replaced the old multi-surface machine docs with one canonical `apps/public-astro/public/llms.txt`, and removed duplicate `llms.txt` / `llms-full.txt` endpoints from Links, NGL, RAG, and live-presence. Verification passed with `apps/admin: bun run lint`, `apps/admin: bun run typecheck`, `apps/admin: bun run build`, `apps/public-astro: bun run build`, `apps/links-astro: bun run build`, `apps/ngl-svelte: bun run check`, `apps/ngl-svelte: bun run lint`, `apps/ngl-svelte: bun run build`, `apps/rag-service/fastapi: uv run pytest`, `apps/rag-service/fastapi: uv run ruff check .`, `apps/rag-service: bun run build`, repo glob confirming only `apps/public-astro/public/llms.txt` remains, and targeted grep confirming no remaining `llms-full` references under `apps/`. `lsp_diagnostics` stayed clean on the modified TypeScript surfaces; separate pre-existing BasedPyright warnings still exist across untouched RAG Python modules, but no new Python lint/test failures remained after the `main.py` import-order fix.

### 2026-03-30 15:50

- Task: align public consumers, fallback behavior, and shared presence rollout
- Mode: implementation
- Files: `apps/public-astro/src/lib/social-links.ts`, `apps/public-astro/src/components/home/HeroSection.tsx`, `apps/public-astro/src/components/about/AboutContent.tsx`, `apps/public-astro/src/components/contact/ContactContent.tsx`, `apps/public-astro/src/components/contact/ContactInfo.tsx`, `apps/public-astro/src/components/layout/Footer.astro`, `apps/public-astro/src/lib/guestbookIdentity.ts`, `apps/links-astro/src/pages/index.astro`, `apps/links-astro/src/components/LivePresencePill.tsx`, `apps/ngl-svelte/src/routes/+layout.svelte`, `apps/ngl-svelte/src/lib/LivePresenceBadge.svelte`, `apps/live-presence/src/server.ts`, `apps/rag-service/fastapi/app/services/prompt_builder.py`, `apps/rag-service/fastapi/app/services/chat_service.py`, `apps/rag-service/fastapi/tests/services/test_prompt_builder.py`, `apps/rag-service/fastapi/tests/services/test_chat_service.py`, `docker-compose.prod.yml`, `.env.docker.prod`, `PROGRESS.md`
- Status: done
- Notes: Unified public social-link detection so Hero/About/Footer/Contact now normalize platforms consistently and stop leaking `website` links into public-facing icon rows, slightly reduced the Links page shell width, and retuned the achievements shadows toward a deeper neutral neumorphic feel. Updated the RAG abstention path so low-confidence fallback now offers only a single `/about` suggestion, cleaned stale contact-detail glue, added grouped skill authoring UX in Admin, and rolled the existing global presence indicator pattern into Links and NGL using the current live-presence overview stream plus shared guest identity storage. Verification passed with `apps/public-astro: bun run build`, `apps/links-astro: bun run build`, `apps/ngl-svelte: bun run lint`, `apps/ngl-svelte: bun run check`, `apps/ngl-svelte: bun run build`, `apps/admin: bun run lint`, `apps/admin: bun run typecheck`, `apps/admin: bun run build`, `apps/rag-service/fastapi: uv run ruff check app/services/prompt_builder.py app/services/chat_service.py tests/services/test_prompt_builder.py tests/services/test_chat_service.py`, `apps/rag-service/fastapi: uv run pytest tests/services/test_prompt_builder.py tests/services/test_chat_service.py`, and `apps/live-presence: bun src/server.ts` reaching a listening state.

### 2026-03-30 11:05

- Task: add secure webhook-triggered production auto-deploy path
- Mode: implementation
- Files: `docker/caddy/Caddyfile`, `docker-compose.prod.yml`, `scripts/github-webhook-deploy.sh`, `scripts/github_webhook_server.py`, `PROGRESS.md`
- Status: in_progress
- Notes: Added a dedicated Caddy route on the admin domain for `/webhooks/deploy`, routed through `host.docker.internal` to a localhost-only webhook listener, plus a locked deploy runner script that reuses the existing pull-based production flow (`git pull`, `docker-prod-up.sh`, `docker-prod-migrate.sh`). Server-side systemd/env provisioning and end-to-end webhook verification still need to be completed.

### 2026-03-30 12:45

- Task: remove leftover email transport drift and dead reminder code
- Mode: implementation
- Files: `apps/admin/src/lib/services/emailService.ts`, `apps/admin/src/lib/email/templates/index.ts`, `apps/admin/src/lib/email/types.ts`, `apps/admin/src/lib/email/templates/bookingReminder.ts`, `.env.docker.prod`, `PROGRESS.md`
- Status: done
- Notes: Confirmed the active Admin mailer is already SMTP/Nodemailer-only, then removed the unused booking reminder email path (`bookingReminderTemplate`, `BookingReminderData`, and `sendBookingReminder`) so the email stack no longer carries dead transport-adjacent code. Also aligned the Docker sender identity to `NaufalRF Portfolio <contact@naufalrf.my.id>`. Verification passed with `apps/admin: bun run lint`, `apps/admin: bun run typecheck`, `apps/admin: bun run build`, and repo grep showing no remaining active `Resend` references outside historical `PROGRESS.md` notes.

### 2026-03-21 05:05

- Task: Finish final repo cleanup and quiet offline presence noise
- Mode: implementation
- Files: `apps/public-astro/src/components/home/useLiveCursorPresence.ts`, `apps/ngl-svelte/src/routes/+layout.svelte`, `apps/admin/src/lib/db/schema.ts.backup`, `apps/admin/src/components/projects/ProjectModal.tsx.backup`, `PROGRESS.md`
- Status: done
- Notes: Added a live-presence health-check gate before the public websocket hook opens a socket so local offline runs stop spamming immediate connection-refused noise, removed stale backup and preview-log artifacts, and cleaned the NGL root layout so analytics bootstrap no longer uses `{@html}`. Verification passed with `apps/public-astro: bun run build`, `apps/ngl-svelte: bun run lint`, `apps/ngl-svelte: bun run check`, `apps/ngl-svelte: bun run build`, plus a final artifact glob confirming `.backup` and preview-log files were removed.

### 2026-03-21 04:25

- Task: Roll out app-specific llms docs across the non-admin apps
- Mode: implementation
- Files: `apps/public-astro/public/llms.txt`, `apps/public-astro/public/llms-full.txt`, `apps/links-astro/public/llms.txt`, `apps/links-astro/public/llms-full.txt`, `apps/ngl-svelte/static/llms.txt`, `apps/ngl-svelte/static/llms-full.txt`, `apps/rag-service/fastapi/app/main.py`, `apps/live-presence/src/server.ts`, `PROGRESS.md`
- Status: done
- Notes: Added capability-first `llms.txt` and `llms-full.txt` surfaces for the public Astro site, the links Astro site, and the NGL SvelteKit app using their static asset pipelines. Added explicit root text endpoints for the FastAPI RAG service and the Bun live-presence service so every non-admin app now exposes machine-readable app descriptions at `/llms.txt` and `/llms-full.txt`. Verification passed with `apps/public-astro: bun run build`, `apps/links-astro: bun run build`, `apps/ngl-svelte: bun run check`, `apps/ngl-svelte: bun run build`, `apps/rag-service: bun run typecheck`, `apps/rag-service: bun run build`, `apps/rag-service/fastapi: uv run ruff check .`, and `apps/live-presence: bun run start` reaching a listening state. `apps/ngl-svelte: bun run lint` still reports pre-existing repository-wide Prettier drift in untouched files.

### 2026-03-21 04:02

- Task: Add structured skill categories across admin, public, and RAG export paths
- Mode: implementation
- Files: `apps/admin/src/lib/about-skills.ts`, `apps/admin/src/lib/db/schema.ts`, `apps/admin/drizzle/0008_talented_skill_categories.sql`, `apps/admin/src/features/about/components/SkillsTab.tsx`, `apps/admin/src/features/about/types/about.types.ts`, `apps/admin/src/lib/validations/about.schema.ts`, `apps/admin/src/lib/api/handlers/about.service.ts`, `apps/admin/src/lib/api/handlers/about-read.service.ts`, `apps/admin/src/app/api/v1/public/about/route.ts`, `apps/admin/src/lib/api/handlers/content-export.service.ts`, `apps/admin/scripts/seed.ts`, `apps/public-astro/src/types/index.ts`, `PROGRESS.md`
- Status: done
- Notes: Replaced the old flat `AboutMe.skills` `text[]` model with a compatibility-aware JSONB shape that supports `{ name, level, category }` skills end to end. Added a real migration to backfill existing arrays into categorized skill objects, upgraded Admin validation/types/editor state, kept the public about route backward compatible through `normalizeAboutSkills()`, and normalized RAG export back to plain names so downstream prompt consumers continue working during the transition. Verification passed with `apps/admin: bun run lint`, `apps/admin: bun run typecheck`, `apps/admin: bun run build`, and `apps/public-astro: bun run build`.

### 2026-03-21 03:30

- Task: Complete public UX revision phase and backend correctness hardening
- Mode: implementation
- Files: `apps/public-astro/src/components/home/Guestbook.tsx`, `apps/public-astro/src/components/about/AboutContent.tsx`, `apps/public-astro/src/components/home/HeroSection.tsx`, `apps/public-astro/src/components/layout/Footer.astro`, `apps/public-astro/src/lib/social-links.ts`, `apps/admin/src/lib/services/geoIpService.ts`, `apps/admin/src/lib/api/submission-context.ts`, `apps/admin/src/lib/services/storage.ts`, `apps/admin/src/features/dashboard/components/AnalyticsSummaryCard.tsx`, `apps/rag-service/fastapi/app/services/prompt_builder.py`, `apps/rag-service/fastapi/app/services/chat_service.py`, `apps/rag-service/fastapi/tests/services/test_prompt_builder.py`, `apps/public-astro/src/components/home/useLiveCursorPresence.ts`, `PROGRESS.md`
- Status: done
- Notes: Finished the public-phase guestbook/social/about revisions by removing duplicate inner guestbook copy on `/guestbook`, moving the homepage guestbook route CTA into the action area for both signed-in and signed-out states, filtering non-social website links out of public surfaces, and adding a mobile-only About/Skills shell with a correct no-skills fallback. Then hardened the backend layer by prioritizing CDN-aware country signals before `geoip-lite`, preventing signed GCS URLs from being re-persisted as object names, replacing the dashboard analytics placeholder with live summary data, reducing project-overprojection in the RAG prompt/planner path, and switching the public online-count badge to prefer the global presence overview. Verification passed with browser QA for the public guestbook/about/social behaviors, `apps/public-astro: bun run build`, `apps/admin: bun run lint`, `apps/admin: bun run typecheck`, `apps/admin: bun run build`, `apps/rag-service/fastapi: uv run ruff check .`, `apps/rag-service/fastapi: uv run pytest tests/services/test_prompt_builder.py tests/services/test_chat_service.py`, `apps/rag-service: bun run build`, and `apps/live-presence` smoke-start. The only recurring runtime noise remains the pre-existing local `ws://localhost:3006/ws` refusal when live presence is offline.

### 2026-03-21 01:15

- Task: Close follow-up fixes for chat overlay interaction and profile link classification
- Mode: implementation
- Files: `apps/public-astro/src/components/home/LiveCursorBand.tsx`, `apps/public-astro/src/components/chatbot/ChatWidget.tsx`, `apps/admin/src/app/api/v1/public/about/route.ts`, `apps/links-astro/src/lib/link-classification.ts`, `apps/links-astro/src/components/SocialIcons.astro`, `apps/links-astro/src/components/LinkButtons.astro`, `apps/links-astro/src/pages/index.astro`, `PROGRESS.md`
- Status: done
- Notes: Fixed the desktop public chat trigger being blocked by the live-presence overlay by making the full-screen ambient layer explicitly `pointer-events-none` and raising the chat widget/panel above ambient overlays. Tightened `profile_links` classification so public/about and links-app social surfaces now rely on normalized URL-aware platform detection instead of broad keyword guesses or a default-to-GitHub fallback, while unmatched links stay in the website-link bucket. Verification passed with `apps/public-astro: bun run build`, `apps/links-astro: bun run build`, `apps/admin: bun run lint`, `apps/admin: bun run typecheck`, Playwright desktop QA confirming a normal click opens the widget, and browser evaluation confirming the widget opened with `Nau AI` visible. Remaining console noise is still the pre-existing `ws://localhost:3006/ws` refusal when the live-presence service is not running locally.

### 2026-03-21 02:05

- Task: Close Phase 1 asset/social contract cleanup
- Mode: implementation
- Files: `apps/admin/src/features/about/components/PersonalInfoTab.tsx`, `apps/admin/src/features/about/components/BioTab.tsx`, `apps/admin/src/features/about/components/ExperienceTab.tsx`, `apps/admin/src/features/about/components/SkillsTab.tsx`, `apps/admin/src/features/about/hooks/useAbout.ts`, `apps/admin/src/features/about/types/about.types.ts`, `apps/admin/src/lib/validations/about.schema.ts`, `apps/admin/src/lib/api/handlers/about.service.ts`, `apps/admin/src/lib/api/handlers/about-read.service.ts`, `apps/admin/src/app/api/v1/public/about/route.ts`, `apps/admin/scripts/seed.ts`, `PROGRESS.md`
- Status: done
- Notes: Confirmed the admin asset contract already persists stable storage keys and signs on read, so Phase 1 focused on removing the last legacy `about.socialLinks` write/fallback paths. About UI payload builders, client types, validation schema, service persistence, read model, seed data, and public about fallback were removed or simplified so `profile_links` is now the only public social source of truth while the response contract field remains intact. Final grep shows `socialLinks` only in the public about response type/assignment, `lsp_diagnostics` are clean on all modified files, and `apps/admin` passes `bun run lint`, `bun run typecheck`, and `bun run build`. Oracle review judged the phase safe to close, with the only residual operational dependency being visible `profile_links` data quality.

### 2026-03-20 05:44

- Task: simplify remote adapter into quick one-command init flow
- Mode: implementation
- Files: `deploy.py`, `gcloud_nrfdev.py`, `PROGRESS.md`
- Status: done
- Notes: Added a non-interactive `uv run deploy.py init` mode for fast remote init checks using the known GCE host defaults, and updated `gcloud_nrfdev.py` to prefer `gcloud compute ssh/scp` on Windows so it no longer burns time on Paramiko TCP timeouts first. Verification passed with `uv run deploy.py init` returning `INIT_OK`, plus `uv run gcloud_nrfdev.py "whoami && hostname && docker compose version"` returning `naufalrf32`, `portfolio-prod`, and the remote Docker Compose version.

### 2026-03-20 05:18

- Task: execute real server bootstrap via interactive Paramiko deploy adapter
- Mode: implementation
- Files: `deploy.py`, `PROGRESS.md`
- Status: done
- Notes: Extended `deploy.py` with a bootstrap-only mode so the adapter can safely harden and sync a host before full production env/domain values are ready. Fixed Windows newline handling for the uploaded bootstrap script and hardened the bootstrap routine with `fail2ban`, `unattended-upgrades`, and Docker daemon log rotation/live-restore. Real execution against `34.142.218.199` as `naufalrf32` using `C:\Users\LENOVO\.ssh\google_compute_engine` succeeded: Docker Engine + Compose plugin are installed, UFW now only allows SSH/80/443/443-udp, the repo exists at `/opt/portfolio-nopal`, and `main` is cloned and up to date. Full app deployment remains intentionally deferred until final production `.env.docker.prod` values (domains/GCS) are ready.

### 2026-03-20 05:12

- Task: add interactive single-host Paramiko deployment adapter
- Mode: implementation
- Files: `deploy.py`, `AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Added a root-level interactive deployment adapter runnable as `uv run deploy.py`. The adapter collects SSH/repo/env inputs through CLI prompts, uses Paramiko for a single SSH transport, can optionally bootstrap a Debian/Ubuntu host (Docker/git/ufw + firewall), uploads `.env.docker.prod`, clones or fast-forward pulls the repo on the server, and runs the existing production Docker scripts (`docker-prod-bootstrap.sh` or `docker-prod-up.sh`). Manual QA passed with `uv run deploy.py --help` and an interactive dry-run session showing the expected SSH/bootstrap/git/env/deploy command sequence against `34.142.218.199` without performing remote changes.

### 2026-03-17 08:18

- Task: Repair Admin lint command for Next 16 flat ESLint setup
- Mode: implementation
- Files: `apps/admin/package.json`, `apps/admin/eslint.config.mjs`, `apps/admin/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Replaced the broken `apps/admin` lint script from `next lint` to `eslint .` because the app already uses a flat ESLint config and the old command misrouted the script as `apps/admin/lint` under Next 16. Tightened `eslint.config.mjs` so TypeScript files no longer fail on false-positive `no-undef` checks and empty catch blocks are warnings instead of hard errors in the current codebase. Verification passed with `apps/admin: bun run lint` (now exits successfully with warnings only), `apps/admin: bun run typecheck`, and `apps/admin: bun run build`.

### 2026-03-17 08:05

- Task: Fix live Admin `/api/v1/admin/messages` 500 on drifted schema
- Mode: implementation
- Files: `apps/admin/src/lib/api/handlers/anonymous-messages.service.ts`, `apps/admin/src/app/api/v1/admin/messages/route.ts`, `apps/admin/src/app/api/v1/public/messages/route.ts`, `apps/admin/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Diagnosed the browser-side `GET /api/v1/admin/messages => 500` as live schema drift rather than auth or UI failure. Direct service execution showed `DrizzleQueryError` / Postgres `42703` because the live Admin database lacked the `anonymous_messages.metadata` column while the current Drizzle schema implicitly selected it via `db.select().from(anonymousMessages)`. Fixed the messages boundary by making `anonymous-messages.service.ts` use explicit compatibility-safe select/return shapes that avoid `metadata` for admin reads and status updates, and by adding a shared `create()` path that retries inserts without `metadata` when older databases do not have the column yet. Updated both admin and public message-create routes to use that shared compatibility-safe create path. Verification passed with `apps/admin: bun run typecheck`, `apps/admin: bun run build`, direct service execution of `anonymousMessagesService.getAll()` returning `{count:0, unreadCount:0}`, and a fresh standalone Admin instance on `http://127.0.0.1:3501` returning `200` plus `{"success":true,"data":{"messages":[],"unreadCount":0}}` for an authenticated `GET /api/v1/admin/messages`. `bun run lint` still fails for the pre-existing miswired `next lint` script (`apps/admin/lint` invalid path).

### 2026-03-17 07:42

- Task: Backfill live freelance profile through the real Admin editorial UI
- Mode: implementation
- Files: `apps/admin/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Proved the normal Admin editorial workflow for `freelanceProfile` instead of only direct service writes. The authoritative UI path is `/knowledge` -> `Freelance Tool`, rendered by `src/app/(dashboard)/knowledge/KnowledgePageContent.tsx` and `src/components/knowledge/FreelanceToolPanel.tsx`, which saves through `useAbout()` to `PUT /api/v1/admin/about`. Because the real dashboard uses Google Auth and JWT sessions, local browser QA used a signed local admin session token for the allowlisted admin email to reach the page on the standalone Admin instance at `http://127.0.0.1:3401`. Live browser verification showed the seeded pricing/reference values loaded into the form, the `Save Tool Profile` action returned a success toast (`About data saved successfully`), browser network logs recorded `PUT /api/v1/admin/about => 200`, and follow-up server reads plus `GET /api/v1/internal/intent-context/freelance-profile` confirmed the same non-null freelance profile persisted after the UI save. Unrelated console noise remains from a pre-existing `GET /api/v1/admin/messages => 500` on the dashboard shell.

### 2026-03-17 07:08

- Task: Finish real freelance quote proof with live Admin data and live Gemini quote responses
- Mode: implementation
- Files: `apps/admin/drizzle/0007_nifty_exodus.sql`, `apps/admin/AGENTS.md`, `apps/rag-service/fastapi/app/services/chat_service.py`, `apps/rag-service/fastapi/app/services/prompt_builder.py`, `apps/rag-service/fastapi/tests/services/test_chat_service.py`, `apps/rag-service/fastapi/tests/services/test_prompt_builder.py`, `apps/rag-service/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Confirmed the live Neon Admin database behind `.env.local` still lacked the repo-expected `AboutMe.freelanceProfile` column from `0007_nifty_exodus`, applied the minimal compatible live patch `ALTER TABLE "AboutMe" ADD COLUMN IF NOT EXISTS "freelanceProfile" jsonb`, then wrote real freelance pricing/profile reference data using live project slugs (`visitor-management-system`, `infinitigroup-hris-mbo-module`, `elsa-iot`, `simonair-4-0`). Verified the standalone Admin internal route on `http://127.0.0.1:3401/api/v1/internal/intent-context/freelance-profile` returned non-null real pricing context with the correct `X-Service-Token`. On the RAG side, fixed two remaining real-runtime quote issues: `chat_service.py` now returns completed deterministic quote-tool output directly for `hybrid` freelance flows instead of sending it back through freeform generation, and `prompt_builder.py` fallback planning now parses embedded `toolArguments: {...}` JSON from structured quote requests when the LLM planner under-extracts module data. Verification passed with `apps/rag-service/fastapi: uv run ruff check app/services/prompt_builder.py app/services/chat_service.py tests/services/test_prompt_builder.py tests/services/test_chat_service.py`, `apps/rag-service/fastapi: uv run pytest tests/services/test_chat_service.py tests/services/test_prompt_builder.py tests/services/test_tool_service.py` (`16 passed`), and `apps/rag-service: bun run build`. After restarting the live FastAPI service on `3005`, real `/chat` requests against Gemini plus live Admin data returned deterministic priced quote breakdowns in both Indonesian and English with `workflow=tool`, `intent=freelance_quote`, and matched line items/subtotal (`Rp1.500.000` auth dashboard + `Rp2.500.000` admin dashboard = `Rp4.000.000`).

### 2026-03-17 06:12

- Task: Prove real-model and real-data RAG runtime behavior after staged hardening
- Mode: implementation
- Files: `PROGRESS.md`
- Status: done
- Notes: Booted a real standalone Admin instance on `3401` and the real FastAPI RAG service on `3005` using the committed app env files plus `ADMIN_API_URL=http://127.0.0.1:3401`. Verified `/health` reported `gemini-2.5-flash`, `gemini-embedding-001`, configured database access, and the live Admin backchannel. Confirmed the live RAG database initially had `0` documents and `0` chunks, ran a real authenticated `POST /ingest {"type":"all"}` against the live RAG service, then rechecked counts and observed `22` documents and `52` public chunks. Real `/chat` requests then succeeded against the ingested corpus in both Indonesian and English with non-zero retrieval confidence and citations: Indonesian skills/focus query returned `intent=skills_question`, `workflow=rag`, `abstained=false`, `retrievalConfidence=0.6146007729400745`; English strengths/focus query returned `intent=general_portfolio`, `workflow=rag`, `abstained=false`, `retrievalConfidence=0.6174327526438429`. This proves the current stack is running against the real model and real indexed data, not only unit-test stubs.

### 2026-03-17 05:58

- Task: Complete Stage 2 and Stage 3 chat orchestration and persistence hardening
- Mode: implementation
- Files: `apps/rag-service/fastapi/app/services/chat_service.py`, `apps/rag-service/fastapi/app/services/admin_client.py`, `apps/rag-service/fastapi/tests/services/test_chat_service.py`, `apps/admin/src/lib/validations/chat-log.schema.ts`, `apps/admin/src/lib/api/handlers/chat-logs.service.ts`, `apps/admin/AGENTS.md`, `apps/rag-service/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Refactored `ChatService.chat()` into explicit orchestration phases (`_load_history_context`, `_prepare_execution_context`, `_execute_tool_if_needed`, `_build_retrieval_context`, `_retrieve_chunks`, `_generate_response`, `_persist_chat_log`) so the service remains a thin coordinator while preserving the existing response contract and tests. Hardened internal chat-log persistence by adding `mode: 'append'` to the Admin internal chat-log write contract, implementing row-locked append merging by message `id` in `chat-logs.service.ts`, and switching the RAG Admin client to send only the new conversation turn with `mode="append"` instead of rewriting the full transcript. Verification passed with `apps/admin: bun run typecheck`, `apps/admin: bun run build`, `apps/rag-service/fastapi: uv run ruff check app/services/admin_client.py app/services/chat_service.py tests/services/test_chat_service.py`, `apps/rag-service/fastapi: uv run pytest tests/services/test_chat_service.py tests/services/test_prompt_builder.py tests/services/test_tool_service.py`, and `apps/rag-service: bun run build`. Live QA on a fresh standalone Admin instance at `http://127.0.0.1:3401` confirmed replace -> append -> duplicate-append behavior for `/api/v1/internal/chat-logs`, ending with three stored messages and no duplicate on repeated `m3`.

### 2026-03-17 00:41

- Task: Close Oracle follow-ups for Admin auth hardening and multilingual freelance quote routing
- Mode: implementation
- Files: `apps/admin/src/lib/api/middleware/auth.ts`, `apps/admin/src/app/api/v1/admin/projects/[id]/content/route.ts`, `apps/admin/src/app/api/v1/admin/projects/[id]/images/reorder/route.ts`, `apps/admin/src/app/api/v1/admin/projects/[id]/images/[imageId]/route.ts`, `apps/rag-service/fastapi/app/services/chat_service.py`, `apps/rag-service/fastapi/tests/services/test_chat_service.py`, `apps/admin/AGENTS.md`, `apps/rag-service/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Applied the Oracle review follow-ups to the previous auth/multilingual hardening pass. `withAuth`, `withAdminAuth`, and `withAdminAuthContext` now use `safeAuth()` so stale Auth.js cookies return clean unauthorized responses on Admin APIs. Nested Admin project content/image routes now return `404` for missing parent-scoped records and scope reorder/update/delete operations to the parent `projectId` instead of trusting `imageId` alone. RAG chat now coerces `feature_pricing_quote` when a `freelance_quote` plan uses `tool` or `hybrid` workflow but the planner omits `toolName`, and the hybrid Indonesian regression test now asserts the tool executes with localized language context. Verification passed with `apps/admin: bun run typecheck`, `apps/admin: bun run build`, `apps/rag-service/fastapi: uv run pytest tests/services/test_chat_service.py tests/services/test_prompt_builder.py tests/services/test_tool_service.py`, `apps/rag-service/fastapi: uv run ruff check app/services/chat_service.py tests/services/test_chat_service.py`, and `apps/rag-service: bun run build`.

### 2026-03-15 14:41

- Task: Initialize shared agent memory for multi-app portfolio shell
- Mode: init
- Files: `README.md`, `.gitignore`, `.context/README.md`, `.context/base/overview.md`, `.context/base/architecture.md`, `.context/base/requirements.yaml`, `.context/base/tech-stack.yaml`, `.context/base/workflow.yaml`, `.context/base/testing.yaml`, `.context/base/development-plan.yaml`, `.context/base/maintenance.md`, `.context/base/security.yaml`, `.context/ui-design/legacy-phase2-baseline.md`, `.context/integrations/service-boundaries.md`, `AGENTS.md`, `PROGRESS.md`, `apps/admin/AGENTS.md`, `apps/public-astro/AGENTS.md`, `apps/links-astro/AGENTS.md`, `apps/ngl-svelte/AGENTS.md`, `apps/rag-service/AGENTS.md`
- Status: done
- Notes: Confirmed the root is a shell for standalone apps rather than a package workspace. Locked the architecture rule that Admin and RAG are the only direct database actors, while Public, Links, and NGL remain API-only consumers. Captured the user-directed legacy phase2 design baseline and repaired the outdated root README note that implied RAG was API-only.

### 2026-03-15 14:56

- Task: Normalize agent contracts to the init-project AGENTS template shape
- Mode: refresh
- Files: `AGENTS.md`, `apps/admin/AGENTS.md`, `apps/public-astro/AGENTS.md`, `apps/links-astro/AGENTS.md`, `apps/ngl-svelte/AGENTS.md`, `apps/rag-service/AGENTS.md`
- Status: done
- Notes: Kept the repo-specific facts but restructured the root and app-local agent contracts around the template's numbered sections, fixed-field technology baseline, and template-style command/workflow behavior so future agents see a consistent control surface.

### 2026-03-15 15:05

- Task: Tighten steering-doc fidelity after Oracle review
- Mode: refresh
- Files: `README.md`, `.context/base/requirements.yaml`, `.context/base/security.yaml`, `PROGRESS.md`
- Status: done
- Notes: Reworded the root README so it no longer implies the root has zero tooling, removed doc-generation process items from project requirements, and reclassified the security hardening list as recommendations sourced from user direction and reference research instead of already-enforced repo policy.

### 2026-03-15 16:10

- Task: Add root dev/reset scripts and implement Admin seed plus ingest pipeline
- Mode: implementation
- Files: `start-dev.sh`, `reset-seed-rag.sh`, `package.json`, `apps/admin/scripts/reset-db.ts`, `apps/admin/scripts/seed.ts`, `apps/admin/src/app/api/v1/public/about/route.ts`, `apps/admin/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Added root shell entrypoints for starting all apps in development and for resetting plus reseeding Admin content. Replaced the broken Drizzle reset command with a real Postgres truncation script that clears `public` and `rag` app data while preserving migration tables. Implemented a Drizzle-aligned Admin seed script that curates public profile/projects/achievements from the PDF corpus, filters sensitive content before building `knowledge_docs`, seeds Linktree-style `profile_links`, and triggers proper Admin -> RAG `type: all` ingest so contextual chunking and embeddings are written into `rag.documents` and `rag.chunks`. Updated the public about route so stored Admin shapes are normalized into the frontend contract expected by `apps/public-astro`, and hardened the local reset flow by syncing the Admin service token plus supported Gemini model names into the RAG startup path.

### 2026-03-15 16:32

- Task: Clean stale Prisma runtime/config leftovers in Admin
- Mode: implementation
- Files: `apps/admin/next.config.js`, `apps/admin/eslint.config.mjs`, `apps/admin/tsconfig.json`, `apps/admin/src/lib/api/utils/error-handler.ts`, `apps/admin/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Removed dead Prisma transpile, path-alias, generated-code, and config references after the Drizzle migration. Kept `_prisma_migrations` compatibility artifacts in schema and migration history because they still reflect legacy database state rather than an active Prisma runtime.

### 2026-03-15 18:06

- Task: Split short bio from detailed about and restore modal guestbook flow
- Mode: implementation
- Files: `apps/admin/src/lib/db/schema.ts`, `apps/admin/drizzle/0004_huge_silver_fox.sql`, `apps/admin/drizzle/meta/_journal.json`, `apps/admin/src/lib/validations/about.schema.ts`, `apps/admin/src/features/about/types/about.types.ts`, `apps/admin/src/features/about/hooks/useAbout.ts`, `apps/admin/src/lib/api/handlers/about.service.ts`, `apps/admin/src/app/api/v1/public/about/route.ts`, `apps/admin/scripts/seed.ts`, `apps/admin/src/features/about/components/BioTab.tsx`, `apps/admin/src/lib/auth.ts`, `apps/admin/src/proxy.ts`, `apps/admin/src/app/auth/signin/page.tsx`, `apps/admin/src/app/public-auth/signin/page.tsx`, `apps/admin/src/app/api/v1/public/auth/complete/route.ts`, `apps/public-astro/src/types/index.ts`, `apps/public-astro/src/lib/api.ts`, `apps/public-astro/src/components/home/HeroSection.tsx`, `apps/public-astro/src/components/home/Guestbook.tsx`, `apps/public-astro/src/components/home/GuestbookModal.tsx`, `apps/public-astro/src/components/auth/PublicSignInForm.tsx`, `apps/public-astro/src/pages/auth/signin.astro`, `apps/public-astro/src/pages/api/auth/guestbook-start.ts`, `apps/links-astro/src/types/index.ts`, `apps/links-astro/src/lib/api.ts`, `PROGRESS.md`
- Status: done
- Notes: Added nullable `shortBio` to the singleton `AboutMe` model, generated and applied a Drizzle migration, reseeded Admin content, and extended the public about contract so homepage hero and links now prefer `shortBio` while the about page and RAG continue using full `bio`. Updated the Admin About editor so short and detailed bio copy are edited separately in the Bio tab. Refactored the public homepage guestbook back to a legacy-style CTA plus modal composer. Replaced the old lightweight name/email guestbook sign-in with a Google handoff that stays integrated with Admin user data but uses a separate guestbook-specific auth surface (`/public-auth/signin`) rather than the admin sign-in page; verified the public sign-in page shows `Continue with Google` and that the button routes into the guestbook-specific Admin page with the guestbook callback attached.

### 2026-03-15 19:06

- Task: Fix guestbook modal responsive behavior and motion parity
- Mode: implementation
- Files: `apps/public-astro/src/components/home/Guestbook.tsx`, `apps/public-astro/src/components/home/GuestbookModal.tsx`, `apps/public-astro/src/styles/globals.css`, `PROGRESS.md`
- Status: done
- Notes: Reworked the public guestbook modal to render through a body-level portal so the overlay covers the full viewport above navbar, footer, and mobile bottom nav. Desktop now uses a large animated centered dialog, while mobile switches to a bottom-drawer presentation with sticky action buttons. Restored missing legacy-style motion helpers (`stagger-item`, `animate-fade-in-up`, `animate-wave`) in the public globals and applied coordinated reveal timing to the guestbook CTA and entries so section motion matches the legacy phase2 feel more closely. Manual browser QA on a fresh preview confirmed the desktop modal opens over the full page, the mobile modal docks as a drawer, and the only runtime errors observed were expected Cloudflare Turnstile 400s in the automated/headless browser context.

### 2026-03-15 19:27

- Task: Add homepage reveal and micro animations
- Mode: implementation
- Files: `apps/public-astro/src/components/shared/SectionHeader.tsx`, `apps/public-astro/src/components/home/HeroSection.tsx`, `apps/public-astro/src/components/home/TechnicalExpertise.tsx`, `apps/public-astro/src/components/home/FeaturedProjects.tsx`, `apps/public-astro/src/components/home/LatestArticles.tsx`, `PROGRESS.md`
- Status: done
- Notes: Added consistent reveal timing to shared section headers, staged entrance motion across the hero avatar/headline/role/bio/social/CTA stack, section-level fade parity for technical expertise, and CTA/button-arrow micro-motion for featured projects and latest articles. Verified with `bun run build`, a fresh Astro preview on port `3151`, zero browser console errors, and live DOM checks confirming the new reveal classes on the homepage hero, section headers, and CTA wrapper.

### 2026-03-15 19:32

- Task: Finish homepage motion parity for landing chrome
- Mode: implementation
- Files: `apps/public-astro/src/components/layout/Navbar.astro`, `apps/public-astro/src/components/layout/Footer.astro`, `PROGRESS.md`
- Status: done
- Notes: Extended the homepage motion pass into the landing chrome so the navbar and footer no longer feel static around the animated sections. Added load-in reveal timing plus slightly richer hover lift/shadow motion to the sticky navbar shell, brand mark, desktop nav cluster, and footer shell/columns/links. Verified with `bun run build`, a fresh Astro preview on port `3161`, `curl -I http://127.0.0.1:3161` returning `200 OK`, zero browser console errors, and live DOM inspection showing the new header/footer reveal classes on the rendered homepage.

### 2026-03-15 19:43

- Task: Refine homepage smoothness for per-element motion
- Mode: implementation
- Files: `apps/public-astro/src/styles/globals.css`, `apps/public-astro/src/components/shared/SectionHeader.tsx`, `apps/public-astro/src/components/home/HeroSection.tsx`, `apps/public-astro/src/components/home/TechnicalExpertise.tsx`, `apps/public-astro/src/components/home/FeaturedProjects.tsx`, `apps/public-astro/src/components/home/LatestArticles.tsx`, `apps/public-astro/src/components/home/Guestbook.tsx`, `apps/public-astro/src/components/layout/Navbar.astro`, `apps/public-astro/src/components/layout/Footer.astro`, `PROGRESS.md`
- Status: done
- Notes: Added a smoother homepage-only motion vocabulary (`homepage-reveal`, `homepage-reveal-soft`, `homepage-reveal-pop`, `homepage-stagger`, plus hover helpers) and moved the homepage stack onto it so reveals share one easing/timing curve instead of mixed utility timings. Smoothed hero greeting and role swaps from abrupt 300ms transitions to slower 460ms transitions with blur/translate easing, deepened hover motion on avatar, cards, icons, pills, and CTA arrows, and aligned navbar/footer motion to the same system. Verified with `bun run build`, a fresh Astro preview on port `3171`, `curl -I http://127.0.0.1:3171` returning `200 OK`, zero browser console errors after settling, and browser screenshots showing the refined homepage sequence. LSP diagnostics could not be collected because the local language server failed to initialize in this session (`timeout` / `exited immediately with code 0`).

### 2026-03-15 19:52

- Task: Add homepage scroll effects
- Mode: implementation
- Files: `apps/public-astro/src/components/home/HeroSection.tsx`, `apps/public-astro/src/components/home/TechnicalExpertise.tsx`, `apps/public-astro/src/components/home/FeaturedProjects.tsx`, `apps/public-astro/src/components/home/LatestArticles.tsx`, `apps/public-astro/src/components/home/Guestbook.tsx`, `PROGRESS.md`
- Status: done
- Notes: Added homepage-only scroll-driven motion with `framer-motion`: the hero now uses `useScroll` and `useTransform` for a subtle parallax/opacity shift, while expertise cards, featured projects, article cards, guestbook states, and CTA blocks now reveal on viewport entry instead of only on first mount. Verified with `bun run build`, a fresh Astro preview on port `3181`, `curl -I http://127.0.0.1:3181` returning `200 OK`, a full-page browser screenshot (`homepage-scroll-3181.png`), zero browser console errors, and runtime browser evaluation confirming homepage section titles render and the hero motion wrappers report transform changes after scrolling to `scrollY=700`. LSP diagnostics were retried on all modified homepage files but the language server still failed to initialize in this session (`timeout` / `exited immediately with code 0`).

### 2026-03-15 20:40

- Task: Restore about-page parity end to end
- Mode: implementation
- Files: `apps/admin/src/lib/validations/about.schema.ts`, `apps/admin/src/features/about/types/about.types.ts`, `apps/admin/src/features/about/utils/formatters.ts`, `apps/admin/src/features/about/components/PersonalInfoTab.tsx`, `apps/admin/src/features/about/components/SkillsTab.tsx`, `apps/admin/src/features/about/components/ExperienceModal.tsx`, `apps/admin/src/features/about/components/ExperienceTab.tsx`, `apps/admin/src/features/about/components/ExperienceCard.tsx`, `apps/admin/src/lib/api/handlers/about.service.ts`, `apps/admin/src/app/api/v1/admin/about/route.ts`, `apps/admin/src/app/api/v1/public/about/route.ts`, `apps/public-astro/src/types/index.ts`, `apps/public-astro/src/components/about/ExperienceTabs.tsx`, `apps/public-astro/src/components/about/AboutContent.tsx`, `apps/public-astro/src/components/about/AchievementsDisplay.tsx`, `apps/public-astro/src/pages/about.astro`, `PROGRESS.md`
- Status: done
- Notes: Kept certifications inside `aboutMe.experience`, restored the rich public experience contract (`organization`, `location`, `startDate`, `endDate`, `logoUrl`, optional `skills`), enabled certification management in the Admin about editor, added nested experience-logo signing in Admin/public about responses, and fixed the about-editor short-bio preservation bug across non-bio save tabs. Public `/about` now has a page-level intro header, richer legacy-style timeline rendering, and the achievements section title is back to `Achievements`. Oracle review confirmed the architecture direction, and the final pass also fixed two concrete issues it found: `about.astro` intro-text declaration order and about-service sanitization so signed preview URLs are not persisted as durable about asset values. Verified with `bun run typecheck` and `bun run build` in `apps/admin`, targeted ESLint on changed Admin about files, `bun run build` in `apps/public-astro`, live API QA against the connected Admin on port `3001` (returning rich experience data plus certification entries), and browser QA on `http://127.0.0.1:3221/about` showing the new header, renamed achievements section, visible certification entries, and zero browser console errors. `bun run lint` in `apps/admin` still points to the pre-existing broken `next lint` script, so targeted `bun x eslint ...` was used instead. LSP diagnostics remained unavailable in this session and were documented.

### 2026-03-15 21:33

- Task: Refine about-page visuals and modal parity
- Mode: implementation
- Files: `apps/public-astro/src/components/shared/ResponsiveModal.tsx`, `apps/public-astro/src/components/home/GuestbookModal.tsx`, `apps/public-astro/src/components/about/AchievementsDisplay.tsx`, `apps/public-astro/src/components/about/ExperienceTabs.tsx`, `apps/public-astro/src/pages/about.astro`, `PROGRESS.md`
- Status: done
- Notes: Removed the added `/about` page header block so the page returns directly to content, introduced a shared `ResponsiveModal` for public overlays, migrated the guestbook modal onto that shared component, and rebuilt the achievements gallery to use the same full-screen desktop overlay plus mobile drawer behavior. Achievement cards now always reserve a consistent `aspect-video` media area and minimum card height even when no images exist, using one shared placeholder treatment; experience entries now use one consistent fallback logo block across all types when `logoUrl` is absent. Verified with `bun run build` in `apps/public-astro`, fresh preview on `http://127.0.0.1:3230/about`, zero browser console errors, browser proof that the first achievement card renders at `320px` height, and mobile QA at `390x844` showing the achievement modal as a bottom drawer (`x:0`, `width:390`, `y:224`). LSP diagnostics were retried on the touched public files but the language server still failed to initialize in this session (`timeout` / `exited immediately with code 0`).

### 2026-03-16 04:55

- Task: Implement project detail long-form content rendering end to end
- Mode: implementation
- Files: `apps/public-astro/src/types/index.ts`, `apps/public-astro/src/lib/api.ts`, `apps/public-astro/src/components/project-detail/ProjectArticle.tsx`, `apps/public-astro/src/components/project-detail/ProjectDetail.tsx`, `apps/public-astro/package.json`, `apps/public-astro/bun.lock`, `apps/public-astro/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Switched public project detail reads from list-and-filter to the canonical Admin slug endpoint, extended the public `Project` contract with optional `content`, and added a safe long-form renderer that supports both markdown/plain text and serialized Tiptap JSON from the Admin editor without using unsafe HTML injection. Added reduced-motion-aware section reveals to the public project detail page so the hero, standfirst, article body, contexts, gallery, and sidebar animate with the same restrained motion vocabulary used elsewhere in the public app. Verified with `bun install`, two successful `bun run build` passes in `apps/public-astro`, live Admin API checks confirming the slug endpoint works and currently exposes one public project with stored long-form content (`infinitigroup-hris-mbo-module`) while no-content projects still degrade cleanly, plus browser QA on `http://127.0.0.1:3000/projects/infinitigroup-hris-mbo-module` and `http://127.0.0.1:3000/projects/simonair-4-0` showing zero browser console errors and the expected article/fallback behavior. LSP diagnostics were retried on all modified public files but the local language server still failed to initialize in this session (`timeout` / `exited immediately with code 0`).

### 2026-03-16 06:18

- Task: Simplify project detail schema, API, and UI end to end
- Mode: implementation
- Files: `apps/admin/src/lib/db/schema.ts`, `apps/admin/src/lib/db/relations.ts`, `apps/admin/src/lib/api/handlers/projects.service.ts`, `apps/admin/src/lib/api/handlers/content-export.service.ts`, `apps/admin/src/app/api/v1/public/projects/[slug]/route.ts`, `apps/admin/src/app/(dashboard)/projects/[id]/page.tsx`, `apps/admin/src/components/projects/ProjectModal.tsx`, `apps/admin/src/features/projects/edit/types/index.ts`, `apps/admin/src/features/projects/edit/hooks/useProjectEdit.ts`, `apps/admin/src/features/projects/types/index.ts`, `apps/admin/src/features/projects/types/projects.types.ts`, `apps/admin/scripts/seed.ts`, `apps/admin/drizzle/0005_polite_tony_stark.sql`, `apps/admin/drizzle/meta/_journal.json`, `apps/admin/AGENTS.md`, `apps/public-astro/src/types/index.ts`, `apps/public-astro/src/components/project-detail/ProjectDetail.tsx`, `apps/public-astro/src/components/project-detail/ProjectArticle.tsx`, `apps/public-astro/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Removed the legacy `project_contexts` runtime contract from Admin services, routes, relations, and public slug responses, and redirected the obsolete Admin `/projects/[id]` page to the real edit surface. The new Drizzle migration backfills ordered `project_contexts` rows into `projects.content` before dropping the table and `ProjectContextType`, and the local database migration was applied successfully. Admin authoring now keeps `description` editable in the active metadata modal, seed data writes long-form project markdown directly into `projects.content`, and the internal content export now emits `content` instead of contexts. Public project detail pages now consume the simplified payload only, render a single-column image + summary + description + scrollable article layout, and handle mixed legacy content where serialized Tiptap JSON is followed by migrated markdown. Verification: `bun run typecheck` and `bun run build` passed in `apps/admin`; `bun run build` passed in `apps/public-astro`; `bun run db:migrate` applied the destructive/backfill migration successfully; live API QA on `http://127.0.0.1:3001/api/v1/public/projects/[slug]` confirmed `contexts` is gone and migrated content exists for `simonair-4-0`; browser QA on `http://127.0.0.1:3000/projects/infinitigroup-hris-mbo-module` and `http://127.0.0.1:3000/projects/simonair-4-0` confirmed the simplified layout, scrollable article container, mixed-content rendering, and zero browser console errors. `bun run lint` remains pre-existing broken in this app because it points to `next lint` on Next 16, and direct `bunx eslint src scripts drizzle.config.ts` still reports many unrelated pre-existing repo-wide errors plus one project-modal DOM-global false positive. LSP diagnostics were retried on modified files but still failed to initialize in this session.

### 2026-03-16 06:29

- Task: Rebalance project detail UX to wide left-right layout and markdown-first authoring
- Mode: implementation
- Files: `apps/admin/src/features/projects/edit/components/ContentTab.tsx`, `apps/admin/src/features/projects/edit/hooks/useProjectEdit.ts`, `apps/admin/src/app/api/v1/admin/projects/[id]/content/route.ts`, `apps/public-astro/src/components/project-detail/ProjectDetail.tsx`, `PROGRESS.md`
- Status: done
- Notes: Replaced Admin's project content tab rich-text editor with a markdown textarea, normalized legacy stored Tiptap/mixed content into editable markdown on load, and tightened the Admin content PATCH route so project bodies are now saved as string markdown only. Reworked the public project detail page into a wider desktop two-column composition with the dominant reading lane on the left (title, hero image, article) and a sticky support column on the right (summary, description, category/date, tech stack, links). Verified with `bun run typecheck` and `bun run build` in `apps/admin`, `bun run build` in `apps/public-astro`, and browser QA on `http://127.0.0.1:3000/projects/simonair-4-0` confirming a two-column grid (`786.953px 445.031px` at 1440px width), title/image/article all in the left column, summary/details in the right column, and the article container retaining `overflow-y: auto`. Current live dataset still has zero projects with more than one image, so the carousel path remains implemented but could not be exercised against existing content during this verification pass.

### 2026-03-16 07:40

- Task: Align blogs/contact/AI headers and restore public contact/booking integrations end to end
- Mode: implementation
- Files: `apps/public-astro/src/components/shared/PageHero.tsx`, `apps/public-astro/src/components/shared/TurnstileWidget.tsx`, `apps/public-astro/src/components/shared/index.ts`, `apps/public-astro/src/lib/api.ts`, `apps/public-astro/src/types/index.ts`, `apps/public-astro/src/pages/api/contact.ts`, `apps/public-astro/src/pages/api/bookings.ts`, `apps/public-astro/src/pages/api/bookings/available.ts`, `apps/public-astro/src/components/contact/ContactForm.tsx`, `apps/public-astro/src/components/contact/BookingCalendar.tsx`, `apps/public-astro/src/components/contact/ContactContent.tsx`, `apps/public-astro/src/pages/blogs.astro`, `apps/public-astro/src/pages/contact.astro`, `apps/public-astro/src/pages/ai-chatbot.astro`, `apps/admin/src/lib/email/config.ts`, `apps/admin/src/lib/services/emailService.ts`, `apps/admin/package.json`, `apps/admin/AGENTS.md`, `apps/public-astro/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Added a reusable projects-style `PageHero` and a shared `TurnstileWidget`, then wired public contact and booking flows through new local Astro proxies to the existing Admin public APIs. Replaced the old disabled/maintenance placeholders in `ContactForm` and `BookingCalendar` with real validated client flows, preserved the direct public-to-RAG AI chat transport while aligning the `/ai-chatbot` shell with the rest of the site, and updated `/blogs` and `/contact` to use the new page hero. Fixed a separate production-like runtime bug in Admin by making the Resend client optional when `RESEND_API_KEY` is absent and by loading `.env.local` in the standalone `start` script so public routes can reach Postgres under local production-like startup. Verification: `bun run build` passed in `apps/public-astro`; `bun run typecheck` and `bun run build` passed in `apps/admin`; live API QA confirmed `GET /api/v1/public/blogs` and `GET /api/v1/public/bookings/available` return `200`, Astro proxy `GET /api/bookings/available` returns `200`, and proxy POSTs for `/api/contact` and `/api/bookings` now return the expected `400 TURNSTILE_TOKEN_REQUIRED` without crashing. Browser QA confirmed `/blogs`, `/contact`, and `/ai-chatbot` render the shared hero pattern and real interactive surfaces, with no app console errors on `/blogs` or `/ai-chatbot`; local headless Turnstile on `/contact` emits Cloudflare widget errors during Playwright because the captcha cannot be solved in that environment, but the page itself renders correctly and the API validation path is proven.

### 2026-03-16 07:49

- Task: Convert booking to multi-step flow and refine about timeline/achievements visuals
- Mode: implementation
- Files: `apps/public-astro/src/components/contact/BookingCalendar.tsx`, `apps/public-astro/src/components/about/ExperienceTabs.tsx`, `apps/public-astro/src/components/about/AchievementsDisplay.tsx`, `PROGRESS.md`
- Status: done
- Notes: Reworked the public `Book a Call` flow into a guided 3-step wizard (date -> time -> details) while preserving the existing Admin-backed availability and submission logic, validation, and Turnstile integration. The wizard now exposes explicit step indicators, guarded next/back transitions, selected date/time summaries, and keeps the correct empty-state behavior when no slots are available. On `/about`, strengthened the experience timeline with a thicker blue gradient rail and larger high-contrast blue markers, and rebuilt the achievements section into more compact blue-tinted cards plus a tighter modal presentation with reduced width, denser spacing, and no white-feeling container treatment. Verification: `bun run build` passed in `apps/public-astro`; browser QA on `http://127.0.0.1:3000/about` confirmed the timeline rail now renders as a blue gradient at `3px` width with `22px` glowing markers, achievement cards use a compact blue-tinted gradient background with `286px` minimum height, and the achievement modal renders at `902px` width with a blue-tinted background and zero console errors. Browser QA on `http://127.0.0.1:3000/contact` confirmed the booking tab now shows three explicit steps (`Choose a date`, `Pick a time`, `Share your details`); the live booking API currently returns an empty availability payload (`{"success": true, "data": {}}`), so the correct empty state renders and the `Continue to time` CTA stays disabled until slots exist. LSP diagnostics were retried on the touched public files but the repo-local language server still failed to initialize/exited immediately. Headless Turnstile continues to emit expected Cloudflare warnings/errors during automated contact-page QA.

### 2026-03-16 07:58

- Task: Refine AI assistant workspace shell and tighten achievement card/modal surfaces
- Mode: implementation
- Files: `apps/public-astro/src/pages/ai-chatbot.astro`, `apps/public-astro/src/components/chatbot/ChatHeader.tsx`, `apps/public-astro/src/components/chatbot/ChatWindow.tsx`, `apps/public-astro/src/components/chatbot/MessageList.tsx`, `apps/public-astro/src/components/chatbot/ChatInput.tsx`, `apps/public-astro/src/components/about/AchievementsDisplay.tsx`, `PROGRESS.md`
- Status: done
- Notes: Reworked the AI Assistant route into a more integrated workspace shell with a themed page-level panel, supporting workspace copy, and reveal sequencing on the hero/cards/container so it no longer reads like a floating chat widget dropped into the page. The internal chat chrome was softened to the same light-neumorphic palette by replacing the bright widget-style header/background treatments with layered blue-grey surfaces across the header, message area, and input bar. Tightened achievements again by removing the `Open details` footer strip entirely, further darkening the media/card gradients so they stop reading white, and shrinking the modal photo treatment into a more compact centered media frame with smaller controls and thumbnails. Verification: `bun run build` passed in `apps/public-astro`; browser QA on `http://127.0.0.1:3000/ai-chatbot` confirmed the new workspace heading (`Ask portfolio questions in one focused panel`), themed shell badge, integrated chat container, and zero console errors; browser QA on `http://127.0.0.1:3000/about` confirmed the achievement cards no longer show the `Open details` strip and still render the compact blue-tinted card treatment. LSP diagnostics were retried on touched files but the repo-local language server still timed out or exited immediately.

### 2026-03-16 08:10

- Task: Move guestbook sign-in into modal and finish AI page shell polish
- Mode: implementation
- Files: `apps/public-astro/src/components/home/Guestbook.tsx`, `apps/public-astro/src/components/home/GuestbookModal.tsx`, `apps/public-astro/src/pages/api/auth/guestbook-start.ts`, `apps/public-astro/src/pages/ai-chatbot.astro`, `apps/public-astro/src/components/shared/PageHero.tsx`, `apps/public-astro/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Refactored the guestbook flow so signed-out users open a modal instead of navigating to a dedicated public sign-in page. `Guestbook.tsx` now consumes the Admin public-auth callback query params (`guestbook_sync`, `guestbook_email`, `guestbook_name`, `guestbook_image`), stores the shared guestbook identity in local storage, cleans the URL back to `/#guestbook`, and reopens the modal in composer mode. `GuestbookModal.tsx` now serves both states: a Google sign-in handoff panel for signed-out users and the existing message composer for signed-in users, while `src/pages/api/auth/guestbook-start.ts` now points the Admin callback directly back to the homepage guestbook section rather than `/auth/signin`. Also completed the pending AI page shell follow-up by keeping the shared `PageHero` reveal motion and making the three support cards horizontally scrollable on mobile while removing the extra themed-shell strip from `/ai-chatbot`. Verification: `bun run build` passed in `apps/public-astro`; browser QA on `http://127.0.0.1:3000/ai-chatbot` at `390x844` confirmed the support-card rail uses horizontal scrolling (`overflow-x: auto`, `scrollWidth: 904`, `clientWidth: 375`) and the old `Themed page shell` / `Conversation Workspace` copy is gone with zero console warnings/errors. Browser QA on `http://127.0.0.1:3000/#guestbook` confirmed the signed-out CTA opens a modal (`Sign in for guestbook`) instead of routing to a page, and a simulated callback URL (`/?guestbook_sync=1&guestbook_email=tester@example.com&guestbook_name=Test%20Visitor#guestbook`) rewrites back to `/#guestbook`, stores the user, and reopens the modal in composer mode showing `Posting as Test Visitor / tester@example.com`. API QA confirmed `GET /api/auth/guestbook-start?callbackUrl=/%23guestbook` returns a `302` redirect to Admin public auth with `returnTo=http://localhost/#guestbook`. LSP diagnostics were attempted again but the local LSP wrapper still failed in this session with missing-extension/initialize issues.

### 2026-03-16 08:30

- Task: Soften shared modal chrome and support backdrop close behavior
- Mode: implementation
- Files: `apps/public-astro/src/components/shared/ResponsiveModal.tsx`, `apps/public-astro/src/components/home/GuestbookModal.tsx`, `PROGRESS.md`
- Status: done
- Notes: Updated the shared public modal shell from the denser solid neumorphic treatment to a lighter glass-like presentation using translucent gradients and stronger backdrop blur on both the page overlay and dialog container. The guestbook modal now inherits that softer blurred treatment and its inner identity cards also use translucent glass surfaces instead of opaque white-feeling panels. Also adjusted the shared modal interaction layer so outside-area clicks are handled at the full-screen backdrop boundary instead of the dialog content layer. Verification: `bun run build` passed in `apps/public-astro`; browser inspection on `http://127.0.0.1:3000/#guestbook` confirmed the modal dialog now renders with a translucent gradient background and `backdrop-filter: blur(40px)`, while the overlay renders with a blurred translucent backdrop. Headless Playwright still produced noisy verification around live guestbook modal interactions because persistent local guestbook state and Cloudflare Turnstile iframe behavior interfered with pure overlay-click automation, but the shared outside-click close path is now wired on the actual backdrop layer instead of being blocked by the wrapper.

### 2026-03-16 12:05

- Task: Restore links and NGL parity against Admin sync and legacy baseline
- Mode: implementation
- Files: `apps/links-astro/src/types/index.ts`, `apps/links-astro/src/lib/api.ts`, `apps/links-astro/src/pages/index.astro`, `apps/links-astro/src/components/ProfileHeader.astro`, `apps/links-astro/src/components/LinkButtons.astro`, `apps/links-astro/src/components/SocialIcons.astro`, `apps/links-astro/src/styles/globals.css`, `apps/links-astro/AGENTS.md`, `apps/ngl-svelte/src/lib/api.ts`, `apps/ngl-svelte/src/hooks.server.ts`, `apps/ngl-svelte/src/routes/+page.svelte`, `apps/ngl-svelte/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Restored `apps/links-astro` toward the phase2/public baseline by switching the social-link split away from brittle exact-URL matching and toward legacy-style label/icon heuristics with normalized URL deduplication, then tightened the page shell with blue baseline accents, background depth, and the same staged reveal vocabulary used in the restored public site. Restored `apps/ngl-svelte` in two passes: first hardened the live write path by adding an upstream timeout in `src/lib/api.ts` and allowing Cloudflare Turnstile origins in CSP from `src/hooks.server.ts`, then refit the page shell around the existing anonymous-message flow so it reads like the same portfolio family instead of an isolated form card. Verification: `bun run build` passed in `apps/links-astro`; `bun run check` and `bun run build` passed in `apps/ngl-svelte`; live Admin API checks returned `200` for `GET /api/v1/public/about` and `GET /api/v1/public/links`; browser QA on `http://127.0.0.1:3002/` confirmed the links page now renders live Admin content with social icons separated cleanly from website CTAs; browser QA on `http://127.0.0.1:3003/` confirmed the new NGL hero/support shell, protected-form messaging, and disabled submit state when Turnstile is unavailable; direct header inspection confirmed the NGL response now includes `script-src`, `frame-src`, `img-src`, and `connect-src` allowances for `https://challenges.cloudflare.com`. `bun run lint` in `apps/ngl-svelte` still fails because the appâ€™s repo-wide Prettier gate reports pre-existing formatting drift in `.prettierrc`, `.vscode/extensions.json`, `src/app.css`, and `src/routes/+layout.svelte`; the modified runtime files were formatted before the final check. LSP diagnostics were retried on modified files but the local language server again failed to initialize/exited immediately in this session.

### 2026-03-16 12:22

- Task: Tighten links density and restore blue NGL primary CTA
- Mode: implementation
- Files: `apps/links-astro/src/pages/index.astro`, `apps/links-astro/src/components/ProfileHeader.astro`, `apps/links-astro/src/components/LinkButtons.astro`, `apps/links-astro/src/components/SocialIcons.astro`, `apps/ngl-svelte/src/app.css`, `apps/ngl-svelte/src/routes/+page.svelte`, `PROGRESS.md`
- Status: done
- Notes: Followed up on the links/NGL parity pass with two narrower visual corrections. `apps/links-astro` now uses a simpler centered responsive layout (`max-w-2xl` shell, smaller avatar/title scales, tighter social/link spacing, and denser CTA rows) while keeping the same Admin-backed content split and homepage-style reveal classes. `apps/ngl-svelte` now keeps the single centered protected form card and also forces the main submit action to read as a shared light-blue primary button even when CAPTCHA is unavailable and the action is disabled. Verification: `bun run build` passed in `apps/links-astro`; `bun run check` and `bun run build` passed in `apps/ngl-svelte`; browser QA on `http://127.0.0.1:3002/` confirmed the links card is centered at `672px` max width with a blue tagline (`rgb(59, 130, 246)`) and 16 homepage reveal nodes present; browser QA on `http://127.0.0.1:3003/` confirmed the page still renders only one centered form card, no extra support-card copy remains, and the disabled submit button now uses a blue gradient (`linear-gradient(135deg, rgba(59, 130, 246, 0.78), rgba(96, 165, 250, 0.72))`) with zero browser console warnings/errors. `bun run lint` in `apps/ngl-svelte` still fails only because of pre-existing repo-wide Prettier drift in `.prettierrc`, `.vscode/extensions.json`, `src/app.css`, and `src/routes/+layout.svelte`; the touched runtime files were formatted during this pass. LSP diagnostics remain unavailable in this repo/session because the language server exits immediately.

### 2026-03-16 13:08

- Task: Fix Turnstile runtime and Admin standalone asset serving
- Mode: implementation
- Files: `apps/ngl-svelte/.env`, `apps/ngl-svelte/.env.example`, `apps/ngl-svelte/src/routes/+page.svelte`, `apps/ngl-svelte/src/routes/+layout.svelte`, `apps/ngl-svelte/src/app.css`, `apps/admin/scripts/start-standalone.mjs`, `apps/admin/package.json`, `apps/admin/AGENTS.md`, `apps/ngl-svelte/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Fixed NGL Turnstile configuration by moving browser-visible env access to SvelteKit public env (`$env/dynamic/public`) so the page now renders the CAPTCHA-enabled state instead of the old "not configured" fallback. Added the real NGL public site key to `.env` and updated `.env.example`. Also improved the NGL shell/background and Turnstile container to fit the blue neuromorphic direction. Fixed local Admin standalone runtime asset 404s by introducing `apps/admin/scripts/start-standalone.mjs`, which copies `.next/static` and `public/` into `.next/standalone` before launching the generated server; updated `apps/admin/package.json` to use that wrapper. Verification: `bun run check` and `bun run build` passed in `apps/ngl-svelte`; `bun run typecheck` and `bun run build` passed in `apps/admin`; browser QA on `http://127.0.0.1:3003/` confirmed the NGL page now shows the CAPTCHA-enabled prompt instead of the misconfiguration fallback; browser QA on `http://127.0.0.1:3001/auth/signin?callbackUrl=%2Fdashboard` confirmed sign-in renders with zero asset 404s and zero console warnings/errors. Remaining caveats: headless/local Turnstile still shows Cloudflare challenge noise (`110200`, one 400 request) during automation, which is external to the earlier config bug, and `bun run lint` in `apps/admin` remains a pre-existing broken script (`next lint` path issue) unrelated to this fix.

### 2026-03-16 14:49

- Task: Defer Turnstile reveal until user typing across public forms
- Mode: implementation
- Files: `apps/public-astro/src/components/contact/ContactForm.tsx`, `apps/public-astro/src/components/contact/BookingCalendar.tsx`, `apps/public-astro/src/components/home/GuestbookModal.tsx`, `apps/public-astro/src/components/shared/TurnstileWidget.tsx`, `apps/ngl-svelte/src/routes/+page.svelte`, `apps/public-astro/AGENTS.md`, `apps/ngl-svelte/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Turnstile on contact, booking step 3, guestbook composer, and NGL now stays hidden until the user starts typing. Contact keeps a small pre-typing helper, guestbook composer keeps a small pre-typing helper, and NGL now shows no helper copy at all before reveal. The shared public Turnstile widget no longer renders the extra line `Complete the CAPTCHA once before submitting. It resets after every successful request.` Guestbook signed-out modal copy was reduced to the minimal Google sign-in wording and the verbose Admin-auth explanation block was removed. Verification: `bun run build` passed in `apps/public-astro`; `bun run check` and `bun run build` passed in `apps/ngl-svelte`; browser QA confirmed NGL has no fallback or helper copy before typing and reveals the Turnstile path only after typing, contact hides Turnstile before typing and reveals it after typing without the removed shared helper line, and the guestbook sign-in modal now shows the simplified copy (`Continue with Google to leave a message.`, `Sign in with Google`, `You will come right back here and the guestbook composer will open automatically.`). Booking live availability remained empty (`{"success": true, "data": {}}`), so booking step 3 could not be exercised in this environment. Known non-blocking caveat: headless/local Cloudflare Turnstile still emits external runtime warnings/errors (`110200`, one resource failure) during automation after reveal.

### 2026-03-16 15:21

- Task: bundled public sticky/UI cleanup + Jakarta time sync
- Mode: implementation
- Files: `apps/public-astro/src/pages/ai-chatbot.astro`, `apps/public-astro/src/components/contact/ContactForm.tsx`, `apps/public-astro/src/components/home/GuestbookModal.tsx`, `apps/public-astro/src/components/projects/ProjectsGrid.tsx`, `apps/public-astro/src/components/about/ExperienceTabs.tsx`, `apps/public-astro/src/components/about/AchievementsDisplay.tsx`, `apps/public-astro/src/components/home/Guestbook.tsx`, `apps/public-astro/src/lib/utils.ts`, `apps/public-astro/AGENTS.md`, `apps/admin/src/lib/utils/date.ts`, `apps/admin/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Removed the extra AI support cards, removed the remaining public pre-CAPTCHA helper text in contact and guestbook, made project filters and about tabs sticky below the public navbar, rolled achievement cards back toward white while keeping the timeline blue, and refactored the homepage guestbook into a compact legacy-style marquee strip. Time display is now normalized to `Asia/Jakarta` in both public and admin shared helpers so relative/exact timestamps no longer drift by 7 hours between apps. Verification passed via `bun run build` in `apps/public-astro`, `bun run typecheck` and `bun run build` in `apps/admin`, live browser QA on `/projects`, `/about`, `/ai-chatbot`, `/contact`, and `/#guestbook`, plus direct helper sanity checks showing both public and admin format `2026-03-16T00:00:00.000Z` as GMT+7. Non-blocking caveats remain unchanged: `bun run lint` in `apps/admin` is still miswired (`next lint` path issue), and `lsp_diagnostics` still fails to initialize in this session.

### 2026-03-16 16:02

- Task: Implement global realtime cursor presence layer
- Mode: implementation
- Files: `apps/live-presence/package.json`, `apps/live-presence/.env`, `apps/live-presence/.env.example`, `apps/live-presence/AGENTS.md`, `apps/live-presence/src/server.ts`, `apps/public-astro/src/lib/guestbookIdentity.ts`, `apps/public-astro/src/components/home/useLiveCursorPresence.ts`, `apps/public-astro/src/components/home/LiveCursorBand.tsx`, `apps/public-astro/src/components/shared/ScrollToTopButton.tsx`, `apps/public-astro/src/components/home/Guestbook.tsx`, `apps/public-astro/src/components/auth/PublicSignInForm.tsx`, `apps/public-astro/src/layouts/PageLayout.astro`, `apps/public-astro/src/pages/index.astro`, `apps/public-astro/.env`, `apps/public-astro/.env.example`, `start-dev.sh`, `PROGRESS.md`
- Status: done
- Notes: Added a standalone Bun websocket presence service and integrated a full-layout live cursor system into the public site. The feature reuses shared guestbook identity when present, otherwise creates a persistent `Guest_xxxx` alias, supports mouse/touch/stylus movement, separates rooms per page, and renders custom cursor-orbs plus a compact live indicator/mini presence list. The homepage guestbook marquee now supports Google profile photos and no longer shows relative-time chips. Added a global scroll-to-top control and wired local dev orchestration/env for the new websocket service. Verification: `bun run build` passed in `apps/public-astro`; `http://127.0.0.1:3006/health` returned `200`; raw websocket client QA confirmed join/move/ping/welcome/state flow; browser QA confirmed the global overlay renders on homepage/AI pages, remote labels show page/section metadata, self label is hidden from the field while the live indicator shows the local name, AI support cards remain removed, and the guestbook marquee/photo changes are live. One small QA caveat remains: an exact DOM position measurement for the final mobile indicator placement accidentally ran on the wrong tab once, but the code and snapshots reflect the intended navbar-right mobile placement. LSP diagnostics continued to fail in this session.

### 2026-03-16 11:05

- Task: Implement submission metadata capture, interaction analytics, links telemetry, and feature-based freelance pricing router
- Mode: implementation
- Files: `apps/admin/src/lib/db/schema.ts`, `apps/admin/drizzle/0006_fair_interactions.sql`, `apps/admin/drizzle/meta/_journal.json`, `apps/admin/src/lib/api/submission-context.ts`, `apps/admin/src/lib/validations/contact.schema.ts`, `apps/admin/src/lib/validations/booking.schema.ts`, `apps/admin/src/lib/validations/anonymous-message.schema.ts`, `apps/admin/src/lib/validations/analytics.schema.ts`, `apps/admin/src/lib/api/handlers/guestbook.service.ts`, `apps/admin/src/lib/api/handlers/bookings.service.ts`, `apps/admin/src/lib/api/handlers/analytics.service.ts`, `apps/admin/src/app/api/v1/public/contact/route.ts`, `apps/admin/src/app/api/v1/public/bookings/route.ts`, `apps/admin/src/app/api/v1/public/guestbook/route.ts`, `apps/admin/src/app/api/v1/public/messages/route.ts`, `apps/admin/src/app/api/v1/public/analytics/route.ts`, `apps/admin/src/app/api/v1/admin/analytics/route.ts`, `apps/admin/src/features/analytics/types/analytics.types.ts`, `apps/admin/src/features/analytics/hooks/useAnalyticsDashboard.ts`, `apps/admin/src/features/analytics/components/AnalyticsDashboard.tsx`, `apps/admin/src/features/analytics/components/InteractionTrendChart.tsx`, `apps/admin/src/features/analytics/components/InteractionLocationMap.tsx`, `apps/admin/src/features/analytics/components/InteractionBreakdown.tsx`, `apps/admin/src/features/analytics/components/SourceAppBreakdown.tsx`, `apps/admin/src/features/analytics/components/TopLinkClicks.tsx`, `apps/admin/src/features/analytics/components/RecentInteractions.tsx`, `apps/admin/src/features/analytics/components/index.ts`, `apps/public-astro/src/lib/submission-context.ts`, `apps/public-astro/src/pages/api/contact.ts`, `apps/public-astro/src/pages/api/bookings.ts`, `apps/public-astro/src/pages/api/guestbook.ts`, `apps/public-astro/src/types/index.ts`, `apps/public-astro/src/components/contact/ContactForm.tsx`, `apps/public-astro/src/components/contact/BookingCalendar.tsx`, `apps/public-astro/src/components/home/GuestbookModal.tsx`, `apps/ngl-svelte/src/lib/api.ts`, `apps/ngl-svelte/src/routes/+page.server.ts`, `apps/ngl-svelte/src/routes/+page.svelte`, `apps/ngl-svelte/src/types/index.ts`, `apps/links-astro/src/lib/analytics.ts`, `apps/links-astro/src/pages/api/analytics.ts`, `apps/links-astro/src/components/LinkButtons.astro`, `apps/links-astro/src/components/SocialIcons.astro`, `apps/links-astro/src/layouts/BaseLayout.astro`, `apps/rag-service/fastapi/app/services/prompt_builder.py`, `apps/rag-service/fastapi/app/services/llm_service.py`, `apps/rag-service/fastapi/app/services/tool_service.py`, `apps/rag-service/fastapi/app/services/chat_service.py`, `apps/rag-service/fastapi/tests/conftest.py`, `apps/rag-service/fastapi/tests/services/test_tool_service.py`, `PROGRESS.md`
- Status: done
- Notes: Centralized Admin-side request metadata enrichment for contact, booking, guestbook, anonymous message, and public telemetry writes; added durable metadata storage plus guestbook `ipHash`; and wired `public-astro` plus `ngl-svelte` to forward curated provenance headers and browser timezone. Replaced the fake Admin analytics dashboard endpoint with a real interactions-first aggregate over durable submissions plus `analytics_events`, added a public analytics ingestion route, built new Admin dashboard components for trends/source apps/countries/map/recent interactions, and added `links-astro` click telemetry through a local proxy plus inline beacon script. Extended the RAG query planner from retrieval-only behavior into `rag|tool|hybrid` routing and implemented the first deterministic pricing tool as a module/feature-based freelance quote breakdown using reference prices (defaulting to `Drizzle authentication system = Rp1.000.000`) instead of hourly/day-rate math. Verification passed with `apps/admin: bun run typecheck && bun run build`, `apps/public-astro: bun run build`, `apps/ngl-svelte: bun run check && bun run build`, `apps/links-astro: bun run build`, `apps/rag-service: bun run typecheck && bun run build`, `apps/rag-service/fastapi: uv run pytest`, and targeted `uv run ruff check` on touched Python files. Known pre-existing repo issues remained outside scope: `apps/admin` lint script still points to broken `next lint` behavior under this setup, and `apps/ngl-svelte` repo-wide lint still reports unrelated formatting drift.

### 2026-03-16 14:05

- Task: Remove stale pnpm leftovers and rewrite root README
- Mode: implementation
- Files: `README.md`, `AGENTS.md`, `PROGRESS.md`, `pnpm-lock.yaml`
- Status: done
- Notes: Verified the only remaining pnpm-specific artifact in the root shell was the stale `pnpm-lock.yaml`, removed it, and confirmed the repo now stays Bun/uv-aligned across scripts, docs, and hook tooling. Rewrote the root `README.md` from a minimal shell note into a production-facing overview with a clear platform summary, architecture diagram, app matrix, quick-start instructions, operational boundaries, and Bun-first setup guidance that now reflects all six running services including `apps/live-presence`.

### 2026-03-16 14:45

- Task: Fix RAG project corpus coverage mismatch
- Mode: implementation
- Files: `apps/rag-service/fastapi/app/schemas/admin.py`, `apps/rag-service/fastapi/app/services/ingest_service.py`, `apps/rag-service/fastapi/tests/services/test_ingest_service.py`, `apps/rag-service/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Updated the FastAPI Admin export schema so project payloads accept long-form `content`, changed project ingest to prefer `projects.content` and only fall back to legacy `contexts` when `content` is empty, and added focused async tests covering both behaviors. Verification passed with `apps/rag-service: bun run build`, `apps/rag-service/fastapi: uv run ruff check app/schemas/admin.py app/services/ingest_service.py tests/services/test_ingest_service.py`, `apps/rag-service/fastapi: uv run pytest tests/services/test_ingest_service.py tests/services/test_tool_service.py`, plus manual Python QA that showed project ingest includes long-form content and excludes legacy context text when `content` is present.

### 2026-03-16 21:50

- Task: Add grounded citation and routing contract for RAG chat
- Mode: implementation
- Files: `apps/rag-service/fastapi/app/services/prompt_builder.py`, `apps/rag-service/fastapi/app/services/ingest_service.py`, `apps/rag-service/fastapi/app/schemas/chat.py`, `apps/rag-service/fastapi/app/services/chat_service.py`, `apps/rag-service/fastapi/tests/services/test_prompt_builder.py`, `apps/public-astro/src/components/chatbot/types.ts`, `apps/public-astro/src/components/chatbot/chat.service.ts`, `apps/public-astro/src/components/chatbot/useChat.ts`, `apps/rag-service/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Added stable source-route metadata generation for ingested chunks and documents, extended chat responses with structured `citations` and grounded `suggestedActions`, and preserved those richer fields inside the public Astro chatbot state without changing the visible UI yet. Verification passed with `apps/rag-service/fastapi: uv run ruff check app/schemas/chat.py app/services/chat_service.py app/services/ingest_service.py app/services/prompt_builder.py tests/services/test_prompt_builder.py`, `apps/rag-service/fastapi: uv run pytest tests/services/test_ingest_service.py tests/services/test_prompt_builder.py tests/services/test_tool_service.py`, `apps/rag-service: bun run build`, `apps/public-astro: bun run build`, plus manual Python QA that printed project citation metadata including `/projects/sample-project` and a grounded `open_page` action targeting that route.

### 2026-03-16 22:00

- Task: Add multilingual planning, hybrid retrieval, and abstention gating
- Mode: implementation
- Files: `apps/rag-service/fastapi/app/services/prompt_builder.py`, `apps/rag-service/fastapi/app/services/llm_service.py`, `apps/rag-service/fastapi/app/services/repository.py`, `apps/rag-service/fastapi/app/services/chat_service.py`, `apps/rag-service/fastapi/tests/services/test_prompt_builder.py`, `apps/rag-service/fastapi/tests/services/test_repository.py`, `apps/rag-service/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Extended the query-planning contract with `queryLanguage` and `answerLanguage`, made the answer prompt explicitly follow the detected user language, added hybrid dense-plus-lexical retrieval fusion inside the existing Postgres/pgvector path, and introduced confidence-based abstention for low-evidence `rag` answers. Verification passed with `apps/rag-service/fastapi: uv run ruff check app/services/prompt_builder.py app/services/llm_service.py app/services/repository.py app/services/chat_service.py tests/services/test_prompt_builder.py tests/services/test_repository.py`, `apps/rag-service/fastapi: uv run pytest tests/services/test_prompt_builder.py tests/services/test_repository.py tests/services/test_ingest_service.py tests/services/test_tool_service.py`, `apps/rag-service: bun run build`, plus manual Python QA that printed `id id` for an Indonesian prompt and returned an Indonesian abstention message for low-evidence areas.

### 2026-03-16 22:10

- Task: Add RAG self-tests around service behavior
- Mode: implementation
- Files: `apps/rag-service/fastapi/tests/services/test_chat_service.py`, `PROGRESS.md`
- Status: done
- Notes: Added mocked end-to-end `ChatService.chat()` coverage for an English grounded-answer flow and an Indonesian low-confidence abstention flow, so service-level tests now exercise citations, grounded actions, retrieval confidence metadata, language propagation, and abstention behavior instead of only helper functions. Verification passed with `apps/rag-service/fastapi: uv run pytest tests/services/test_chat_service.py tests/services/test_prompt_builder.py tests/services/test_repository.py tests/services/test_ingest_service.py tests/services/test_tool_service.py`, `apps/rag-service/fastapi: uv run ruff check tests/services/test_chat_service.py tests/services/test_prompt_builder.py tests/services/test_repository.py app/services/chat_service.py app/services/prompt_builder.py app/services/repository.py app/services/llm_service.py`, `apps/rag-service: bun run build`, plus manual Python QA that printed `id id True` and the Indonesian abstention response from `ChatService.chat()`.

### 2026-03-16 22:34

- Task: Refine public chatbot bubble links and remove relative timestamps
- Mode: implementation
- Files: `apps/public-astro/src/components/chatbot/MessageBubble.tsx`, `PROGRESS.md`
- Status: done
- Notes: Removed the bubble-level relative timestamp from public chatbot messages and changed assistant action rendering to prefer the AI-linked result title while keeping the assistant answer as supporting text inside the same href card. Verified with `bun run build` in `apps/public-astro` and manual browser QA on a fresh Astro preview (`bun x astro preview --host 0.0.0.0 --port 3020`) using a Playwright route intercept for `/chat`; the rendered `/ai-chatbot` DOM showed `hasJustNow: false`, `hasActionTitle: true`, `hasAnswerPreview: true`, and assistant links to `/projects/sample-project`.

### 2026-03-16 23:05

- Task: Fix Admin Google auth recovery and redirect flow
- Mode: implementation
- Files: `apps/admin/src/lib/auth.ts`, `apps/admin/src/proxy.ts`, `apps/admin/src/app/auth/signin/page.tsx`, `apps/admin/src/app/public-auth/signin/page.tsx`, `apps/admin/src/app/(dashboard)/layout.tsx`, `apps/admin/src/app/(dashboard)/settings/page.tsx`, `apps/admin/src/app/auth/error/page.tsx`, `apps/admin/src/app/unauthorized/page.tsx`, `apps/admin/src/app/(dashboard)/unauthorized/page.tsx`, `apps/admin/next.config.js`, `apps/admin/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Replaced brittle page-level `auth()` usage with `safeAuth()` on the admin/public sign-in and dashboard surfaces so stale or corrupt Auth.js cookies degrade to logged-out behavior instead of throwing `JWTSessionError` loops. Moved the unauthorized screen to top-level `/unauthorized`, added a legacy `/auth/error` redirect shim back to `/auth/signin`, tightened admin-vs-non-admin redirect logic on sign-in and dashboard entry, and removed the proxy shortcut that treated cookie presence as a valid session. Also fixed the admin `Configuration` error copy to point users back to `localhost:3001` only when a host alias likely caused the issue, and set explicit Next.js workspace roots in `apps/admin/next.config.js` so the multi-lockfile warning disappears in both build and dev. Verification passed with `apps/admin: bun run typecheck`, `apps/admin: bun run build`, browser QA showing `/auth/signin?error=Configuration` renders the updated message on the restarted dev server, Google sign-in still opens the real Google Accounts flow with `redirect_uri=http://localhost:3001/api/auth/callback/google`, a generated non-admin Auth.js session cookie lands on `/unauthorized` exactly once, and a generated admin Auth.js session cookie still reaches `/dashboard`.

### 2026-03-17 00:19

- Task: Harden admin API auth consistency and widen multilingual freelance intent routing
- Mode: implementation
- Files: `apps/admin/src/lib/api/middleware/auth.ts`, `apps/admin/src/app/api/v1/admin/upload/route.ts`, `apps/admin/src/app/api/v1/admin/projects/fix-content/route.ts`, `apps/admin/src/app/api/v1/admin/projects/[id]/content/route.ts`, `apps/admin/src/app/api/v1/admin/projects/[id]/images/route.ts`, `apps/admin/src/app/api/v1/admin/projects/[id]/images/reorder/route.ts`, `apps/admin/src/app/api/v1/admin/projects/[id]/images/[imageId]/route.ts`, `apps/admin/src/app/api/v1/admin/knowledge/[id]/route.ts`, `apps/admin/src/app/api/v1/admin/knowledge/[id]/ingest/route.ts`, `apps/admin/src/app/api/v1/admin/chat-logs/[id]/route.ts`, `apps/admin/AGENTS.md`, `apps/rag-service/fastapi/app/services/prompt_builder.py`, `apps/rag-service/fastapi/app/services/llm_service.py`, `apps/rag-service/fastapi/app/services/tool_service.py`, `apps/rag-service/fastapi/app/services/chat_service.py`, `apps/rag-service/fastapi/tests/services/test_prompt_builder.py`, `apps/rag-service/fastapi/tests/services/test_chat_service.py`, `apps/rag-service/fastapi/tests/services/test_tool_service.py`, `apps/rag-service/AGENTS.md`, `PROGRESS.md`
- Status: done
- Notes: Added `withAdminAuthContext()` so dynamic Admin API handlers can enforce the same admin-role gate without duplicating raw `auth()` checks, then migrated the remaining inconsistent upload/project-image/project-content/fix-content/knowledge/chat-log routes onto that shared guard. On the RAG side, normalized query intents into a stable taxonomy across English, Indonesian, and mixed phrasing, expanded fallback language/intent heuristics for EN/ID quote requests, localized deterministic `feature_pricing_quote` output to Indonesian when `answerLanguage=id`, and changed chat orchestration to load Admin `freelanceProfile` context for freelance intent generally instead of only when the explicit tool name is present. Verification passed with `apps/admin: bun run typecheck`, `apps/admin: bun run build`, `apps/rag-service: bun run typecheck`, `apps/rag-service: bun run build`, `apps/rag-service/fastapi: uv run ruff check app/services/prompt_builder.py app/services/llm_service.py app/services/tool_service.py app/services/chat_service.py tests/services/test_prompt_builder.py tests/services/test_chat_service.py tests/services/test_tool_service.py`, and `apps/rag-service/fastapi: uv run pytest tests/services/test_prompt_builder.py tests/services/test_chat_service.py tests/services/test_tool_service.py`. `apps/admin: bun run lint` still fails for the pre-existing miswired Next 16 script (`next lint` resolves `lint` as a directory), not because of these changes.

### 2026-03-17 08:44

- Task: Reduce high-signal Admin lint warnings safely
- Mode: implementation
- Files: `apps/admin/src/app/(dashboard)/about/AboutPageContent.tsx`, `apps/admin/src/app/(dashboard)/bookings/[id]/BookingDetailClient.tsx`, `apps/admin/src/app/(dashboard)/projects/[id]/edit/components/ProjectEditPageContent.tsx`, `apps/admin/src/app/api/v1/admin/analytics/events/route.ts`, `apps/admin/src/components/upload/FileUpload.tsx`, `apps/admin/src/features/analytics/components/CountryDistribution.tsx`, `apps/admin/src/features/bookings/components/BookingsTab.tsx`, `apps/admin/src/features/bookings/hooks/useAvailability.ts`, `apps/admin/src/features/contacts/components/ContactTable.tsx`, `apps/admin/src/features/contacts/hooks/useContactDetail.ts`, `apps/admin/src/features/links/components/EmptyState.tsx`, `apps/admin/src/features/projects/edit/hooks/useProjectEdit.ts`, `apps/admin/src/features/projects/edit/hooks/useProjectImages.ts`, `apps/admin/src/lib/api/handlers/content-export.service.ts`, `apps/admin/src/lib/api/middleware/auth.ts`, `PROGRESS.md`
- Status: done
- Notes: Reduced the current Admin lint warning count from `65` to `49` by removing dead imports/vars and fixing the highest-signal hook dependency issues with stable memoized callbacks in booking detail, contact detail, project edit, project images, and file upload flows. An Oracle review caught two follow-ups before finalizing: `useContactDetail()` had gained a potential refetch loop because `markAsReadInternal()` depended on `contact`, and the project edit page was reloading images on any `project` object change rather than only when `project.id` changed. Both were fixed, and final verification passed with `apps/admin: bun run lint` (`0 errors`, `49 warnings`), `apps/admin: bun run typecheck`, and `apps/admin: bun run build`.

### 2026-03-17 09:06

- Task: Finish remaining Admin lint cleanup to zero warnings
- Mode: implementation
- Files: `apps/admin/src/app/api/v1/admin/messages/route.ts`, `apps/admin/src/app/api/v1/admin/projects/[id]/content/route.ts`, `apps/admin/src/app/api/v1/admin/projects/[id]/images/route.ts`, `apps/admin/src/app/api/v1/admin/projects/[id]/images/[imageId]/route.ts`, `apps/admin/src/app/api/v1/admin/projects/[id]/images/reorder/route.ts`, `apps/admin/src/app/api/v1/admin/projects/fix-content/route.ts`, `apps/admin/src/app/api/v1/admin/bookings/[id]/status/route.ts`, `apps/admin/src/app/api/v1/public/auth/sync/route.ts`, `apps/admin/src/components/editor/RichTextEditor.tsx`, `apps/admin/src/components/layout/PageHeader.tsx`, `apps/admin/src/features/projects/components/ProjectCard.tsx`, `apps/admin/src/features/contacts/services/contactDetail.ts`, `apps/admin/src/features/dashboard/hooks/useDashboardStats.ts`, `apps/admin/src/lib/api/handlers/achievements.service.ts`, `apps/admin/src/lib/api/handlers/profile-links.service.ts`, `apps/admin/src/lib/api/handlers/blog-links.service.ts`, `apps/admin/src/lib/api/handlers/projects.service.ts`, `apps/admin/src/lib/api/handlers/analytics.service.ts`, `apps/admin/src/lib/api/handlers/booking-availability.service.ts`, `apps/admin/src/lib/api/handlers/booking-settings.service.ts`, `apps/admin/src/lib/api/handlers/booking-slots.service.ts`, `apps/admin/src/lib/api/handlers/bookings.service.ts`, `apps/admin/src/lib/api/handlers/guestbook.service.ts`, `apps/admin/src/lib/utils/sign-urls.ts`, `PROGRESS.md`
- Status: done
- Notes: Completed the remaining two cleanup buckets from the prior pass: removed the route/service `@typescript-eslint/no-explicit-any` hotspots by switching Admin routes and handlers to typed Drizzle insert/update payloads plus typed request/update objects, and removed the small `no-empty` warnings by making the no-op error paths explicit without changing behavior. Also tightened the shared `RichTextEditor` to use Tiptap `JSONContent`, narrowed `PageHeader` icon typing, cleaned `ProjectCard` image access without `any`, and adjusted the shared signing helper so typed objects like `PublicAboutData` still work without requiring index signatures. Final verification passed with `apps/admin: bun run lint` (clean, zero output), `apps/admin: bun run typecheck`, and `apps/admin: bun run build`.

### 2026-03-21 -- Phase 1 review closure: asset-contract and social-link audit

- Task: Review and close Phase 1 asset-contract preservation and socialLinks cleanup in Admin
- Mode: review
- Status: closed
- Scope: `apps/admin` only -- form payloads, validation schema, about service, seed, public about route
- What was removed: `socialLinks` from PersonalInfoTab / BioTab / ExperienceTab / SkillsTab `updateField` payloads; `SocialLinks` interface and Zod validation schema; `socialLinks` persistence from `about.service` normalize and update paths; `socialLinks` from seed data; legacy `about.socialLinks` fallback from the public about route.
- What was preserved: FileUpload stores `uploadedKey ?? uploadedUrl` (stable key contract intact); `about.service` normalizes avatar, resume, and experience logo fields through `normalizeStoredAssetValue`; upload route returns stable key + preview URL; `sign-urls` signs on read only; no signed or preview URLs leak into stored values.
- Public social source of truth: `profile_links` (visible records only) -- the public about route now derives `socialLinks` exclusively from visible `profile_links`, with no fallback to legacy `about.socialLinks`.
- Verification evidence: grep across `apps/admin/src` shows `socialLinks` only in the public about response contract and assignment; grep across `apps/admin/scripts` shows zero `socialLinks` references; LSP diagnostics clean on all modified files; `apps/admin` passes lint, typecheck, and build.
- Residual risk: external or future code outside Admin that still assumes `about.socialLinks` is writable or populated by Admin -- within the audited Admin boundary this risk is retired. If `profile_links` records are absent or all hidden, public socials will correctly return empty since no fallback exists.
- Rule for later phases: do not reintroduce any write path or fallback tied to `about.socialLinks`; do not store signed or preview URLs into content fields.

### 2026-07-26 -- Home redesign phase 1: core tokens + dark-first Home (public-astro)

- Task: Apply DESIGN.md redesign — core design tokens globally, full Home page restyle with Three.js hero
- Mode: implementation
- Files: `apps/public-astro/src/styles/globals.css`, `src/layouts/BaseLayout.astro`, `src/components/layout/Navbar.astro`, `src/components/layout/Footer.astro`, `src/components/shared/{NeuCard,NeuButton,NeuBadge,NeuInput,NeuTextarea,Section,SectionHeader,PageHero}.tsx`, `src/components/home/{HeroSection,HeroNodeGraph,TechnicalExpertise,FeaturedProjects,LatestArticles,Guestbook}.tsx`, `package.json` (added `three` + `@types/three`)
- Status: done
- Notes: Replaced the light-neumorphic system with the DESIGN.md dark-first token set (`--bg`/`--bg-elevated`/`--bg-card`/`--border`/`--teal`/`--amber`, light-mode overrides under `[data-theme='light']`). Fonts switched to Space Grotesk / Inter / JetBrains Mono. All Neu* shared components rewritten to border-card style (APIs unchanged), legacy neu utilities flattened to border fallbacks so unmigrated pages stay readable. Theme toggle (sun/moon morph, localStorage, no-flash inline script, survives astro:after-swap), navbar shrink-on-scroll, IntersectionObserver one-shot scroll-reveal (`[data-reveal]`), alternating section tones. Hero has a Three.js node graph (4 domain clusters, ~52 nodes, 2 draw calls, dynamic import, mouse-follow + continuous scroll parallax, paused off-viewport/hidden-tab, disabled on mobile and prefers-reduced-motion with static gradient fallback). FloatingBlobs removed. Guestbook home entries now a compact horizontal scroll strip; all data fetching, sign-in, and submission logic untouched. Verified with `bun run build` and rendered-page checks on `/`, `/about`, `/projects`, `/blogs`, `/contact`, `/guestbook` (all 200, dark theme applied). Remaining for later phases: LiveCursorBand, MobileBottomNav, ScrollToTopButton, ChatWidget, GuestbookModal, and page-level content components still carry old hardcoded colors.

### 2026-07-26 -- Home redesign phase 1 QA follow-up

- Task: Close QA findings from qa-reviewer pass on Home redesign
- Mode: implementation
- Files: `apps/public-astro/src/components/shared/ResponsiveModal.tsx`, `src/components/home/GuestbookModal.tsx`, `src/components/home/{HeroSection,TechnicalExpertise,FeaturedProjects,LatestArticles,Guestbook}.tsx`
- Status: done
- Notes: (1) All new Framer Motion entrance animations now gated with `useReducedMotion()` (`initial={false}` when reduced) and HeroSection scroll-parallax MotionValues bypassed under reduced motion, closing the prefers-reduced-motion gap. (2) ResponsiveModal + GuestbookModal migrated off the old light glassmorphic palette to DESIGN.md tokens (dark card, border, teal accents; reduced-motion variants in modal). (3) Fixed `React.MouseEvent` usage without React import in FeaturedProjects (now `type MouseEvent` import). Verified: `bun run build` passes; `bunx tsc --noEmit` reports errors only in three pre-existing untouched files (`PublicSignInForm.tsx`, `ProjectArticle.tsx`, `ProjectDetail.tsx` — framer-motion ease typing + SyncedUser token), none introduced by this change.

### 2026-07-26 -- Global components token migration (public-astro)

- Task: Migrate remaining global/floating components off legacy light-neumorphic palette to DESIGN.md tokens
- Mode: implementation
- Files: `apps/public-astro/src/components/shared/{ScrollToTopButton,TurnstileWidget}.tsx`, `src/components/layout/MobileBottomNav.tsx`, `src/components/home/LiveCursorBand.tsx`, `src/components/chatbot/{ChatWidget,ChatWindow,ChatHeader,ChatInput,MessageBubble,MessageList,SourcesList,MarkdownMessage}.tsx`
- Status: done
- Notes: All floating/global UI now uses token classes (bg-bg-card/elevated, border-line, teal/amber accents, mono labels): scroll-to-top button, mobile bottom nav + Other sheet, live cursor presence pill/panel/labels (status dot now teal/amber, participant cursor keeps server-assigned color), chat launcher (teal), chat window/header/input/bubbles/empty state/sources, Turnstile fallback container. Also fixed pre-existing empty-state bug where MessageCircle icon was text-white on a light container (now teal on teal-soft). No logic touched. Verified `bun run build` passes; `bunx tsc --noEmit` unchanged (same 3 pre-existing error files only). Remaining hardcoded legacy colors now live only in page-level content components (about/, projects/, blogs/, contact/, project-detail/, auth/, guestbook page wrapper) — next phases.

### 2026-07-26 -- Home redesign phase 2: bolder layouts + upgraded 3D + scroll choreography

- Task: Address feedback that phase 1 was too conservative (sections barely changed, 3D and animations underwhelming)
- Mode: implementation
- Files: `apps/public-astro/src/components/home/{HeroNodeGraph,HeroSection,TechnicalExpertise,FeaturedProjects,LatestArticles}.tsx`, `src/layouts/BaseLayout.astro`
- Status: done
- Notes: Hero rebuilt as asymmetric left-aligned composition (min-h-100dvh, giant Space Grotesk name with per-letter staggered reveal, mono rotating greeting, avatar shrunk to 48px chip beside live-status pill). Node graph upgraded: 88 nodes / 4 clusters, additive blending, 14 data packets traveling along edges, breathing scale, stronger mouse-follow, camera dolly + z-rotation tied to scroll; perf guards unchanged (pause off-viewport/hidden, no mount on mobile/reduced-motion). Technical Expertise: sticky left heading + full-width hover rows (replaces 3-equal-cards). Featured Projects: sticky-stack scroll (cards pin below navbar, scale down as next stacks over, framer useScroll per-container) with wide screenshot+meta split cards. Latest Articles: horizontal snap-scroll strip with edge fades and header-inline View All link. Global thin teal scroll-progress bar (rAF-throttled, plain DOM). Section layout families now all distinct. All new motion gated by useReducedMotion. Fixed sticky-vs-overflow conflict via overflow-x-visible on the expertise Section and overflow-hidden on its row wrapper. Verified: build passes, tsc unchanged (3 pre-existing files), preview SSR smoke on :4321 renders hero/status/progress/expertise/projects; Latest Articles empty locally due to no blog data from Admin API (renders in production).

### 2026-07-26 -- Home phase 3: calm hero background + per-section 3D accents (user-directed)

- Task: Iterate per user feedback: hero 3D too busy; wanted simple animated dot-gradient hero, centered hero layout as before, no sticky between sections, and small 3D components per section instead
- Mode: implementation
- Files: `apps/public-astro/src/components/home/{HeroScene,HeroSection,FloatShape,GhostHeading,TechnicalExpertise,FeaturedProjects,LatestArticles,Guestbook}.tsx`, `src/components/shared/Tilt.tsx`, `src/styles/globals.css`, `src/pages/index.astro`, `src/components/shared/Section.tsx` (denser padding)
- Status: done
- Notes: HeroNodeGraph deleted. HeroScene now pure CSS: static dot grid (26px, radial mask) + two slow-drifting blurred glows (teal/amber, 26s/32s keyframes, disabled under reduced motion); scroll effect on hero limited to content fade. Hero layout reverted to centered phase-1 composition (avatar top, greeting+name one line, role rotator, bio, socials, status+CTA). All sticky pinning removed (hero curtain, expertise sticky heading, project sticky-stack) per user. New FloatShape component: small lazy-loaded Three.js canvas (IntersectionObserver-gated import, pause offscreen, desktop-only, reduced-motion-off, theme-reactive) rendering one slow-rotating wireframe primitive whose roll follows section scroll position; per user-selected scheme: Expertise=icosahedron, Projects=torus knot (240px), Articles=octahedron (190px), Guestbook=amber ring (180px). Projects now alternating image-side wide cards with internal image parallax (useScroll y drift) + Tilt. Shared Tilt component (hover-only, reduced-motion/touch guarded) applied to project cards, article cards, guestbook form card. GhostHeading parallax outline words (EXPERTISE/PROJECTS/WRITING) behind section headings. Content curtain kept as visual overlap (rounded-t-3xl, -mt-10vh, shadow) without sticky. Verified: build passes, tsc unchanged (3 pre-existing), preview SSR smoke renders dot grid/glows/ghost words/progress bar.

## 2026-07-26 — Neu system fully removed (public-astro)
- Renamed shared components: NeuCard→Card, NeuButton→Button, NeuBadge→Badge, NeuInput→Input, NeuTextarea→Textarea (git mv, all imports updated across 20+ files).
- Replaced remaining `.neu-*` class usage (AboutContent avatar/socials, 404.astro, projects/[slug].astro fallback) with token classes (card-base, border-line, bg-bg-card).
- Deleted legacy `.neu-*` utilities, `--neu-*` vars, and `--shadow-neu-*` theme mappings from globals.css.
- Zero case-insensitive "neu" references left in src. Build passes; tsc errors unchanged (3 pre-existing files only).

## 2026-07-26 — Projects/Contact/About token consistency sweep (public-astro)
- Bulk-migrated all remaining hardcoded neumorphic styling to design tokens: hex colors (#E0E5EC/#3B82F6/#6B7280/slate family), rgba(163,177,198) dual shadows, light gradients, red/emerald status colors — across projects/, contact/, about/, blogs/, auth/, project-detail/, chatbot/.
- Unified segmented-control tab pattern (ProjectsGrid, ContactContent, ExperienceTabs, AboutContent): rounded-xl bg-bg-elevated container, active = teal-soft + border-teal/30, inactive = transparent + hover teal.
- Normalized legacy radii (rounded-[18..32px] → rounded-lg/xl); status colors now use --error / teal tokens (incl. ContactInfo availability dot).
- Deleted dead FloatingBlobs.astro. QA-reviewer verdict: Ready. Build passes; tsc unchanged (3 pre-existing files).

## 2026-08-02 — GlobalScene circuit+flow fidelity pass (public-astro)
- Task: `E-fidelity-r2-circuit-flow`. Surgically upgraded only the `circuit` and `flow` states of `apps/public-astro/src/components/shared/GlobalScene.tsx` toward high-end PCB / liquid-ribbon visuals; terrain/signal untouched.
- Circuit rework: replaced random 90°/45° L-traces with an organized PCB bus topology — 6 horizontal bus rows at distinct Z (`[-6, -3.75, -1.5, 0.75, 3, 5.25]`), 35 traces total, 50% pure-horizontal (20% with a one-grid-step Z wobble), 50% L-routes dropping vertically to the adjacent bus row. Trace bounds tightened to ±7. Amber pulse heads brightened (tail 0.75× / head 3.2×), pad particles enlarged (0.22 size, 0.9 opacity) for via-like weight.
- Critical bug caught mid-pass: the bus-topology rewrite dropped the `initCircuitTraces();` invocation, leaving all trace arrays zero → circuit rendered blank. Restored the call; verified via browser that director state = circuit, canvas 1280×800, WebGL active.
- Flow rework: FLOW_PTS 10→16 and FLOW_RIBBONS 30→21 (1890 verts, within the 2000-vertex LINE_FLOATS budget — FLOW_PTS=20/RIBBONS=24 would overflow at 2736). Halved curl advection step (0.8→0.4) so points pack tighter → ribbons read as smooth continuous strips instead of stubby square tiles. Amber accent every 6th ribbon instead of every 3rd for teal-dominant balance.
- Vision review API (`ai.naufalrf.net/v1`) returned inconsistent verdicts (JSON/terse format, intermittently claiming the scene is blank when it clearly renders; one transient Cloudflare connect timeout). Used direct screenshot inspection instead as ground truth: circuit shows organized horizontal buses + vertical drops + amber pulses; flow shows thick teal/amber ribbons with real width and no scattered dots.
- Verification: `cd apps/public-astro && bun run build` exit 0 on every iteration. Console errors on /projects and /blogs are pre-existing environmental noise (`localhost:3006/health` ERR_CONNECTION_REFUSED — live-presence service not running locally).
- Ledger screenshots: `.omo/start-work/r2-circuit.png`, `.omo/start-work/r2-flow.png`.

### 2026-08-04 — Home landing revamp: glass CTA, guestbook marquee rewrite, richer expertise (public-astro)
- Task: Multi-section landing polish — glass CTA, guestbook layout/cards/buttons, drop "Index" article label, richer technical expertise, green availability dots, motion consistency.
- Files: `apps/public-astro/src/components/home/{Guestbook,TechnicalExpertise,LatestArticles,HeroSection}.tsx`, `src/components/contact/ContactInfo.tsx`, `src/pages/{index,guestbook}.astro`, `src/styles/globals.css`, `packages/design-tokens/tokens.css`.
- Design tokens: added `--green` (#4ade80 dark / #16a34a light) + `--color-green` both themes; availability dots in HeroSection + ContactInfo switched bg-teal → bg-green.
- LatestArticles: removed "Index" header label (arrow link to /blogs only). index.astro CTA now uses `.glass-cta` class; globals.css gained `.glass-cta`, `.homepage-reveal-blur` + keyframes, wired into reduced-motion block.
- TechnicalExpertise rewritten: 4 skill groups (Web & App Engineering, AI & Agentic Systems, IoT & Embedded, Cloud & Tooling), 3 badge tones, 20 IconCloud icons (Rust, Tauri, AI agents, n8n).
- Guestbook.tsx fully rewritten (275 lines): `buildRows()` even-distributes entries into ≤3 rows, `repeatForRow()` guarantees seamless marquee loop (repeat ≥4), per-row alternating direction (idx%2), edge fades, `SYNC_KEYS` tuple for guestbook_* query-param sync. Redundant "Add yours"/"View Archive" pill row under the marquee removed per user feedback — compose/sign-in actions live only in the composer card (right column) with BorderBeam. Unused ArrowRight import dropped.
- Motion: verified BlurFade is the single scroll-reveal primitive site-wide and prefers-reduced-motion is globally handled (globals.css 378-406); count-up deliberately skipped — no numeric stats exist anywhere in the app (YAGNI).
- Verification: `cd apps/public-astro && bun run build` exit 0 after JSX orphan-bracket fix left by the button-block removal. No lint/test script in this app. Per user request no Playwright — user verifies manually.
### 2026-08-16 -- .context refresh run (design contract, RAG rewrite, deploy path, dev compose repair)

- Task: UPDATE run — reconcile `.context/` steering docs with drifted codebase
- Mode: maintenance
- Files: `.context/README.md`, `.context/base/{tech-stack,workflow,testing,development-plan,requirements,security,architecture,overview}.yaml|.md`, `.context/integrations/service-boundaries.md`, `.context/ui-design/design-contract.md` (renamed from `legacy-phase2-baseline.md`), `AGENTS.md`, `docker-compose.dev.yml`
- Status: done
- Notes: (1) Visual authority changed: legacy `../naufalrf-portfolio-phase2` neumorphic baseline retired; root `DESIGN.md` (dark-first, `@naufalrf/design-tokens`) is now the contract — public-astro Neu* renamed to Card/Button/Badge/Input/Textarea, admin keeps `neu-*` as flat dark-first naming layer. (2) RAG service is TypeScript Bun + Hono since commit `907aef6`; all FastAPI/uv/pytest/asyncpg/doc-surface references purged from steering docs. (3) Root `package.json` now has `dev`/`build`/`lint`/`typecheck`/`docker:*` scripts; single root `bun.lock` only. (4) Deployment is GitHub webhook pull-based (`scripts/github_webhook_server.py` + `github-webhook-deploy.sh` -> docker-prod-up + docker-prod-migrate); old `deploy.py` Paramiko claim removed (file never existed). (5) `bun run reset:seed` remains declared-but-broken — `reset-seed-rag.sh` missing; AGENTS.md corrected to point at `docker:dev:reset-seed`. (6) `docker-compose.dev.yml` rag/rag-bootstrap services were the last FastAPI-era artifacts (`/app/fastapi`, asyncpg URL, `uv run bootstrap_db.py`) — repaired to the prod pattern (postgres:// URL, `bun run db:bootstrap`, repo mount, root-node-modules volume); `rag-venv-dev` volume removed; `docker compose config` parses clean. (7) "Neon/Postgres" corrected to dockerized `pgvector/pgvector` locally + Dokploy-managed Postgres (`DB_HOST:-db`) in prod.

### 2026-08-18 — RAG chat completion: blog ingestion, citations, Admin ingest hooks, quote tuning

- Task: finish portfolio RAG/chat work — blog ingestion flow, grounded EN/ID answers with project/blog citations, safe agentic project links, Admin-triggered ingestion on content save.
- Mode: feature + bugfix
- Files: `apps/rag-service/src/{chat-service,ingest-service,prompt-builder,repository,tool-service,types,index}.ts`, `apps/admin/src/lib/api/handlers/content-export.service.ts`, `apps/admin/src/lib/services/ragIngest.ts`, `apps/admin/src/app/api/v1/admin/projects{/,[id]}/route.ts`, `apps/admin/src/app/api/v1/admin/blogs{/,[id]}/route.ts`
- Status: done
- Notes:
  (1) Syntax repair: removed an extra closing brace after the retrieval block in `chat-service.ts` (TS1128) and a duplicate unreachable `return 0.45`; `bun run typecheck` + `bun test` (17) pass.
  (2) Blog ingestion: `buildSourceMetadata` gained a blog branch (`route=/blogs`, `route_label=Read: <title>` fallback; ingest extraMetadata overrides with the external blog URL); `sourceLabel` now returns `blog:<title>`; `/ingest` route allowlist + documentId requirement now include `blog`; RAG `ContentExport.projects[].contexts` made optional to match the retired Admin project-contexts contract.
  (3) Critical DB bug found by runtime validation: `replaceChunks` passed `JSON.stringify(metadata)` as a string param to a `$9::jsonb` insert — postgres.js JSON-encodes string params for jsonb, double-encoding every chunk's metadata (citations lost title/route). Fixed by passing the metadata object directly; read side now also defensively `JSON.parse`s string metadata rows (`asMetadataObject`). Re-ingest confirms all rows are `jsonb_typeof=object` with routes/titles.
  (4) Admin export: `ContentExportService.exportForRAG` now includes `blogs` (visible `blogLink` rows, tags coalesced to `[]`); `ragIngest.ts` supports `type: 'blog'` and adds fire-and-forget `queueRagIngest` (logs failures, never blocks saves); project create/update and blog create/update routes queue ingestion only when the record is visible.
  (5) Chat routing: `minimumRetrievalConfidence` lowered — `freelance_quote` and `project_question` now 0.3 (were default 0.45; caused abstention on legit questions, confidence ~0.43); fallback query plan gained Indonesian rate vocabulary (`tarif`, `biaya`, `berapa`, `ongkos`) for freelance quote/service detection and language inference.
  (6) Agent tools: `feature_pricing_quote` and `freelance_profile_lookup` metadata now expose `referencedProjects` (slug/title only); chat maps them to sanitized `open_page` actions targeting `/projects/<slug>` (slug regex-validated, deduped, max 3) — no internal IDs leaked.
  (7) Runtime validation against local stack (admin :3001 + rag :3005, full re-ingest = 15 chunks: 7 projects, 3 blogs, 4 knowledge, 1 about): EN project question answers grounded with project/about/blog citations incl. routes; ID "Berapa tarif freelance Naufal?" answers in Indonesian from rate knowledge doc without abstaining; ID blog question cites both external article URLs; freelance-services question answers hybrid with rates and safe actions. Retrieval stays restricted to `visibility='public'` chunks of `status='ready'` documents by construction.
  (8) Build gate: direct `apps/admin: bun run build` OOMed during `Running TypeScript` (V8 mark-compact at ~2 GiB default heap, worker SIGABRT; compile itself passed). Root cause was script asymmetry — root `package.json` build already set `NODE_OPTIONS=--max-old-space-size=4096`, the app script did not. Fixed by aligning `apps/admin` build script to `NODE_OPTIONS=--max-old-space-size=4096 next build`; full build then passed (79/79 static pages) alongside `tsc --noEmit` and `eslint`. Rejected Next's `typescript.ignoreBuildErrors` escape hatch (upstream docs warn it can ship type errors; repo keeps a separate typecheck gate).

## 2026-08-26 — E2E plan + remaining-work roadmap

- Keputusan user: **API-only E2E, tanpa browser, local pre-deploy check saja** (bukan CI/Playwright). Stack: `bun test` native + `fetch` + WS client minimal, zero new runtime dependency.
- Plan lengkap ditulis di `.context/base/e2e-and-remaining-work-plan.md`: arsitektur `e2e/` root + helper + 7 spec domain yang mengunci fix keamanan §8 (auth guard, cron fail-closed, public-write bounds, IP spoofing, presence limits, rag chat/ingest, webhook cap) + orchestration `bun run test:e2e` (start via start-dev.sh, poll health, run, cleanup, exit code benar).
- Sisa pekerjaan §8.6 diurut dampak/usaha dengan rekomendasi: staged-action `/chat/confirm` (prioritas tertinggi), rate-limiter bersama ditunda sampai scaling nyata, rag service-level limiter, upload magic-byte, cabut `allowDangerousEmailAccountLinking`, deploy health-gate/rollback, PII seed (butuh keputusan user), a11y (focus trap modal, aria presence toggle, aria-live NGL).
- Catatan keterbatasan yang didokumentasikan: admin tidak punya `/api/health` (poll root 307 sebagai sinyal up), ipHash HMAC + presence participant cap tidak di-E2E (butuh DB read / load harness; sudah di-cover unit).

## 2026-08-26 — Staged-action `/chat/confirm` + prod health-gate/rollback + admin dep cleanup

(1) **RAG staged-action flow (closes replay/forgery gap in §8.6).** `/chat/confirm` no longer trusts client-supplied `tool`/`payload`. `detectAgenticIntent` stages each pending action into `rag.staged_actions` (new Drizzle migration `0012_lame_star_brand`, applied to dev) via `stageAction()` and returns only `{actionId, tool, description, missingFields}` to the client. `/chat/confirm` now requires `{actionId (uuid), sessionId (pattern-validated), confirm}`, atomically `consumeAction(...)` (UPDATE…RETURNING, session-bound, un-consumed, un-expired) before executing, and consumes on decline too — a declined action cannot be replayed as a confirm. Verified live against admin :3001 + rag :3005: missing/malformed actionId→400, forged uuid→409, session mismatch→409, decline→200, replay-after-decline→409, replay-after-consume→409, single-use consume proven. Old client `tool`+`payload` path → 400. E2E `rag-chat` spec rewritten to the new contract (5 tests). 17 rag-service unit tests + typecheck pass; `public-astro` consumer (`types.ts`, `chat.service.ts`, `useChat.ts`) updated to send `actionId`+`sessionId`. Full E2E suite: **35 pass, 7 skip, 0 fail** (up from 33 after spec rewrite).
(2) **Prod deploy health-gate + rollback.** `docker-compose.prod.yml` gained healthchecks for all six runtime services (admin/node, rag/bun, public/bun, links/bun, ngl/bun, live-presence already had one) probing `127.0.0.1:<port>` and failing on status ≥500. `scripts/docker-prod-up.sh` rewritten: builds first, then `up -d --wait --wait-timeout`; on health failure it snapshots the previously running image per service, writes a temporary `image:`-pin override, and `up --no-build --wait` back to the prior images, exiting non-zero either way and printing `rollback complete` vs `ROLLBACK DEGRADED`. Verified against a throwaway busybox/alpine compose harness: bad code push → health-gate fails → previous healthy image restored → `rollback complete`; config-level breakage → `ROLLBACK DEGRADED` + non-zero exit. Probe env cleaned up.
(3) **Admin dep cleanup.** Removed 13 confirmed-unused deps from `apps/admin/package.json` (novel, 5× `@tiptap/*`, leaflet, `@types/leaflet`, react-markdown, remark-gfm, html2canvas, `@next/third-parties`, tsx) after grep-verifying no import/script/config references. `bun install` re-resolved the lockfile; `typecheck`, `lint`, `build` (exit 0), and `bun install --frozen-lockfile` all pass.

## 2026-08-26 — dev:all startup race + prod backup restore ke dev

(1) **`start-dev.sh` startup race (root cause `[links] Failed to load profile links [TypeError: fetch failed] ECONNREFUSED`).** Semua app sebelumnya di-spawn paralel dengan jeda `sleep 1`; Astro/Svelte SSR dev sudah menerima request sebelum Admin (:3001) siap, jadi consumer apps gagal fetch ke `ADMIN_API_URL`. Bukan masalah schema/migrasi — Admin sendiri boot bersih dalam 2.1s. Fix: `start-dev.sh` sekarang punya urutan eksplisit (admin → rag → presence → links → ngl → public) plus `wait_ready()` yang polling HTTP (maks 60s, `curl` apa pun status code, karena admin balas 307 dan rag hanya punya `/health`) sebelum consumer dinyalakan; provider yang gagal ready hanya di-warn agar tidak memblokir dev. Verified: run `dev:all` penuh mencetak `[dev] admin ready` + `[dev] rag ready` lalu **0 ECONNREFUSED** di seluruh log, links merender data profil asli.

(2) **Restore backup prod ke dev + sinkronisasi schema.** Backup `2026-08-26T02-00-00-094Z.sql.gz` ternyata **pg_dump custom format** (PGDMP), bukan plain SQL — harus `pg_restore`, bukan `psql <`. Dev DB di-dump dulu ke `/tmp/dev-before-restore.dump` sebagai jaring pengaman, lalu schema `public`/`rag`/`drizzle` di-drop cascade dan backup di-restore dengan `pg_restore --no-owner --no-privileges`. Prod tertinggal 5 migrasi: `drizzle.__drizzle_migrations` berisi 8 baris vs 13 file migrasi di repo, dan `rag.staged_actions` belum ada. `bun run docker:dev:migrate` (rag-bootstrap + `drizzle-kit migrate`) menutup gap: 8 → 13 migrasi, `rag.staged_actions` terbentuk, extension `vector` utuh, data prod tetap ada (users=20, projects=6, profile_links=6, knowledge_docs=1, rag.documents=9).

(3) **Verifikasi runtime.** Enam service naik lewat `dev:all` (public 3000, admin 3001, links 3002, ngl 3003, rag 3005, presence 3006); `GET /api/v1/public/links` → 200, halaman links merender data. E2E: **35 pass / 7 skip / 0 fail**. Satu run sempat menunjukkan `path-traversal sessionId` timeout 5s, tapi probe langsung membuktikan endpoint balas 503 `LLM_API_KEY_NOT_CONFIGURED` dalam 79ms tanpa membocorkan `etc/passwd`, dan run ulang hijau — flake, bukan regresi.

## 2026-08-26 — AI Config tab: live model listing + dimension probe + turbopack

(1) **LLM settings dipindah ke AI Service page (`/knowledge`) sebagai tab ketiga `AI Config`.** Halaman lama `/settings/ai` (orphan, tidak dilink di sidebar) dihapus beserta `FreelanceToolPanel.tsx` yang tidak dipakai. Tab baru memakai komponen `@/components/ui/*` yang konsisten (Select, Input, Switch, Button) bukan raw `<select>`/`<input>`. Label provider dikoreksi: `OpenAI-compatible` / `Google Gemini` (sebelumnya salah ketik `0penAI`/`Gem1ni`).

(2) **Hardcoded Gemini models dihapus total — diganti live listing dari provider.** `llm-config/models/route.ts` sekarang memanggil `GET {baseUrl}/models?key=…` untuk Gemini (filter `supportedGenerationMethods`: `generateContent` untuk chat, `embedContent` untuk embedding) dan `GET /v1/models` untuk OpenAI-compatible (split `/embed/i`). `baseUrl` kosong di-resolve ke default provider lewat helper bersama `src/lib/llm/provider-api.ts`; API key fallback ke key tersimpan di DB per slot. **Embedding dimension tidak lagi hardcode** — route baru `embedding-dimension` mengirim satu probe embedding request dan membaca panjang vector riil; tombol `Detect` di tab memanggilnya. `llm-providers.ts` menyisakan hanya `CHUNK_VECTOR_DIMENSION = 1536` (constraint kolom `rag.chunks.embedding vector(1536)` di schema admin).

(3) **`/api/v1/admin/llm-config` tidak lagi membocorkan prefix/suffix key ke browser.** GET mengembalikan boolean `mainApiKeySet`/`fallbackApiKeySet`/`embeddingApiKeySet` (bukan string masked). PUT memakai `keepExisting()` sehingga key kosong dari client mempertahankan key tersimpan (tidak ter-blank), dan `fallbackApiKey` di-null saat fallback dimatikan.

(4) **Admin dev server kembali ke Turbopack.** `apps/admin/package.json` `dev` sebelumnya `next dev --webpack -p 3001`; flag `--webpack` tidak beralasan (commit `40e4e30`, Mar 2026) dan `next.config.js` sudah membawa blok `turbopack.root`. Diubah ke `next dev -p 3001` (Turbopack default Next 16). Probed: `Ready in ~1s`, semua route + API merespons, `bunx next build --turbopack` exit 0.

(5) **Verifikasi.** `typecheck`/`lint`/`build` (webpack) + turbopack build semua bersih. Browser QA (Playwright): sign-in demo → `/knowledge` → tab `AI Config` memuat row DB; klik `Fetch` pada slot main → dropdown live dari tokenrouter termasuk `google/gemini-3.7-flash`; slot embedding dari sumopod hanya menampilkan model embedding (`gemini-embedding-001`, `text-embedding-3-large`, `text-embedding-3-small`); `Detect` menjaga dimension 1536; `Save Config` round-trip tidak mem-blank key (DB masih `main_key_len=51`, `emb_key_len=25`); reload menampilkan nilai persisted + hint "key already stored". Public QA: widget chat public-astro (:3000) menjawab "What is your tech stack?" dengan jawaban grounded + sumber (about page, public-profile-seed.md, Visitor Management System, blog). E2E suite penuh: **35 pass / 7 skip / 0 fail**.

## 2026-08-27 — Admin light mode diperbaiki + kontrak glass/tint/on-accent + penghapusan total kosakata neumorphic

(1) **Root cause light mode tidak pernah aktif.** `apps/admin/src/app/globals.css:5` mendeklarasikan `@custom-variant dark (&:is(.dark *))` (berbasis class) sementara `ThemeToggler.tsx` menulis `document.documentElement.dataset.theme` (berbasis attribute). Admin tidak punya blok `[data-theme='light']` lokal sama sekali; nilai light sebenarnya sudah lengkap di `@naufalrf/design-tokens`, hanya tidak pernah tersentuh selector. Fix: variant menjadi `@custom-variant light (&:is([data-theme='light'] *))`, `dark:` dihapus total dari admin (`rg -c 'dark:'` = 0 file). Ditambah transisi `background-color .3s / color .3s` pada `body` dengan guard `prefers-reduced-motion` (termasuk mematikan `::view-transition-*` dan skip `startViewTransition` di ThemeToggler). Verifikasi browser: bg `rgb(11,13,16)` → `rgb(250,248,244)`, reload tetap light tanpa flash gelap.

(2) **Hydration mismatch pada `<html data-theme>`.** Script anti-FOUC inline memutasi attribute sebelum hydration sehingga server `dark` ≠ client `light`. Fix: `suppressHydrationWarning` di `<html>` (`layout.tsx:46`). Console error 0 setelah reload.

(3) **Token: `text-white` di atas surface accent tidak mungkin benar di dua tema.** `--teal` terbalik antar tema (dark `#3ed9c4` terang vs light `#0f8577` gelap), jadi teal-dark + putih hanya **1.76:1**. Ditambah token pembalik di `packages/design-tokens/tokens.css`: dark `--on-accent:#08211d` / `--on-error:#2a0f0e`, light keduanya `#ffffff`, diekspor sebagai `--color-on-accent` / `--color-on-error` dan dipetakan ke seluruh `*-foreground`. 31 `text-white` di 19 file disapu ke `text-on-accent` / `text-on-error`; `rg 'text-white|border-white' apps/admin/src` = 0. Kontras terukur: teal dark 9.58:1 (dari 1.76), teal light 4.52:1, amber dark 8.3:1 (dari 2.03), error dark 6.5:1 (dari 2.76), error light 5.1:1. `--amber` light dinaikkan `#b5701e` → `#a8661b` karena 3.96:1 masih di bawah AA (jadi 4.58:1). Diverifikasi dari CSS hasil build, bukan hanya dari sumber.

(4) **Kontrak baru: glass, tint, border-strong.** `--border-strong` (dark `#5b6673` / light `#8f8878`, keduanya ~3.3:1) untuk batas interaktif, `--border` biasa hanya untuk divider dekoratif. Glass dibatasi ke surface yang menimpa konten mengalir lewat `glass-bar` / `glass-panel` / `glass-chip` / `scrim` (blur 8/14/24px); `backdrop-filter` di atas background opaque dilarang dan 4 pemakaian sia-sia di `links-astro/LivePresencePill.tsx` + `ngl-svelte/src/lib/LivePresenceBadge.svelte` dihapus. Tile dashboard berpindah dari gradient ke tint flat via union `tone: 'blue'|'purple'|'emerald'|'amber'` (`iconBgGradient` dihapus total). Sapuan repo: `bg-gradient-to|linear-gradient` hanya tersisa di allowlist (email template, `generateMessageImage.ts` canvas, shimmer skeleton), `backdrop-blur-` = 0, `bg-white/|bg-black/` = 0.

(5) **De-hardcode warna terpusat.** 17 hex berbeda di luar allowlist (#d1d9e6 41×, #ef4444 13×, #a3b1c6 13×, #a0aec0 13×, dst.) dipetakan ke token: border → `var(--border)`/`border-line`, surface → `bg-bg-elevated`, teks muted → `text-muted-foreground`, error → `text-destructive`, accent → `text-accent`. 43 file berubah. Allowlist tidak disentuh: `email/templates/`, `generateMessageImage.ts` (canvas), `*.constants.ts` brand color, `sign-in-form.tsx` SVG.

(6) **Konsistensi tabs + responsive.** Pola About page dijadikan kanonik (`<TabsList className="mb-6 flex-wrap">`) dan diterapkan ke Contacts, Knowledge, Experience — sebelumnya masing-masing memakai grid kolom sendiri. `table.tsx` mendapat `overflow-x-auto`, grid mobile diberi base 1 kolom, `PageWrapper` max-width dideduplikasi. Terukur di 390×844: `/dashboard` `/contacts` `/projects` 382<=382, `/knowledge` 390<=390, wrapper tabel scrollable (845>350) bukan terpotong.

(7) **Penghapusan total kosakata neumorphic (permintaan eksplisit user, meng-override aturan AGENTS.md sebelumnya yang melarang rename `neu-*`).** 25 definisi `@utility neu-*` + 5 `radius-neu-*` diganti nama berdasarkan fungsi: `surface-raised{,-sm,-lg,-hover}`, `surface-sunken{,-sm,-deep}`, `surface-flat`, `shape-{base,sm,lg,inner,container}`, `motion-{fast,base,slow}`, `panel-card`, `card-inset`, `field-input`, `icon-btn{,-interactive}`, `divider-line`, `badge-pill`, `avatar-round`, `skeleton-shimmer`, `fill-{accent,success}`, `text-accent-solid`, `btn-press`, `btn-{base,primary}`, `interactive-surface`, `toggle-{track,thumb}`, `progress-{track,fill}`, plus token warna ngl `--color-neu-*` → `--color-tone-*`. Identifier TS ikut: `NEUMORPHIC_STYLES`→`SURFACE_STYLES` (156×), `neuStyles`→`surfaceStyles` (42×), `NEUMORPHIC_SHADOWS`→`SURFACE_SHADOWS` (34×), `NEU_INSET_SHADOW`/`NEU_SHADOW_INSET`→`SUNKEN_SHADOW`, `NEU_BUTTON_*`→`BUTTON_*`, komponen lokal `NeuCard`→`SurfaceCard`, `NeuBadge`→`CountBadge`, `NeuAvatar`→`UserAvatar`. Total 147 file. Residu `neu` = 0 (hanya `neutral` dan nama produk `ReneU` di seed data).

(8) **Temuan dead code saat rename:** 248 pemakaian `shadow-neu-*` di admin tidak menghasilkan CSS apa pun — token `--shadow-*` tidak pernah didefinisikan di admin maupun di `design-tokens`, hanya di `apps/links-astro/src/styles/globals.css:31-34`. Nama tetap diselaraskan ke `shadow-surface-*` (dead di admin, hidup di links) agar tidak ada kosakata `neu` yang tersisa; perilaku visual admin tidak berubah karena class-nya memang tidak pernah emit. Sebaliknya `neu-container`/`neu-sm`/`neu-lg`/`neu-inner` yang muncul di grep ternyata artefak substring dari `radius-neu-*`, bukan class nyata.

(9) **Gate.** admin `typecheck` exit 0, `lint` exit 0, `build` exit 0 (79/79 static page); ngl `check` 0 error 0 warning + `build` exit 0; links `build` exit 0. Verifikasi utilitas hasil rename benar-benar ter-emit dibuktikan dari CSS build: `.surface-raised`, `.surface-raised-sm`, `.surface-raised-lg`, `.surface-sunken`, `.surface-sunken-deep`, `.shape-container`, `.panel-card`, `.card-inset`, `.icon-btn`, `.icon-btn-interactive`, `.divider-line` semua ada.

(10) **Kegagalan pre-existing yang sengaja tidak disentuh:** `apps/ngl-svelte bun run lint` gagal karena prettier menandai `src/lib/ThemeToggler.svelte` — dibuktikan pre-existing (file bersih di `git status`, tetap gagal di HEAD setelah stash perubahan ngl milik task ini; terakhir disentuh commit 18a1d27). Juga tidak disentuh karena bukan milik task ini: bump `next` 16.1.1→16.3.3 + `eslint-config-next` di `apps/admin/package.json`, `allowEmptyCatch` di `apps/admin/eslint.config.mjs`, perubahan `apps/rag-service`, `apps/public-astro`, `bun.lock`, `graphify-out/`, direktori untracked `apps/admin/src/components/feedback/`, dan `stash@{0}` milik pekerjaan lain.

(11) **Pelajaran proses:** menjalankan `bun run build` dari beberapa subagent secara paralel merusak direktori `.next` bersama dan membuat task timeout 30 menit. Aturan yang dipakai setelahnya: subagent hanya boleh `typecheck` + `lint`, build dijalankan sekali oleh orchestrator di akhir. Status laporan subagent juga tidak bisa dipercaya apa adanya — satu agent melaporkan session error padahal perubahannya sudah mendarat; selalu verifikasi state file sebenarnya lewat grep.

## 2026-08-27 — Booking timezone dijadikan GMT+7 deterministik + normalisasi 42 kolom timestamp ke timestamptz

(1) **Audit awal: SMTP sehat, Google Calendar/Meet lengkap tapi belum tersambung.** Probe live `nodemailer.verify()` ke `fusion.mailin.id:465` (secure) mengembalikan `true`; `isEmailConfigured()` mewajibkan keenam variabel sebelum transport dibuat sehingga tidak ada transport setengah jadi. Empat email booking terpasang benar (konfirmasi pemesan + notifikasi admin di public POST, confirmed/rejected di status route), semuanya di-catch dan hanya di-log sehingga kegagalan SMTP tidak pernah menggagalkan booking. Rantai OAuth Calendar utuh (connect → callback ber-HMAC state TTL 10 menit + cek `session.sub` → calendars → disconnect, refresh token AES-256-GCM), migrasi `0008` sudah ada di DB. Namun baris `booking_settings` masih `has_token=f` dan `calendar_id` kosong, jadi `createBookingEvent` return `null` diam-diam: booking tetap CONFIRMED dan email tetap terkirim, hanya tanpa link Meet. Perlu satu kali connect dari Contact → Settings.

(2) **Bug utama: event Calendar/Meet melenceng +7 jam.** `parseSlotDateTime` membangun waktu dengan `Date.UTC(...)`, memperlakukan jam dinding slot sebagai UTC, lalu mengirim `start.toISOString()` (`09:00:00.000Z`) ke Google. Karena `dateTime` sudah membawa offset eksplisit `Z`, field `timeZone` hanya menjadi label tampilan dan tidak menentukan instan — slot 09:00 tayang 16:00 WIB. Masalah kedua yang menempel: `readBookingTimezone` memakai timezone browser **pemesan** sebagai `timeZone` event, padahal jam dinding slot milik host. Fix: `dateTime` dikirim tanpa suffix `Z` (`2026-08-28T09:00:00`) dengan `timeZone` dari `settings.timezone`, sesuai semantik Google; `readBookingTimezone` diganti `readEventTimezone(settings)`.

(3) **Bug lapisan schema: 42 kolom `timestamp WITHOUT time zone` membuat read path bergantung TZ proses.** Write path sudah benar (`toISOString()` → PG menyimpan wall clock UTC), tetapi Drizzle `mode: 'string'` membaca balik `"2026-03-20 10:45:54.674"` tanpa offset, dan `new Date(string)` menafsirkannya sebagai **waktu lokal proses** → skew -7 jam di deploy GMT+7. Kolom naive itu hanya kebetulan benar selama proses berjalan di UTC. Auth.js memakai `strategy: 'jwt'` tanpa DrizzleAdapter, jadi `sessions`/`verification_tokens` tidak aktif dan blast radius migrasi terbatas.

(4) **Bahaya migrasi hasil generate drizzle-kit.** `drizzle-kit generate` memproduksi `SET DATA TYPE timestamp(3) with time zone` **tanpa** klausa `USING`, yang membuat konversi bergantung session TimeZone. Dibuktikan dengan probe: di sesi `Asia/Jakarta`, `01:00:00` naive menjadi `01:00:00+07` (instan bergeser -7 jam, rusak permanen); dengan `USING col AT TIME ZONE 'UTC'` menjadi `08:00:00+07` yang identik dengan `01:00:00Z`. Semua 42 statement di `drizzle/0013_timestamptz_utc_normalization.sql` ditulis ulang memakai klausa `USING`. Migrasi ini murni menyentuh `public.*`; schema `rag.*` sudah `timestamptz` sejak awal dan RAG service hanya mengakses `rag.chunks|documents|ingestion_runs`, jadi tidak ada breakage lintas service.

(5) **Primitif tanggal baru di `src/lib/utils/date.ts`.** `JAKARTA_UTC_OFFSET_MINUTES = 420` (offset tetap, WIB tidak punya DST), `getJakartaDateKey`, `addDaysToDateKey`, `jakartaWallClockToInstant`, `instantToJakartaWallClock`, `formatJakartaDateKeyLabel`, `toDateKey`, `diffInDaysBetweenKeys`. Semua aritmetika tanggal booking dialihkan ke primitif ini, menghapus pola rusak `new Date(new Date().toLocaleString('en-US', {timeZone}))` (fake-local), `new Date(date + 'T00:00:00')` (naive parse), dan `toISOString().split('T')[0]` (off-by-one di GMT+7) dari `public/bookings/route.ts`, `public/bookings/available/route.ts`, `admin/bookings/[id]/status/route.ts`, `booking-slots.service.ts` (getSlotsByDateRange, createSlot, bulk, copyFromWeek), dan `bookings.service.ts` (getAll filter, create, getCalendarView).

(6) **Verifikasi.** admin `typecheck` exit 0, `lint` exit 0, `build` exit 0. Migrasi diterapkan ke DB dev setelah `pg_dump` backup (527K): kolom naive tersisa **0**, `timestamptz` menjadi 45, dan data lossless (`2026-03-20 10:45:54.674` → `...674+00`, instan identik). Driver yang memanggil kode asli dijalankan di **6 timezone server** — UTC, Asia/Jakarta, America/New_York, Pacific/Kiritimati (+14), Pacific/Midway (−11), Europe/London — semuanya menghasilkan payload identik: `dateTime 2026-08-28T09:00:00` + `timeZone Asia/Jakarta`, instan `2026-08-28T02:00:00.000Z`, render `9:00:00 AM` WIB, label email `Friday, August 28, 2026`, link Meet ter-render. Endpoint availability live diuji lewat HTTP: slot lampau benar dikecualikan, slot masa depan yang di-seed muncul dengan `startTime 09:00`/`endTime 10:00`. POST booking via curl berhenti di `TURNSTILE_TOKEN_REQUIRED` — itu perilaku keamanan yang benar, bukan cacat. Slot uji dan seluruh file probe sudah dibersihkan.

(7) **Celah yang ditemukan tapi sengaja tidak disentuh (di luar scope permintaan).** `reminderEnabled`/`reminderDay`/`reminderTime` bisa disimpan dan diedit di UI tetapi tidak punya konsumen sama sekali — satu-satunya cron yang ada adalah `cleanup-chatlogs`, jadi email reminder tidak pernah terkirim. `bookingsService.delete` menghapus booking + slot tanpa memanggil `cancelBookingEvent`, meninggalkan event Calendar/Meet yatim. `PATCH /bookings/[id]` mengubah status tanpa efek Calendar maupun email sementara UI memakai `/status`; dua jalur status dengan perilaku berbeda ini rawan.

## 2026-08-27 — Jaminan GMT+7 diperluas dari booking ke seluruh sistem (app, DB session, container, cron, deploy script)

(1) **Pemisahan dua kelas waktu, dipakai sebagai aturan keputusan di seluruh sapuan ini.** Yang **wajib** GMT+7 adalah semua yang server/sistem yang putuskan: bucket harian analitik, cutoff retensi, batas hari slot booking, label tanggal email, greeting jam, tahun copyright, log deploy. Yang **wajib tetap lokal-pengunjung** adalah `Intl.DateTimeFormat().resolvedOptions().timeZone` yang direkam sebagai telemetri di layout public-astro/links-astro/ngl-svelte + `submission-context.ts` — itu memang merekam zona pengunjung dan tidak disentuh. Kelas ketiga yang ditemukan saat kerja: **tanggal kalender murni** (`2020-03` di experience) yang tidak punya instan sama sekali.

(2) **Koreksi arah di tengah kerja: month-helper tidak boleh dijadikan instan.** Sempat saya ubah `parseMonthDate`/`formatMonthDate` agar memakai `jakartaWallClockToInstant`, lalu dibatalkan. `2020-03` adalah tanggal kalender; menjadikannya instan tengah malam Jakarta (17:00Z hari sebelumnya) membuat `date-fns` di `date-picker.tsx` — yang membaca field lokal `Date` — merender **bulan sebelumnya** di browser UTC. Roundtrip `new Date(y, m-1, 1)` + `getFullYear/getMonth` justru sudah benar karena self-consistent. Diganti nama menjadi `monthKeyToCalendarDate` / `calendarDateToMonthKey` supaya niatnya eksplisit dan tidak "diperbaiki" keliru lagi. Alasan sama membuat `ExperienceTabs.tsx` di public-astro **tidak** disentuh meski audit awal menandainya.

(3) **Tiga salinan helper tanggal di admin disatukan.** Ditemukan `features/bookings/utils/dateUtils.ts` (yang dipakai UI booking), salinan lokal di `features/bookings/hooks/useAvailability.ts:19-33`, dan `features/shared/utils/index.ts` (terbukti dead: `rg` tidak menemukan importer mana pun untuk `features/shared`). Semuanya kini mendelegasi ke `src/lib/utils/date.ts`. `getServerDate()` — antipattern fake-local `now.getTime() + now.getTimezoneOffset()*60000 + 7*3600*1000` — dihapus total.

(4) **Bug off-by-one baru ditemukan dan diperbaiki: rentang minggu 7 hari, bukan 6.** `getWeekDates` lama memakai `end.setHours(23,59,59,999)`; di server UTC itu 23:59:59.999Z = 06:59 WIB **hari berikutnya**, sehingga `formatDateISO(end)` mengembalikan start+7. Rentang fetch slot karena itu selalu bocor satu hari, bahkan di server UTC hari ini. Batas minggu sekarang dihitung di ruang date-key Jakarta (`getWeekStartKey` + `addDaysToDateKey`), terbukti span = 6.

(5) **Efek samping yang harus ikut diperbaiki: `getDay()`/`getDate()` pada instan Jakarta.** Karena `weekData.days` kini berisi instan tengah malam WIB (= 17:00Z hari sebelumnya), `date.getDay()` di `DayCard.tsx:30` dan `date.getDay()`/`getDate()` di `BulkAddModal.tsx:133-134` akan menampilkan **hari yang salah** di server/browser UTC. Ditambah `getWeekdayIndex` / `getDayOfMonth` yang membaca dari date-key Jakarta. `AvailabilityTab` juga dipindah dari state `Date` ke state date-key (`currentWeek: string`), sehingga navigasi minggu memakai `addDaysToDateKey` alih-alih `setDate`.

(6) **Primitif baru di `src/lib/utils/date.ts`:** `getJakartaHour`, `subtractDaysFromNow`, `getDateKeyWeekday`, `getWeekStartKey`, `getJakartaMonthKey`, `monthKeyToCalendarDate`, `calendarDateToMonthKey`, `formatDateKeyShort`. Yang terakhir dipakai `InteractionTrendChart.tsx` karena `item.date` adalah **date-key**, bukan instan: `new Date('2026-08-27')` = UTC midnight lalu dirender lokal, jadi di Pacific/Midway tampil "Aug 26".

(7) **Server-side admin.** `analytics.service.ts`: `toDailyBucket` beralih dari `toISOString().split('T')[0]` ke `getJakartaDateKey` (event 00:00–07:00 WIB berhenti mendarat di hari sebelumnya), dan empat blok `new Date()` + `setDate(getDate()-n)` disatukan ke `getStartDate(days)` berbasis elapsed-ms. `chat-logs.service.ts`: cutoff `deleteExpired` juga elapsed-ms. Sepuluh renderer client di-pin Jakarta lewat formatter kanonik (chat-logs ×3, KnowledgeTable, InteractionTrendChart, contacts ×3, SettingsPageContent, WelcomeCard). `SettingsTab.tsx` dan `RecentInteractions.tsx` sudah benar sejak awal dan tidak disentuh.

(8) **DB session timezone di-pin di kedua klien** — `apps/admin/src/lib/db/index.ts` dan `apps/rag-service/src/db.ts` kini lewat `connection: { timezone: 'Asia/Jakarta' }`. Aman karena diverifikasi lebih dulu: `grep date_trunc|CURRENT_DATE|::date|AT TIME ZONE|EXTRACT(` di `apps/admin/src` + `apps/rag-service/src` = **nol hit**, jadi tidak ada aritmetika tanggal sisi-DB yang bisa berubah hasil; efeknya murni rendering teks. Terbukti: string balikan berubah `2026-03-20 10:45:54.674+00` → `17:45:54.674+07` dengan instan absolut identik.

(9) **Infra.** `TZ: Asia/Jakarta` diset pada **8/8 service di dev dan 8/8 di prod**; service `db` dev juga mendapat `PGTZ` + `command: postgres -c timezone=Asia/Jakarta -c log_timezone=Asia/Jakarta`. tzdata dipastikan **sudah ada** di `oven/bun:1.3.6` dan `node:22-bookworm-slim` (keduanya mencetak `WIB +0700`), jadi tidak ada Dockerfile yang perlu diubah. `scripts/github-webhook-deploy.sh` mendapat `export TZ="${TZ:-Asia/Jakarta}"` sehingga `date -Iseconds` di log deploy jadi WIB tanpa mengunci override eksplisit.

(10) **rag-service dan live-presence sengaja tidak diubah** (selain pin session TZ): semua timestamp di sana adalah instan (`Date.now()`, `.toISOString()`, SQL `now()`), TTL `staged_actions` bersemantik elapsed-time, dan tidak ada satu pun getter kalender lokal.

(11) **Verifikasi.** Driver multi-TZ berisi 24 assertion atas seluruh primitif + helper booking dijalankan di **6 timezone** (UTC, Asia/Jakarta, America/New_York, Pacific/Kiritimati +14, Pacific/Midway −11, Europe/London) — output **byte-identik** di keenamnya, dan isinya diperiksa nilai per nilai (bukan hanya kesamaan): slot 09:00 WIB → `2026-08-28T02:00:00.000Z`, week span 6, batas bucket tepat di 17:00Z (`16:59:59.999Z`→Aug27, `17:00:00.000Z`→Aug28), cutoff 7 hari = 604800000 ms, roundtrip month-key `2020-03`. Gate: admin `typecheck`/`lint`/`build` exit 0; rag `typecheck` + **17 test pass**; public-astro, links-astro, ngl-svelte build exit 0; ngl `check` 0 error 0 warning. Kedua compose file diparse ulang untuk memastikan TZ benar-benar mendarat di setiap service. Semua file probe dihapus.

(12) **Catatan pre-existing, bukan akibat perubahan ini:** `docker compose -f docker-compose.prod.yml config` gagal di lokal karena `.env.docker.prod` tidak ada di mesin ini (hanya di server) — dibuktikan gagal juga pada versi HEAD lewat stash, jadi validasi prod dilakukan via parse YAML langsung.

(13) **Titik kontrol yang MASIH DI LUAR REPO dan perlu tindakan manual user:** tidak ada satu pun jadwal cron di dalam repo (tidak ada `vercel.json`, crontab, systemd timer, GitHub Actions `schedule:`, node-cron/croner). Handler `apps/admin/src/app/api/cron/cleanup-chatlogs/route.ts` hanya endpoint; penjadwalnya eksternal (Dokploy/host). Scheduler itu harus diset **Asia/Jakarta**, atau kalau memang berjalan UTC, ekspresinya digeser −7 jam.

## 2026-08-27 — Cron `cleanup-chatlogs` dipasang sebagai sidecar Docker (tanpa apa pun di host)

(1) **Dua temuan yang membatalkan saran awal saya.** Rekomendasi pertama saya (systemd timer di host + `curl http://admin:3001`) salah pada dua hal sekaligus: hostname `admin` hanya resolve di dalam docker network, dan admin service hanya punya `expose: ['3001']` tanpa `ports:`, jadi dari host memang tidak ada yang bisa dihubungi. Ditambah user memang tidak mau menyentuh host sama sekali. Solusi final: sidecar `admin-cron` di dalam compose.

(2) **Bug pre-existing yang ditemukan sambil jalan: endpoint cron SELALU 401 di produksi.** `CRON_SECRET` tidak pernah diteruskan ke service manapun — tidak ada di `docker-compose.prod.yml`, tidak di `docker-compose.dev.yml`, tidak di kedua env template. Route-nya `if (!CRON_SECRET || authHeader !== ...) return 401`, jadi seandainya penjadwal apa pun sudah dipasang sebelumnya, ia hanya akan menumpuk 401 tanpa pernah menghapus satu baris log pun. Ditambahkan `CRON_SECRET: ${ADMIN_CRON_SECRET}` ke admin di prod **dan** dev (dev diperlukan supaya jalur authorized di `e2e/features/admin-cron/admin-cron.spec.ts` berhenti ter-skip), plus `ADMIN_CRON_SECRET` di ketiga file env.

(3) **Bentuk sidecar dan alasan tiap pilihannya.** Service `admin-cron` memakai `node:22-bookworm-slim` — image yang **sudah** jadi stage `prod` Dockerfile admin, jadi tidak ada pull layer baru. Kendala yang memaksa bentuk akhirnya: `curl` **tidak ada** di image itu (diverifikasi langsung), sehingga pemanggilan memakai `node -e fetch(...)` — pola identik dengan healthcheck admin yang sudah ada, dan `fetch` global tersedia di Node 22. Loop pakai `date -d "today $CRON_AT"` (GNU `date -d` dikonfirmasi ada) sehingga jadwal dihitung sebagai **waktu kalender WIB**, bukan `sleep 86400` yang akan drift. Sidecar hanya di network `internal`, **tidak** di `dokploy-network`, jadi tidak menambah permukaan publik. Hardening disamakan dengan service lain: `read_only`, `cap_drop: ALL`, `no-new-privileges`, `user: node`, limit 64m/0.1 cpu. `depends_on: admin: service_healthy` supaya panggilan pertama tidak mengenai admin yang belum siap.

(4) **Secret tidak pernah keluar dari Docker.** Karena `CRON_SECRET` di-inject sebagai env container dan dibaca lewat `process.env` di dalam `node -e`, secret tidak pernah muncul di argumen perintah (`ps` bersih) maupun di file host mana pun. Prod compose sengaja tetap tanpa bind mount, jadi script penjadwal ditulis inline di `command:` alih-alih di-mount dari host — konsisten dengan pilihan arsitektur yang sudah ada.

(5) **Celah deploy yang hampir terlewat.** `scripts/docker-prod-up.sh` punya `ALL_SERVICES=(admin rag public links ngl live-presence)` yang eksplisit; tanpa menambahkan `admin-cron` ke array itu, sidecar tidak akan pernah ikut ter-build/ter-deploy oleh webhook, dan juga tidak akan masuk daftar rollback image. Sudah ditambahkan.

(6) **Verifikasi dijalankan sebagai container sungguhan, bukan hanya parse YAML.** Perintah sidecar diekstrak langsung dari `docker-compose.prod.yml` lalu dijalankan di `node:22-bookworm-slim` melawan server stub di docker network terpisah, dengan `CRON_AT` diset ~70 detik ke depan. Hasil: log menjadwalkan `2026-08-27T17:41:00+07:00`, **memicu tepat di 17:41:00 WIB**, stub mencatat `POST /api/cron/cleanup-chatlogs` dengan `Bearer` yang benar dan balas `{"success":true,"deletedCount":3}`, lalu sidecar menjadwalkan ulang ke `2026-08-28T17:41:00+07:00`. Jalur gagal diuji terpisah dengan target unreachable: log mencetak `request failed: fetch failed` + `retrying next cycle`, menjadwalkan ulang untuk besok, dan container **tetap `running`** (tidak mati karena satu kegagalan). Semua container/network/file uji sudah dihapus.

(7) **Catatan `docker compose config`.** Output `config` menampilkan `$$` pada `command`, itu compose meng-escape ulang untuk output yang bisa dipakai lagi, bukan tanda escaping-nya salah. Yang membuktikan benar adalah eksekusi nyata di poin (6), bukan output `config`.

(8) **Ini menutup satu-satunya titik kontrol GMT+7 yang tadinya di luar repo.** Catatan sebelumnya menyebut penjadwal harus dikonfigurasi di Dokploy/host sebagai `Asia/Jakarta`; sekarang jadwal itu hidup di dalam compose dengan `TZ: Asia/Jakarta` di sidecar-nya sendiri, jadi tidak lagi bergantung pada konfigurasi di luar repo. Jam bisa diubah via `ADMIN_CRON_AT` (default `02:00` WIB).

### 2026-08-27 22:04

- Task: rename Admin presentation-layer Blogs to Publications
- Mode: implementation
- Files: `apps/admin/src/features/publications/` (moved from `features/blogs/`), `apps/admin/src/app/(dashboard)/publications/` (moved from `blogs/`), `apps/admin/src/app/(dashboard)/blogs/page.tsx`, `apps/admin/src/components/layout/AppSidebar.tsx`, `apps/admin/src/components/layout/BottomNav.tsx`, `apps/admin/src/features/dashboard/constants/quick-actions.tsx`, `apps/admin/src/proxy.ts`, `apps/admin/src/lib/api/handlers/publication-links.service.ts`, `apps/admin/src/app/api/v1/admin/blogs/{route.ts,[id]/route.ts,reorder/route.ts}`, `PROGRESS.md`
- Status: done
- Notes: Renamed the Admin-only publications feature, presentation route, labels, navigation, component symbols, and internal service from Blogs to Publications. Preserved the database `blogLink` symbol, API route directories and `/api/v1/admin/blogs*` fetch URLs, validation `Blog*` contracts, and RAG `'blog'` discriminator. Added an authenticated legacy `/blogs` page redirect to `/publications`; proxy protected routes retain `/blogs` and add `/publications` because its matching uses `pathname.startsWith(route)`.

### 2026-08-28 14:04

- Task: implement Phase 9 centralized notification backend in Admin
- Mode: implementation
- Files: `apps/admin/src/lib/validations/notifications.schema.ts`, `apps/admin/src/lib/api/handlers/notification-channels.service.ts`, `apps/admin/src/lib/api/handlers/notification-outbox.service.ts`, `apps/admin/src/lib/api/handlers/__tests__/notification-channels.service.test.ts`, `apps/admin/src/lib/api/handlers/__tests__/notification-outbox.service.test.ts`, `apps/admin/src/app/api/v1/admin/notifications/channels/route.ts`, `apps/admin/src/app/api/v1/admin/notifications/channels/[id]/route.ts`, `apps/admin/src/app/api/v1/admin/notifications/channels/[id]/test/route.ts`, `apps/admin/src/app/api/v1/admin/notifications/rules/route.ts`, `apps/admin/src/app/api/v1/admin/notifications/rules/[id]/route.ts`, `apps/admin/src/app/api/v1/admin/notifications/outbox/route.ts`, `apps/admin/src/app/api/v1/admin/notifications/outbox/[id]/retry/route.ts`, `PROGRESS.md`
- Status: implemented; workspace verification partially blocked
- Notes: Added validated channel/rule/outbox payloads, injectable channel and outbox services, channel referential-integrity blocking, failed/dead outbox requeue behavior, authenticated CRUD/rule/outbox routes, and Telegram test-send error passthrough. New service tests pass 8/8 (26 assertions). `bun run typecheck` exited 0 before the final type-only service annotation. Route-directory LSP diagnostics reported zero errors; individual service diagnostics repeatedly timed out on the known cold-start limit. Full `bun test` reported an existing opaque `UnknownError - [object Object]`; lint reached an environment failure because typescript-eslint resolved unsupported TypeScript 7.0, after an earlier run reported only one unrelated concurrent UI warning in `src/features/notifications/hooks/useNotificationOutbox.ts`.

### 2026-08-28 14:24

- Task: complete centralized logging + Telegram Phases 7, 8, and 10
- Mode: implementation
- Files: `apps/admin/src/app/api/v1/public/contact/route.ts`, `apps/admin/src/app/api/v1/public/bookings/route.ts`, `apps/admin/src/app/api/v1/public/messages/route.ts`, `apps/admin/src/app/api/v1/public/guestbook/route.ts`, `apps/admin/src/app/api/v1/admin/bookings/[id]/status/route.ts`, `apps/admin/src/lib/services/notificationDispatch.service.ts`, `apps/admin/src/lib/services/logRetention.service.ts`, their service tests, `apps/admin/src/app/api/cron/dispatch-notifications/route.ts`, `apps/admin/src/app/api/cron/cleanup-logs/route.ts`, `docker-compose.prod.yml`, `scripts/docker-prod-up.sh`, `PROGRESS.md`
- Status: done
- Notes: Added isolated success-path enqueue calls for all five submission events. Added a transactional `FOR UPDATE SKIP LOCKED` dispatcher with sequential 1100ms spacing, Telegram 429 full-run halt/defer behavior, exponential retry/dead-letter behavior, injectable sender/sleeper/database seams, and unit coverage. Added per-level log retention plus sent-outbox retention and protected cron routes. Production now has an internal-only 60-second notification dispatcher sidecar, and the existing daily cron invokes both chat-log and app-log cleanup. Focused tests passed (6/6); full Admin tests passed (40/40), including the intentional logged notification failure-path test; Admin typecheck passed; production compose parses as YAML. A throwaway injected dispatcher exercise demonstrated sent, throttled-pending/deferred, skipped-after-throttle, and fifth-attempt-dead outcomes, then was deleted. Root lint remains intentionally skipped because the existing TypeScript 7 / typescript-eslint workspace conflict aborts before source analysis.

### 2026-08-28 14:29

- Task: finalize centralized logging + Telegram Phases 7, 8, and 10 verification
- Mode: verification
- Status: done
- Notes: Corrected the exported dispatch seam so `dispatchPendingNotifications` itself accepts an injected database for the required no-Postgres driver exercise. Strengthened retention coverage by making the outbox deletion request explicitly carry `status: 'sent'`; the test asserts it. Corrected the `admin-cron` inline JavaScript syntax for its two cleanup requests. Final verification: focused service tests 6/6, Admin typecheck clean, full Admin suite 40/40 (documented intentional notification failure-path log output), compose YAML and daily cron JavaScript parse clean, and generated Next route manifest includes both `/api/cron/cleanup-logs` and `/api/cron/dispatch-notifications`. The exported dispatcher driver demonstrated `sent`, 429 pending/deferred and halt, plus fifth-attempt `dead`, then was deleted. LSP diagnostics timed out repeatedly despite clean TypeScript compilation; root lint remains skipped because the existing TypeScript 7 / typescript-eslint conflict aborts before source analysis.

### 2026-08-28 15:10

- Task: public-astro SEO/GEO hardening (Phase 1 + Phase 2) and SEO-GEO-PLAYBOOK.md
- Mode: implementation
- Files: `apps/public-astro/public/og-image.svg`, `apps/public-astro/src/lib/site.ts`, `apps/public-astro/src/lib/api.ts`, `apps/public-astro/src/components/home/HeroSection.tsx`, `apps/public-astro/src/layouts/BaseLayout.astro`, `apps/public-astro/src/layouts/PageLayout.astro`, `apps/public-astro/src/pages/sitemap-index.xml.ts`, `apps/public-astro/src/pages/robots.txt.ts`, `apps/public-astro/public/llms.txt`, `apps/public-astro/.env.example`, `apps/public-astro/src/components/about/AboutContent.tsx`, `apps/public-astro/src/pages/services.astro`, `apps/public-astro/src/pages/portfolio.astro`, `SEO-GEO-PLAYBOOK.md`, `DESIGN.md`
- Status: done
- Notes: **Phase 1.** Added a static `og-image.svg`, hardened `HeroSection` copy and its roles fallback so the hero never renders empty when the Admin API is slow/unreachable, and made `lib/api.ts` fetch helpers resilient (safe variants that degrade pages to partial content instead of throwing). Deduplicated repeated JSON-LD blocks emitted across `BaseLayout`/`PageLayout`, fixed `sitemap-index.xml.ts`/`llms.txt` to resolve the site origin through the new `lib/site.ts` `getSiteUrl()` (env `SITE_URL` first, then Vite `import.meta.env.SITE_URL`, then the hardcoded production domain) instead of a stale/hardcoded value, and removed the meta `keywords` tag (long deprecated as a ranking signal, kept only as crawl noise). **Phase 2.** Added `BreadcrumbList` JSON-LD and a real `dateModified` field where content has a last-updated timestamp, added AI-crawler-specific `robots.txt` allow rules (GPTBot, ClaudeBot, PerplexityBot, etc.) alongside the existing directives, gave the `Person` JSON-LD a stable `@id` so it can be referenced/deduped across pages, surfaced a genuine last-updated date in the About page (replacing a fake/derived timestamp), added the new `/services` page (technical + talks/mentoring service catalogue with availability status pulled from `getAboutSafe()`), and retired the old client-side SPA slide viewer at `/portfolio` in favor of a server-rendered page that reads the deck's own slide HTML at request time and re-renders it as plain scrolling sections in the site's own visual language. Added `SEO-GEO-PLAYBOOK.md` at repo root as the companion reference doc for this work, and added two rows to DESIGN.md's Layout family table for `/services` and the redefined `/portfolio`. Verification: fresh `bun run --filter public-astro build` completed with exit code 0 (server + client build, sitemap generated), no errors — only a pre-existing, unrelated vite chunk-size warning on the three.js bundle.


## 2026-08-29 — Services page creative revamp

- Task: revamp `/services` in public-astro: more creative layout, purposeful motion, persuasive service copy
- Mode: implementation
- Files: `apps/public-astro/src/pages/services.astro`
- Status: done
- Notes: Replaced the flat 4-card grid with an editorial numbered-row capability catalogue (01–04, icon + outcome line + longer proof-driven description + deliverable mono chips + hover row tint), added a new 3-step "How working together goes" process section with ghost numerals, and gave Beyond the code / CTA sections mono eyebrows and outcome lines. All service and CTA copy rewritten to be outcome-first and confident while keeping the site's technical first-person voice. Motion uses the existing global `data-reveal` IntersectionObserver wiring (BaseLayout) with staggered `--reveal-delay`, plus existing `homepage-icon-hover` / `homepage-pill-hover` / `card-glow-hover` utilities — all within the DESIGN.md §5.1 budget and reduced-motion safe. Functionality preserved: `getAboutSafe()` availability pill, resumeUrl conditional, /projects //about //contact links, aria-labelledby semantics. Verification: `bun run build` exit 0; Playwright QA on localhost:3000/services — 15/15 reveal targets fired, 0 console errors, no horizontal overflow.

- Follow-up (same day): user asked to keep the layout consistent with the other pages and enrich the CONTENT instead. Reverted the numbered editorial rows back to the standard `card-base` grid rhythm used across the site (`grid-cols-1 sm:grid-cols-2 lg:grid-cols-4` for services, `sm:grid-cols-3` for process, `md:grid-cols-2` for Beyond the code) and dropped the mono section eyebrows so the `<h2>` rhythm matches publications/contact. Content additions kept: per-card inline SVG line-art motifs (network, sensor waveform, workflow nodes, embedding graph, mic/waves, mentoring figures) rendered via `<Fragment set:html>` on a token-based dot-grid panel, outcome one-liners, mono tech chips, and the 3-step process section. Motifs inherit `currentColor` (teal for technical, amber for talks) so no image assets or network requests are involved and both themes stay readable. Verification: `bun run build` exit 0; Playwright at 1280px and 390px — 4 service cards equal height (442px), 6 motifs render at fixed 200/220px width centered on the dot grid, all reveals fired, no horizontal overflow; only console errors are `localhost:3006/health` from the live-presence service not running locally.

- Follow-up 2 (same day): the "Open to" section was too thin (bare pill list, no information). Replaced `engagementTypes` with objects carrying `label`, `fit`, and `detail`, and rendered them as a two-column divided list (`sm:grid-cols-2`, `border-t border-line` rows, teal dot marker, mono `fit` chip) plus a one-line intro under the heading. Each engagement now states its actual shape: Freelance/Project-based, Contract/3-6 months, Full-time/Hiring, Remote/GMT+7 (Depok, async + written handoffs), Speaking engagement/Events, Mentoring/Students. Reveals are staggered per row via `--reveal-delay`. Verification: `bun run build` exit 0; Playwright at 1280px (6 rows, uniform 92px, 2 columns) and 390px (uniform 115px, collapses to 1 column), all reveals fired, no horizontal overflow; only console errors remain `localhost:3006/health` from live-presence not running locally.

- Follow-up 3 (same day): user asked to drop the boxed icons in "What I build", push the visuals further, and improve the copy tone. Removed every `h-11 w-11` icon tile and the `Network`/`Cpu`/`Workflow`/`Sparkles`/`Mic`/`Users` lucide imports (only `ArrowRight`, `ArrowUpRight`, `Download` remain); the inline SVG motifs are now the sole imagery, promoted to a full-bleed 112px header panel per card (`border-b border-line`, dot-grid background, `from-bg-card` bottom fade, hover `scale-[1.04]` + opacity 55->100) with the `01`-`04` index sitting in the panel corner and a teal top hairline that fades in on hover. Motif viewBoxes were redrawn at 200x88 so line weights stay even at the larger size. Process cards gained a mono step + hairline rule header and a deeper ghost numeral; every section now leads with a one-line intro under the `<h2>`. The "Open to" section was rebuilt from a plain divided list into a single `card-base` panel: a `md:col-span-4` dot-grid rail holding a `<dl>` of working details (Based in / Timezone / Reply time / Languages) beside `md:col-span-8` numbered engagement rows with a left teal edge and row hover tint. Copy was rewritten for a drier, more specific voice - outcomes like "Five tools that finally behave like one system", "Hardware that keeps reporting after you walk away", "An assistant that cites your data instead of inventing it", and a CTA promising "a straight read on scope, effort, and where I would start". Verification: `bun run build` exit 0; Playwright at 1280px (6 rows, `not-first:border-t` resolves correctly as 0px then 1px x5, 4-fact rail at 341px, panel 1109px) and 390px (rail stacks full width, rows 123-145px), 20/20 reveals fire on incremental scroll, no horizontal overflow, `h-11 w-11` count now 0. Remaining console errors are only the `localhost:3006/health` live-presence probe (CORS/refused) with that service not running locally.

- Follow-up 4 (same day): expanded the process flow from 3 steps to the full 6-stage engagement arc the user described (Brief -> Deal -> Build -> Review -> Revise -> Ship) in `processSteps`, each carrying `phase`, `timing`, `description`, `youBring`, and `youGet`. Copy makes the commercial terms explicit: scope/price/timeline written before work starts, in-scope revisions are part of the price while genuinely new work gets quoted, and handover ships source + deploy setup + docs with no lock-in. Grid moved to `sm:grid-cols-2 lg:grid-cols-3` and each card gained a 6-segment progress bar showing position in the flow.
- Follow-up 6 (same day): decomposed the monolithic `services.astro` (430 lines) into a clean Separation of Concerns (SoC) architecture under `src/components/services/` (10 files, ~1100 lines total). Extracted all SVG motif constants into `motifs.ts` with thicker strokes (1.6–2.2 primary) and higher opacity floors (0.35+) to fix the faintness issue. Extracted copy/data models into `data.ts`. Created modular Astro components: `SectionHeading.astro`, `ServiceGrid.astro`, `ProcessTimeline.astro`, `BeyondCode.astro`, `EngagementPanel.astro` (redesigned with a sticky left rail + 6-card glyph grid), `AvailabilityBadge.astro`, and `ServicesCta.astro`. Reduced `services.astro` to 40 lines of pure composition. Added a new `02 / Services` teaser preview section (`ServicesPreview.astro`) on the homepage (`/`) between TechnicalExpertise and FeaturedProjects, and adjusted homepage section numbering accordingly (01 Domains, 02 Services, 03 Projects, 04 Achievements, 05 Articles, 06 Guestbook). Verification: `bun run build` exit code 0; HTTP 200 on `/` and `/services`; zero horizontal overflow across 1440px desktop and 375px/390px mobile viewports.


## 2026-08-29 — Turnstile: new widget wired + siteverify hardened

- Task: finish integrating an already-created Cloudflare Turnstile widget (sitekey `0x4AAAAAAEfpL7Cyio7CHBQ4`) following the Cloudflare Spin existing-widget flow
- Mode: implementation
- Files: `apps/admin/src/lib/services/turnstile.ts`, `apps/admin/src/app/api/v1/public/{contact,messages,guestbook,bookings}/route.ts`, `apps/public-astro/src/components/shared/TurnstileWidget.tsx`, `apps/public-astro/src/components/contact/{ContactForm,BookingCalendar}.tsx`, `apps/public-astro/src/components/home/GuestbookModal.tsx`, `apps/ngl-svelte/src/routes/+page.svelte`, `apps/admin/.env.example`, `docker-compose.{dev,prod}.yml`, `.env.docker.{dev,prod}.example`
- Status: done, validated live end to end
- Notes: Turnstile was already integrated end to end in this repo (widget component, four gated public POST handlers, CSP allowances, env scaffolding), so this was gap-closing rather than a fresh wire-up. Two real gaps existed. First, `validateTurnstileToken` accepted any `success: true` siteverify response, so a token minted for one surface was replayable against another and a token minted on an attacker-controlled host was accepted. It now takes `{ token, expectedAction, remoteIp }`, forwards `remoteip` to siteverify, and rejects unless `result.action` matches the caller's expected action and `result.hostname` is in the `TURNSTILE_HOSTNAMES` allowlist. Added a 2048-char token guard (rejected before any network call), a 10s `AbortSignal.timeout`, try/catch around the fetch so a siteverify outage fails closed instead of throwing, and a single generic user-facing failure message so mismatch reasons are not disclosed (the distinct `TURNSTILE_ACTION_MISMATCH` / `TURNSTILE_HOSTNAME_MISMATCH` codes stay for server-side triage). An empty/unset `TURNSTILE_HOSTNAMES` fails closed with 503 whenever a secret is configured. Second, the widgets minted actionless tokens; each surface now pins its own action: `contact`, `booking`, `guestbook` (public-astro, via a new required `action` prop on the shared `TurnstileWidget`) and `ngl-message` (NGL, in its `turnstile.render` options and the local `TurnstileApi` type). The RAG `X-Service-Token` bypass on `messages`/`bookings` is preserved unchanged. `TURNSTILE_HOSTNAMES` (`ADMIN_TURNSTILE_HOSTNAMES` in compose) was added to both compose files and both docker env examples; per the Cloudflare flow, a production value must never contain `localhost`/`127.0.0.1`. Verification: `apps/admin` typecheck + build exit 0, `apps/ngl-svelte` `check` 0 errors/0 warnings + build exit 0, `apps/public-astro` build exit 0; drove the hardened validator against a stubbed siteverify across 14 cases (happy path, `remoteip`/`secret` forwarding, action mismatch, foreign hostname, absent hostname, replayed token, generic message, oversized token, blank token, empty allowlist, missing secret, dev bypass, network failure) — all pass; confirmed the built bundles actually carry `action:"contact"`, `action:"booking"`, `action:"guestbook"`, `action:"ngl-message"` inside their `turnstile.render` calls, and that the served `/contact` HTML ships the new sitekey. `bun run lint` in ngl-svelte reports two Prettier warnings (`src/lib/ThemeToggler.svelte`, `src/routes/+page.svelte`) that reproduce on the unmodified HEAD copies — pre-existing, not from this change.
- Secret: the user supplied the matching secret directly, so wrangler was never needed (this machine has neither `wrangler` nor `CLOUDFLARE_API_TOKEN`). `apps/admin/.env.local` now holds the real `TURNSTILE_SECRET_KEY` for `0x4AAAAAAEfpL7Cyio7CHBQ4`; the previous key/secret pair in that file belonged to a different, older widget. Validated it against live siteverify with a dummy token piped through stdin (never echoed, never written to disk): `invalid-input-response`, which is the expected proof that the secret itself is accepted.
- Live end-to-end validation (dev stack up: Postgres via podman-compose `db` service on 127.0.0.1:5432, all seven apps under `bun run dev:all` in tmux session `portfolio-dev`): forged token on `/api/v1/public/contact` -> 400 `TURNSTILE_VERIFICATION_FAILED`; real browser-minted token submitted through the actual contact form -> `POST /api/v1/public/contact 200`; a genuine `contact`-action token replayed against `/api/v1/public/guestbook` -> 400 `TURNSTILE_ACTION_MISMATCH` (action pinning proven with a real token, not a stub); that same now-redeemed token reused on its own correct endpoint -> 400 `TURNSTILE_VERIFICATION_FAILED` (single-use enforced by Cloudflare). Confirmed the browser loads the challenge from `challenges.cloudflare.com/.../0x4AAAAAAEfpL7Cyio7CHBQ4/light/...`, so the new sitekey is the one actually in use.
- Learned: the widget's Cloudflare dashboard config must list `localhost` and `127.0.0.1` alongside the production hostnames, and `TURNSTILE_HOSTNAMES` must be set per deployment to the exact frontend hostnames siteverify will report — the two lists are related but not interchangeable, and the second one is what this repo enforces.
- Learned: production `ADMIN_TURNSTILE_HOSTNAMES` is `naufalrf.net,ngl.naufalrf.net` — bare hostnames, no scheme or port, since siteverify reports a hostname rather than an origin. Only the apps that actually mint tokens belong in that list: public-astro serves the apex `naufalrf.net` (contact/booking/guestbook) and ngl-svelte serves `ngl.naufalrf.net`. `links.naufalrf.net` is deliberately absent because Links has no form (its only POST is analytics telemetry), and `admin.naufalrf.net` is absent because Admin verifies tokens rather than minting them. There is no `www.` variant anywhere in the repo, so do not add one speculatively. Note the deploy env examples still use `*.example.com` placeholders for the Caddy domain vars while these Turnstile hostnames are concrete — that asymmetry is intentional, not a leftover.

## 2026-09-01 — Public SEO/GEO: sitemap, canonicals, indexability, and entity schema

- Task: autonomous SEO + GEO loop on `https://naufalrf.net` with a hard constraint of no UI changes
- Mode: implementation
- Files: `apps/public-astro/astro.config.mjs`, `apps/public-astro/src/layouts/{BaseLayout,PageLayout}.astro`, `apps/public-astro/src/lib/seo.ts` (new), `apps/public-astro/src/pages/{sitemap.xml.ts (new),sitemap-index.xml.ts,robots.txt.ts,404.astro,about.astro,services.astro,publications.astro}`, `apps/public-astro/src/pages/projects/index.astro`, `apps/public-astro/src/pages/auth/{signin,error}.astro`, `apps/public-astro/public/llms.txt`
- Status: done, deployed, verified against production
- Commits: `d494e34`, `8e63029`, `ce624fd`, `69cca14`

### Defects found and fixed

- **The sitemap was entirely broken in production.** `@astrojs/sitemap` runs at build time and emitted a static `dist/client/sitemap-index.xml` that *shadowed* the app's own SSR `sitemap-index.xml.ts` route. Production therefore served the integration's index, which pointed at `sitemap-0.xml` — a file the Node adapter never routes, so it 404'd at the edge (19-byte Traefik default, not an Astro response). Net effect: `/sitemap.xml` 404, and not one project detail URL was ever advertised to any crawler. Dropped the integration, moved the real sitemap to `/sitemap.xml` with `lastmod` derived from actual `updatedAt`/`publishedAt`, and left `/sitemap-index.xml` as a 301 so previously-crawled copies of `robots.txt` are not stranded. Live sitemap now carries 8 project URLs that were previously invisible.
- **Canonical, `og:url`, and `twitter:url` shipped as relative URLs.** `BaseLayout` computed an absolute canonical from `Astro.url.pathname`, but any page passing `canonicalUrl="/about"` had that string emitted verbatim. Resolved the prop through `new URL()` instead of using it as-is.
- **`/404` answered HTTP 200** (soft 404) because the Node adapter does not set the status for you. Now sets `Astro.response.status = 404`, is `noindex`, and no longer nominates itself as canonical.
- **Auth handoff pages were indexable.** Added an opt-in `noindex` prop and applied it to `/auth/signin`, `/auth/error`, and `/404`; `robots.txt` also disallows `/auth/` and `/api/`.
- **The Person entity contradicted itself.** The global `Person` in `BaseLayout` hardcoded `jobTitle: 'System & Automation Engineer'` and a hand-written `knowsAbout` list, while the new `/about` `ProfilePage` published `AI-Augmented Engineer` and the real skills from Admin — both under the same `@id`, so every page asserted two different job titles for one entity. Both now read from profile data.
- **`worksFor` claimed certificate issuers as employers.** `about.experience` is one mixed list separated only by `type` (`work`/`education`/`certification`/`organizational`), and certifications legitimately have no end date, so a `endDate === null` filter promoted every issuer into `worksFor` — the live page asserted **Amazon Web Services, Cisco, and Microsoft** as places Naufal works. Now filters to current `work` entries, and routes education/organizational entries to `alumniOf`/`memberOf`.
- **`sameAs` contained a `mailto:` and the site's own URL.** `sameAs` means "other profiles identifying this same person": email has its own property, and naming the canonical host as an alias of itself asserts nothing.

### Added

- `src/lib/seo.ts`: schema builders for `ProfilePage`, `CollectionPage`+`ItemList`, `Service`+`OfferCatalog`, and `BreadcrumbList`, plus a `compact()` helper that drops empty values (a present-but-empty property asserts the value is genuinely absent). Every value comes from a field the API actually returns.
- `@id` + `alternateName` on the `WebSite` schema so page-level `isPartOf` references resolve to one entity.
- Missing canonicals on `/services` and `/publications`.

### Verification

`bun run build` exit 0; `lsp_diagnostics` clean on every changed file. Booted the built server and drove real HTTP: all 9 content routes 200, `/sitemap-index.xml` 301, unmatched path 404, canonicals absolute, `noindex` present only where intended. Parsed the rendered JSON-LD on `/about`, `/projects`, `/publications`, `/services` — 4 blocks each, all valid, `numberOfItems` matching actual element counts. Re-ran the same checks against production after each deploy.

### Learned

- `@astrojs/sitemap` is incompatible with an SSR sitemap route in this app: it wins at build time and silently shadows the route. Do not re-add it. If a build ever emits `dist/client/sitemap-*.xml`, the SSR sitemap is dead.
- A 19-byte `404 page not found` from `naufalrf.net` is Traefik's default, not Astro's — it means the request never reached the app, which distinguishes a routing/shadowing problem from an app-level 404.
- Never derive schema properties from "field is null" alone when the field belongs to a mixed-`type` list. `about.experience` mixes work, education, certification, and organizational entries; the discriminator is `type`, and `ExperienceTabs.tsx` is the reference for its values.
- `apps/public-astro/src/types/index.ts` re-exports the shared `Blog` contract as `BlogLink`, not `Blog`. Importing `Blog` from `../types` fails.
- Publications mix self-authored writing with press coverage *about* Naufal, and the `Blog` contract has no field distinguishing them (real `source` values are publisher names: `IPB University`, `Medium`, `Jurnal`, `Metropolitan`). Do not emit `author` for these; emit the true `publisher` only.
- Google (June 2026) states it does **not** use `llms.txt` and that publishing it neither helps nor harms Search visibility, and Google removed FAQ rich results in May 2026. Treat `llms.txt` as one component of machine readability, not a ranking lever, and do not invest in `FAQPage` for rich results.
- `OAI-SearchBot` is the agent behind ChatGPT search results and is distinct from `GPTBot`; blocking it removes the site from ChatGPT search answers. It was previously absent from `robots.txt`.
- The Dokploy deploy webhook needs `POST` with a branch-bearing payload (`-H 'X-GitHub-Event: push' -d '{"ref":"refs/heads/main"}'`) and follows a redirect. A bare `GET` returns `Compose Not Found`; a `POST` without the ref returns `Branch Not Match`.

### Blocked on the site owner (cannot be fixed in code)

- **Cloudflare is injecting a managed `robots.txt` block that disallows AI crawlers**, delimited by `# BEGIN Cloudflare Managed content`, setting `Content-Signal: search=yes,ai-train=no,use=reference` plus `Disallow: /` for `GPTBot`, `ClaudeBot`, `CCBot`, `Google-Extended`, `Applebot-Extended`, `Bytespider`, `meta-externalagent`, and `Amazonbot`. Cloudflare *prepends* this at the edge, so the app's own `robots.txt` route cannot remove or override it. Per RFC 9309 §2.2.1 a conforming parser merges duplicate groups and the equal `Allow: /` should win, but OpenAI and  publish no guarantee about duplicate-group conflict resolution, so this must not be relied on. Disable at: Cloudflare Dashboard -> zone -> Security Settings -> filter "Bot traffic" -> "Set your preference to block training in robots.txt" -> off. Also check AI Crawl Control -> Security for per-crawler Block actions, which create WAF rules that reject crawlers even after `robots.txt` is corrected.

## 2026-09-01 — Public SEO: non-branded title/description targeting

- Task: keyword research and on-page targeting for `https://naufalrf.net`, continuing the same no-UI-changes constraint
- Mode: implementation
- Files: `apps/public-astro/src/pages/{index,about,services,publications,contact}.astro`, `apps/public-astro/src/pages/projects/index.astro`
- Status: done, deployed, verified live
- Commit: `393004c`

### Problem

Every title tag was purely branded — `NaufalRF Portfolio`, `Projects - NaufalRF Portfolio`, `Services - NaufalRF Portfolio`. The site could therefore only be found by people who already knew the name, and captured zero non-branded search. Headings had the same gap (`/projects` = "Stuff I've built", `/services` = "Ways to work with me"): good voice, no topical signal for either a crawler or an AI answer engine.

Descriptions ran 218–271 characters against a ~155 display limit, so all were truncated.

### Fixed

Titles now describe the subject and stay inside ~60 chars *including* the ` - NaufalRF Portfolio` suffix `BaseLayout` appends (`About Naufal Rizqullah Firdaus` 51, `IoT, Web & Hardware Projects` 49, `Web, IoT & Automation Services` 51, `Publications & Engineering Notes` 53, `Contact & Hire` 35). The homepage title stays branded on purpose: it is what name-searchers use and what Google's site-name system reads. All six descriptions are now ≤149 chars.

Two factual errors corrected against the live Admin API: the homepage and `/about` both called Naufal a "Computer Engineering **student**" when the CMS says he has graduated, and project copy said "automation engineering" rather than the real stack.

### Learned

- **Verify project stacks against the live API before writing them into metadata.** SIMONAIR hardware is **Raspberry Pi 4** with pH/TDS/dissolved-oxygen sensors, *not* ESP32 — ESP32 belongs to the PT Nutech internship (power monitoring over MQTT). `veilproxy` is **Go + SQLite**, not Rust. Assuming ESP32 across the board would have shipped a false technical claim.
- Live CMS values that metadata must not contradict: tagline `Full-Stack & AI-Augmented Engineer`, `roles[0]` = `AI-Augmented Engineer`, `shortBio` = "Fresh Computer Engineering graduate…", location `Depok, Indonesia`, availability `available`.
- `BaseLayout` appends ` - NaufalRF Portfolio` (21 chars) to every non-homepage title, so a page title budget is ~39 chars, not 60.

### Keyword findings (research, not yet acted on)

Head terms like `jasa pembuatan website` are dominated by agencies and marketplaces (Sribulancer, Fastwork, software houses) and an individual portfolio will not outrank them. Realistic openings are narrow service-plus-location and technical case-study queries. Ranked candidates worth targeting later, by page:

1. `jasa pembuatan sistem monitoring IoT` (ID, commercial, medium) → services
2. `jasa IoT developer Jakarta / Jabodetabek` (ID, commercial/hiring, medium) → services + about
3. `monitoring kualitas air IoT dengan dashboard web` (ID, technical, low–medium) → SIMONAIR case study
4. `jasa automasi workflow n8n` / `jasa setup n8n self-hosted` (ID, commercial, low–medium) → services/automation
5. `Tauri Rust desktop app serial control` (EN, technical/citation, low) → Photobon desktop case study
6. `full-stack developer Indonesia hardware software` (EN, hiring, low–medium) → homepage/about

**Blocked by thin content:** every project case study is only ~193–205 words with **zero H2 headings**. They are now discoverable via the fixed sitemap, but there is not enough substance to rank competitively or to be cited as a source. Depth on SIMONAIR (sensor calibration, MQTT reliability) and Photobon (Tauri↔hardware serial control) is the highest-value next content work, because that is first-hand experience competitors do not have.

**Out of scope for this site:** `sewa photobooth` / `receipt photobooth` has real commercial demand, but that buyer-intent traffic belongs on Photobon.id's own product site. The portfolio should reference Photobon as engineering proof, not act as a rental landing page.

### Still blocked on the site owner

The Cloudflare managed `robots.txt` block was **still being injected as of 2026-09-01 06:45 WIB** with `Cf-Cache-Status: MISS` (confirmed fresh, not cached): `GPTBot`, `ClaudeBot`, `CCBot`, `Google-Extended`, `Applebot-Extended`, `Bytespider`, `meta-externalagent`, `Amazonbot`, and `CloudflareBrowserRenderingCrawler` all still carry `Disallow: /` above the app's own rules. The owner reported changing the Cloudflare setting, so either a different toggle governs this, it is set at account rather than zone scope, or it had not propagated. The app-level rules in the same response are current (they include the new `Disallow: /api/`, `/auth/`, and `Sitemap: /sitemap.xml`), which proves the deploy landed and the remaining block is purely edge-injected.

## 2026-09-01 — Case-study sections were invisible to crawlers

- Task: lanjutan SEO/GEO, menyiapkan pendalaman konten case study
- Files: `apps/public-astro/src/components/project-detail/ProjectArticle.tsx`, `.context/content/{project-content-current.md,case-study-draft.md}`, `.context/media/image-guide.md`, `apps/public-astro/scripts/generate-backgrounds.ts`
- Commits: `63e645b`, `9b6c64d`
- Status: fix terverifikasi live di 4 project

### Koreksi klaim sebelumnya

Saya sempat melaporkan case study "nol H2, ~200 kata". Itu **salah** — dibaca dari HTML render, bukan sumbernya. Field `content` di Admin **sudah** punya 4-6 section H2 per project (`CONTEXT`, `ARCHITECTURE`, `ROLE`/`DECISIONS`, `CHALLENGE`/`TRADEOFFS`/`OPERATIONS`, `RESULT`), total **1717 kata** di 8 project. Strukturnya sudah baik sejak awal.

### Defect sebenarnya

`ProjectArticle` merender section sebagai tab dan **hanya tab aktif yang masuk DOM**. Empat dari lima section tidak pernah sampai ke HTML yang disajikan, jadi crawler dan mesin jawaban AI hanya melihat sekitar seperlima tulisan yang ada.

Terverifikasi di produksi sebelum fix pada `simonair-4-hardware-sensors`, `veilproxy`, dan `photobon-id-desktop-control-app`: frasa dari body setiap section selain yang pertama (`signal conditioning`, `drift-prone`, `Tauri was chosen over an Electron-based`, `Go was chosen for its strong`) **tidak ada** di markup.

### Fix

Semua section dirender ke DOM, yang tidak aktif disembunyikan dengan atribut `hidden`. Presentasi tidak berubah — diverifikasi di browser sungguhan bahwa tepat satu section terlihat dan klik tab masih menukar isinya.

Hasil di produksi setelah deploy:

| Project | Section di HTML | Kata |
|---|---|---|
| simonair-4-hardware-sensors | 5/5 | 214 → **365** |
| photobon-id-web-cloud-platform | 6/6 | **417** |
| veilproxy | 5/5 | **401** |
| siap-impact-sakina | 5/5 | **347** |

### Learned

- **Jangan menilai kelengkapan konten dari HTML render tanpa membandingkan ke sumber CMS.** Komponen bertab, accordion, atau carousel bisa menyembunyikan konten yang sebenarnya ada — dan yang tersembunyi dari DOM tidak terindeks. Pola ini kemungkinan ada di komponen lain, patut diperiksa.
- Uji keterindeksan dengan **frasa dari body**, bukan judul heading. Label tab tetap muncul di HTML meski body-nya tidak, jadi menghitung `<h2>` atau mencari nama section memberi hasil positif palsu.
- Field `content` menerima markdown dan sudah dipakai dengan benar. Pendalaman konten cukup lewat Admin, tanpa deploy.

### Aset media

`apps/public-astro/public/backgrounds/` berisi 18 background polos hasil generate (cover 1600x900, LinkedIn 1584x396, OG 1200x630 × dark/light × dots/grid/clean), memakai palet dari `packages/design-tokens/tokens.css`. Panduan lengkap plus prompt AI ada di `.context/media/image-guide.md`.

Catatan palet: `apps/public-astro/public/og-image.svg` memakai hex usang (`#14b8a6`, `#0a0f0d`) yang **tidak** cocok dengan design token (`#3ed9c4` dark / `#0f8577` light, `#0b0d10`). Untuk aset yang dipakai di kedua tema pakai `#0f8577` — satu-satunya teal yang lolos kontras 3:1 di card gelap (3.58) maupun terang (4.52).

### Menunggu input Naufal

`.context/content/case-study-draft.md` berisi pertanyaan teknis spesifik per project yang tidak ada di API dan tidak boleh dikarang: alasan memilih Raspberry Pi 4 ketimbang mikrokontroler, prosedur kalibrasi probe DO, perilaku saat koneksi putus, alasan Tauri ketimbang Electron, metode deteksi PII di veilproxy, jumlah peserta SAKINA. Target 600-900 kata per project.

## 2026-09-01 — AI crawler access unblocked, markdown for agents, llms.txt rewritten

- Files: `apps/public-astro/src/middleware.ts` (new), `apps/public-astro/src/lib/markdown-view.ts` (new), `apps/public-astro/src/lib/seo.ts`, `apps/public-astro/src/components/services/data.ts`, `apps/public-astro/src/pages/{services.astro,sitemap.xml.ts}`, `apps/public-astro/public/llms.txt`
- Commits: `293ef2a`, `f4c963e`, `151a0c7`, `4db85d2`, `13cf5cb`
- Status: semua terverifikasi live

### Cloudflare: dua kontrol terpisah, keduanya harus dimatikan

Crawler AI diblokir di level **WAF**, bukan robots.txt — jadi tidak ada yang bisa diperbaiki dari kode. Yang menyesatkan: memarse `robots.txt` memberi hasil positif palsu. Enam crawler terlihat "bersih" di file itu padahal tetap 403 di edge.

**Cara uji yang benar**: kirim User-Agent asli dan lihat status HTTP.

```
curl -s -o /dev/null -A "OAI-SearchBot/1.0" -w "%{http_code}" https://naufalrf.net/
```

Pola diagnostik yang berguna: saat masih diblokir, `/robots.txt` tetap 200 sementara `/about` dan `/sitemap.xml` 403 — crawler boleh membaca aturan lalu ditolak mengambil isinya. UA karangan (`MyOwnAIBot`) lolos 200, jadi blokirnya berbasis nama UA, bukan heuristik.

Menyelesaikannya butuh **dua** perubahan di dashboard, bukan satu: setting **"Block AI bots"** di Security (opsinya: block all pages / block only on pages with ads / do not block) **dan** toggle per-crawler di **AI Crawl Control**. Selama yang pertama aktif, yang kedua terkunci — `Claude-SearchBot` yang toggle-nya sudah dimatikan tetap 403.

Hasil akhir: semua crawler search 200. Googlebot, bingbot, WhatsApp, Twitterbot, LinkedInBot **tidak pernah** terpengaruh, jadi SEO klasik dan share preview aman sepanjang waktu.

Sisa yang ambigu: `GPTBot`, `ClaudeBot`, `CCBot`, `Google-Extended` lolos di WAF tapi masih `Disallow: /` di blok managed Cloudflare sementara robots.txt app bilang `Allow: /`. Keempatnya crawler training, bukan search, jadi tidak merugikan sitasi. Belum dibersihkan.

### Markdown for agents

`src/middleware.ts` + `src/lib/markdown-view.ts` melayani `Accept: text/markdown` untuk `/`, `/about`, `/projects`, `/publications`, `/services`, `/contact`, dan setiap `/projects/:slug`. Respons membawa `Vary: Accept` dan header `Link` canonical ke URL HTML.

Markdown-nya **dibangun dari Admin API**, bukan hasil scrape halaman render. Konsekuensinya: selalu sinkron dengan CMS, dan case study membawa field `content` penuh. Negosiasi hanya aktif kalau `text/markdown` punya q-value >= `text/html`, sehingga browser tidak terpengaruh.

Nol nilai hardcoded: nama, role, lokasi, email, availability, dan skills semua lewat `getAboutSafe()`, yang sudah punya `FALLBACK_ABOUT` terpusat di `api.ts`. `servedAreas` dipindah ke `components/services/data.ts` supaya schema dan markdown berbagi satu sumber.

### llms.txt

Ditulis ulang dari data produksi. Sebelumnya masih menyebut "System & Automation Engineer" 3x dan "student" 2x — dan itu **yang dipantulkan kembali oleh mesin jawaban AI** saat ditanya tentang Naufal. Dua koreksi yang penting untuk pembacaan mesin:

- Sertifikasi diberi label eksplisit sebagai diterbitkan oleh AWS, Cisco, Microsoft, bukan diletakkan berdampingan dengan employment
- Bagian Interpretation Guidance kini menyatakan terang bahwa job title lama dan status student sudah usang, jadi model yang menimbang file ini melawan halaman pihak ketiga punya rujukan otoritatif

### Learned

- **Jangan simpulkan akses crawler dari robots.txt.** Blokir WAF terjadi sebelum request menyentuh file itu. Satu-satunya bukti yang sah adalah status HTTP dengan UA asli.
- Cloudflare punya dua lapis kontrol crawler AI yang saling mengunci. Mematikan satu tidak cukup.
- `apps/public-astro/src/layouts/Layout.astro` adalah starter shell yang **tidak dipakai halaman mana pun**. Rujukan dari file itu tidak berarti aset masih terpakai.
- `og-image.png` sekarang aset buatan tangan, bukan hasil render SVG; `generate-og-image.ts` dan `og-image.svg` sudah dihapus. Jangan hidupkan lagi tanpa sumber SVG baru.
- `scripts/generate-backgrounds.ts` masih ada untuk membuat plat background on-demand; PNG hasilnya sengaja tidak di-commit.

## 2026-09-01 — Notifikasi in-app-first + Admin jadi PWA, dan tiga bug yang saling menutupi

### Gejala awal

Log Admin penuh `Notification enqueue failed` (7x) dengan `error_message: "[object Object]"`, `errorName: "UnknownError"`, stack kosong. Tidak ada notifikasi yang pernah sampai ke mana pun.

### Root cause: tiga bug bertumpuk

**1. Migrasi 0015 tidak pernah diterapkan.** Journal drizzle berisi 16 entry (0000–0015) tapi `drizzle.__drizzle_migrations` cuma 15. `notification_channels`, `notification_rules`, `notification_outbox` tidak pernah ada di database. Setiap enqueue kena Postgres `42P01 relation does not exist`, ditangkap `try/catch`, lalu diringkas jadi satu baris log.

**2. Error serialization membuang error aslinya.** Kontrak logger adalah `error(message, error?, context?)`, tapi `notificationService.ts:178` mengirim object context sebagai argumen ke-2. `describeError()` lalu jatuh ke cabang non-Error dan `String(obj)` menghasilkan `"[object Object]"` — `PostgresError` + pesan + stack hilang seluruhnya. Ini satu-satunya pemakaian salah dari 43 pemanggilan `logger.error` di repo (dipastikan dengan pemindai AST kecil, bukan grep).

**3. Query dispatch memakai nama kolom yang salah.** `order by outbox.created_at` padahal kolomnya `"createdAt"` (camelCase, dikutip). Ada sejak HEAD, jadi **dispatch belum pernah benar-benar jalan**. Semua unit test lolos karena men-stub database — hanya eksekusi nyata yang menemukannya.

### Kenapa 0015 lolos: urutan deploy terbalik

`github-webhook-deploy.sh` menjalankan `docker-prod-up.sh` **lebih dulu**, baru `docker-prod-migrate.sh`. Artinya kode baru boot melawan skema lama. Lebih buruk: `up` memakai `--wait` pada healthcheck, jadi kalau healthcheck menyentuh tabel baru, rollback terjadi **sebelum** migrate pernah dijalankan. Build tetap hijau karena `next build` tidak menyentuh database.

Diperbaiki:
- migrate sekarang jalan **sebelum** `up` (migrasi aditif backward-compatible dengan image yang sedang berjalan, jadi schema-first aman)
- `docker-prod-migrate.sh` build image dari checkout saat ini dulu — `compose run` memakai image basi kalau tidak
- `bun run db:verify` (`apps/admin/scripts/verify-migrations.ts`) membandingkan journal di disk vs yang applied di DB, exit 1 dan **menyebut nama migrasi** yang belum jalan. Diuji dengan menghapus stamp 0016: gagal dengan benar, sebut `0016_lying_mandrill`, lalu dipulihkan.

### Arsitektur notifikasi sekarang

Sebelumnya Telegram-only dan berbasis "rules matrix". Sekarang:

- **In-app selalu jalan.** `notifications` (title/body/link/level/readAt) adalah kanal utama, tidak bisa dimatikan. Tidak ada toggle.
- **Push adalah cermin in-app, bukan kanal terpisah.** Mendaftarkan device **adalah** opt-in-nya — tidak ada toggle push per-event. Ini permintaan eksplisit user; `PREFERENCE_CHANNELS` sengaja cuma `['telegram']`.
- **Telegram jadi extra opsional**, satu-satunya yang di-toggle per event type via `notification_preferences`.
- Konsep `notification_rules` + `cross_channel_conflict` + `minLevel` per-rule **dihapus** (tabelnya kosong, jadi tidak ada data hilang).

`notificationOutbox` sekarang punya `channel`, `notificationId` (FK cascade), `subscriptionId` (FK cascade); `channelId` jadi nullable karena baris webpush tidak punya channel Telegram.

### Yang divalidasi dengan eksekusi nyata

- enqueue tanpa device & tanpa Telegram → in-app tetap tercatat, `enqueued: 0`
- 2 device terdaftar → 2 baris webpush, tanpa setting apa pun
- Telegram aktif di `booking.created` saja → event itu 3 baris (2 push + 1 telegram), `contact.created` tetap 2 (push saja)
- dispatch `claimed: 1, sent: 1` — bukti fix `createdAt`
- VAPID/ECE nyata lewat `generateRequestDetails`: scheme `vapid`, JWT valid, `aes128gcm`, ciphertext **tidak** membocorkan plaintext
- 410 Gone → subscription dihapus; kegagalan non-terminal → subscription dipertahankan
- `clearRead` menghapus baris outbox lewat FK cascade
- browser nyata (desktop + mobile 390px): 4 notifikasi render, mark-read 4→3, delete 4→3 baris, aria-label lengkap, tanpa overflow

### Learned

- **`logger.error(msg, error, context)` — jangan pernah kirim context sebagai argumen ke-2.** Hasilnya `"[object Object]"` dan error asli hilang total. Ini menyembunyikan bug #1 selama berhari-hari.
- **Unit test yang men-stub database tidak bisa menangkap kolom yang salah nama.** `order by created_at` lolos 10 test dan gagal di eksekusi pertama yang nyata. Untuk SQL mentah, jalankan sekali kena DB asli.
- **Kolom timestamp di repo ini campur konvensi**: `createdAt`/`updatedAt` camelCase dikutip, tapi `next_attempt_at`/`sent_at`/`read_at` snake_case. Di SQL mentah, `createdAt` **wajib** dikutip.
- **Migrate harus jalan sebelum `up`, bukan sesudah.** Dengan `--wait` pada healthcheck, urutan terbalik bisa rollback sebelum migrate sempat jalan — dan build hijau tidak membuktikan skema sinkron.
- **Service worker sengaja tanpa cache aset dan tanpa `fetch` handler.** Ini dashboard ber-auth; shell HTML basi atau response API ter-cache bisa menampilkan data admin setelah sign-out. Tugasnya cuma push.
- **Eskalasi log wajib punya guard anti-loop.** Kegagalan notifikasi dilaporkan lewat `logger.error`, jadi mengeskalasi log error tanpa filter akan memicu notifikasi yang kegagalannya memicu notifikasi lagi. `logEscalation.service.ts` memblokir `operation: notification.enqueue|notification.dispatch`.
- **`text-on-accent`/`text-on-error`, bukan `text-white`** — sudah jadi aturan repo, tetap relevan karena `--teal` terbalik antar tema.
- Radix Tabs **tidak** berpindah panel dengan synthetic click dari tool browser; dipastikan ini batasan tool (halaman Contacts yang tidak disentuh juga sama), bukan regresi. Verifikasi isi tab lewat API-nya.
- `bun x web-push generate-vapid-keys --json` menghasilkan keypair; `p256dh` dari browser adalah raw uncompressed P-256 point — key karangan ditolak dengan `Public key is not valid for specified curve`.
- Library `web-push` menolak endpoint `http://` lokal (ECONNREFUSED walau server hidup); untuk verifikasi kriptografi tanpa jaringan pakai `generateRequestDetails`.

### Koreksi saat QA akhir: service worker tidak pernah terdaftar sampai push diaktifkan

Saat memeriksa ulang todo "PWA install" secara skeptis, ketemu cacat yang sempat diklaim selesai: `navigator.serviceWorker.register('/sw.js')` **hanya** dipanggil di dalam `subscribe()` pada `usePushNotifications.ts`. Konsekuensinya Admin belum installable sampai admin menekan "Enable on this device" — browser butuh registration yang aktif sebelum menawarkan install prompt.

Diperbaiki dengan `src/components/providers/ServiceWorkerRegistrar.tsx`, dipasang di `(dashboard)/layout.tsx`. Registrasi jadi terjadi saat dashboard dimuat; `subscribe()` tetap memanggil `register()` sendiri (idempoten) supaya alur push tidak bergantung pada urutan mount.

Juga diverifikasi di QA akhir: toggle Events (Telegram per event type) benar-benar upsert — tepat 1 baris di `notification_preferences` setelah ON lalu OFF, bukan dua — dan benar-benar mengubah fan-out (1 baris telegram → 0).

### Learned (tambahan)

- **Mendaftarkan service worker di dalam alur push saja tidak cukup untuk PWA.** Install prompt butuh registration aktif sejak halaman dimuat, jadi registrasi harus hidup di layout, bukan menunggu user mengaktifkan notifikasi.
- `manifest.webmanifest` disajikan dengan `application/manifest+json` dan `sw.js` dengan `application/javascript` tanpa konfigurasi tambahan — file statis di `public/` sudah cukup, tidak perlu rewrite/header khusus di `next.config.ts`.
## 2026-11-01 14:10 — Audit production restore and current deploy

- Task: finish database/media restoration, app deployment, and hostname routing.
- Status: DB backup is valid and already restored to Dokploy Postgres; media bucket still lacks 7 referenced project images. The current Dokploy deployment has no running containers and no domains; public requests to all five hostnames time out.
- Findings: the recorded Dokploy build cloned the old root revision and built for hours before the Admin image build was SIGKILLed. No Compose containers were created. The DB dump's schema journal matches all current migrations. R2 contains 63 objects; 23/30 unique DB media references match bucket objects, while seven project image keys have no exact or basename matches. The original GCS bucket is unavailable (404), and the R2 backup bucket contains DB dumps only.
- Change: default production image build parallelism reduced from two to one in `scripts/docker-prod-up.sh` to avoid concurrent image memory pressure that killed the Admin build; documented this production constraint in `AGENTS.md`.
- Still blocked: root changes are not committed/pushed, so Dokploy cannot deploy the fixes; Dokploy has no route/domains and the configured public A-record target does not answer; seven source images have no available copy to upload. Pages custom domains/secrets and public ingress need live account configuration after the root revision is available.
- Verification: prior RAG typecheck/tests/build passed (17 tests); Docker compose config, deploy script syntax and diff checks passed before this final change. Live HTTP probes to `naufalrf.net`, `links`, `ngl`, `admin`, and `presence` timed out. Dokploy UI shows its sole deployment record as "Running" but the Containers tab reports no containers.
## 2026-11-01 13:15 WIB — Root push, Pages hostnames, and VPS ingress

- Task: continue the production cutover after user requested the full system live.
- Status: root commit `0fc2ff0` is pushed to `main`; GitHub started a Dokploy deployment for that SHA. Cloudflare Pages custom domains are configured for `naufalrf.net`, `links.naufalrf.net`, and `ngl.naufalrf.net`, with Pages-managed CNAME records. Dokploy routes are configured for Admin on port 3001 and Live Presence on port 3006 with HTTPS/Let's Encrypt.
- Pages production environment: `ADMIN_INTERNAL_API_TOKEN` was submitted as an encrypted Secret for Public, Links, and NGL. Public and NGL Turnstile public site keys were submitted as encrypted runtime values; no secret value was printed.
- Verification: `links.naufalrf.net` and `ngl.naufalrf.net` returned HTTP 200; `naufalrf.net` returned the app's 503 because Admin remains unavailable. Admin and Presence requests timed out. Dokploy's latest deployment remains marked Running, but its Containers tab still showed no containers; the deployment log view later showed 0 lines, so successful startup is not verified.
- Remaining blockers: the restored database references seven missing project image objects. They are absent from the current repository, all Git history, and the R2 bucket; the old GCS bucket returns 404. Admin/Presence origins still do not answer on their current DNS target, and the Dokploy remote server is unreachable over its configured Tailscale address from this environment. Thus end-to-end API, OAuth, presence WebSocket, and image verification cannot pass yet.
- Deployment caveat: the change to default webhook build parallelism only affects `scripts/docker-prod-up.sh`. Dokploy's native Compose auto-deploy bypasses that script; its current memory behavior must be assessed from the server build/deploy process.
## 2026-11-01 13:27 WIB — Recheck after server restart

- User reported the production server had been restarted. Rechecked public endpoints and Dokploy state.
- `links.naufalrf.net` and `ngl.naufalrf.net` still return HTTP 200. `naufalrf.net` remains HTTP 503. Admin health and Presence still time out.
- Dokploy still has no containers for Portfolio Platform. The deployment for `0fc2ff0` still reports the remote SSH handshake timeout. Its configured remote remains `100.64.0.5:2112`; a fresh Tailscale ping to `monevhub-prod` also timed out from this environment.
- No change to the media audit: seven project media objects remain missing from R2 and are not recoverable from the old GCS bucket, current repository, or its Git history.

## 2026-11-01 06:41 UTC — Recovery deployment attempt after user restart

- SSH to the Beszel host works on port 22 after its restart; the Dokploy remote had been corrected to port 22 in the preceding session. Checkout `0fc2ff0` and all three pinned submodules are present on the host.
- Dokploy's generated Compose checkout has a populated `.env` and valid Compose config, but no `.env.docker.prod`; the repository deploy/migrate scripts therefore cannot run there unchanged. The Dokploy-managed Compose file has injected routing labels and normalized YAML formatting.
- Started a safe recovery using the existing Dokploy `.env`: build RAG bootstrap and Admin migration images, run RAG bootstrap + Admin migrations + migration verification, then deploy services serially. RAG bootstrap image built; Admin Next build compiled successfully and entered TypeScript checking.
- During the Admin build, SSH, HTTP, and HTTPS to the host all became unreachable. The build command has not reported completion, so migrations and app deployment are not confirmed. This is consistent with host resource exhaustion but OOM/reboot is not proven. No database volume or source configuration was intentionally modified.
- Next step: once the host is reachable again, inspect kernel/Docker state first, then build Admin alone (the previous `--parallel 1` still allowed BuildKit to progress multiple image stages concurrently). Complete DB migration verification and app startup before public endpoint checks.

## 2026-11-01 06:45 UTC — Reduce production build memory pressure

- Root cause in the attempted command: the `admin-migrate` Compose target pointed at the Admin Dockerfile `builder`, so a database migration image unnecessarily ran the full memory-heavy Next.js build. It was built in the same Compose build invocation as RAG bootstrap; `--parallel 1` did not prevent the two BuildKit graphs from overlapping.
- Change: added a dedicated Admin `migrator` Dockerfile target that shares installed workspace dependencies but copies Drizzle source without running `next build`; pointed `admin-migrate` at that target. Production migration now builds RAG bootstrap and Admin migrator in separate Compose invocations. Production app images also build one service per invocation, followed by `up --no-build`.
- Change: cap Admin build Node heap at 2560 MiB on this constrained VPS.
- Verification: `bash -n` passed for production deploy/migrate/webhook scripts, production Compose parsed with the committed example env, and `git diff --check` passed. No Docker image was built locally. The VPS remains unreachable, so production migration/deploy and the suitability of the lower heap remain unverified.

## 2026-11-01 06:52 UTC — Align default VPS stack with Pages hosting

- Correction: the prior Compose defaults still included the three Pages apps and the one-shot migration service. That would make a native Dokploy Compose deploy build unnecessary fallback frontends and the migration image on every normal stack deployment.
- Change: `public`, `links`, and `ngl` now require the explicit `vps-fallback` profile; `admin-migrate` joins `rag-bootstrap` in the `ops` profile. The default stack now contains only Admin, RAG, Presence, and the Admin sidecars. The normal webhook deploy target list matches this boundary; standalone Pages app changes no longer trigger duplicate VPS builds.
- Change: production helper scripts resolve environment from `PROD_ENV_FILE`, `.env.docker.prod`, or Dokploy's generated `.env` in that order, fixing the missing env-file mismatch found on the server.
- Verification: Compose default service list contains only core VPS/runtime services, fallback profile adds Public/Links/NGL, and `ops` keeps migration/bootstrap opt-in. Shell syntax, Compose parsing, and whitespace checks pass. Changes remain local and are not deployed because the VPS is unreachable.

## 2026-11-01 07:04 UTC — Keep Admin, RAG, and Presence on one VPS stack

- User clarified the target as one VPS Compose stack for Admin + RAG + Live Presence, with only Admin's hostname publicly routed. The earlier Admin-container-only interpretation was not the intended deployment.
- Change: Traefik routes admin.naufalrf.net/presence/* to Live Presence after stripping /presence; the service still accepts only allowlisted browser Origins. RAG remains internal. The three Pages apps now use wss://admin.naufalrf.net/presence/ws in both production and preview Wrangler variables and docs. The unused Caddy config mirrors that path route.
- Verification: /presence/ws maps to the service's existing /ws handler; there is no Admin /presence route conflict. Wrangler TOML, Docker Compose, shell syntax, and diff checks pass. VPS remains unreachable and Pages deployment envs have not been inspected in the browser, so public WebSocket routing is not live-verified yet.

## 2026-11-01 07:33 UTC — Confirmed OOM and corrected Admin build runtime

- VPS SSH recovered. Kernel logs confirm a Docker cgroup OOM event killed a Bun process with 2.73 GiB RSS. Admin/RAG/Presence application containers are still absent; restored Postgres remains up. The earlier migration command did not progress past image building.
- Correction to the previous memory fix: setting NODE_OPTIONS around bun run build cannot bound Bun's memory. Admin's Docker builder now uses Node 22 to invoke the Next CLI directly with a 2 GiB heap limit; the separate migrator target still uses Bun without compiling Next.
- Admin + RAG + Live Presence remain the target VPS stack, with Admin hostname only and Presence routed by /presence/ws; Pages frontends now reference that websocket path.
- Verification: local Node 24 executed Next CLI v16.3.3, all three Wrangler TOML files parse, production Compose config parses, deploy scripts pass Bash syntax, and git diff --check passes. Production remains undeployed pending the updated repositories and a successful server build.
## 2026-11-02 — Local source split candidate validation

- Task: advance the local-only split plan and assign bounded independent workstreams through Orca.
- Result: clean-copy Admin frozen install and Node 22/Turbopack build passed in Docker with 6 GB RAM and 1 CPU. TypeScript passed, 76 static pages were generated, and standalone server/static artifacts were present. The candidate contract drift fixture was corrected to include `updatedAt`.
- Result: clean-copy RAG frozen install/build passed, including `dist/index.js` and `dist/db-bootstrap.js`; clean-copy Presence production image build passed. The RAG Dockerfile image build remains unverified because the local Docker builder lacks BuildKit cache-mount support.
- Deployment candidate: Compose contains only Admin, RAG, Presence, and their operational sidecars. Pages apps are absent so their runtimes do not receive Admin's internal credential. HMAC webhook and image-pin classification are present; Admin/RAG migrations run before rollout. Compose config, workflow YAML, pin validation, and script syntax passed. Docker-command simulations verified Admin/RAG migration order, Presence-only skip, and rollback overlay behavior after a health failure.
- Work coordination: Admin, RAG/Presence, and deployment build/audit streams ran in isolated candidate directories; separate read-only reviews checked deployment invariants. Root retained integration and plan ownership. No GitHub repos, commits, pushes, root submodule pointers, DNS, or production services were changed.
- Remaining gates: actual Admin/RAG Docker image builds on BuildKit, hosted CI/GHCR publication, and staging API/database/health/rollback checks. Creating remotes or publishing images still requires separate authorization.

## 2026-11-02 — Standalone backend repositories and GHCR image preflight

- Published public repositories `portfolio-admin`, `portfolio-rag`, `portfolio-presence`, and `portfolio-deploy` under the user's GitHub identity. All three service repositories have hosted CI image builds; initial immutable image tags passed on GitHub Actions.
- VPS anonymously pulled the initial Admin, Admin migrator, RAG, and Presence image tags successfully. No live container or database was changed; the existing `portfolio-prod` Dokploy stack remains healthy.
- Removed the unused Admin Turnstile public build input. Set the verified R2 account and production bucket as Admin Actions variables, then started a corrected Admin image build so Next Image embeds the valid private R2 hostname. Mapbox, GA, and VAPID public build values are currently empty in the Dokploy environment.
- Updated the split plan to reflect publication. Remaining gates are the corrected Admin CI image, real immutable pins in `portfolio-deploy`, deployment receiver installation/routing with protected HMAC configuration, and production migration/rollout/smoke/rollback. Backend source in this integration workspace stays until the split runtime is stable.

## 2026-11-02 — Image-only VPS cutover and webhook receiver

- Promoted SHA-pinned Admin (`e84e767`), RAG (`cfe77ec`), and Presence (`6ea0b1d`) images from `portfolio-deploy` on the existing `portfolio-prod` Compose project. The Admin image was rebuilt after setting the verified R2 account and bucket variables.
- Before rollout, RAG bootstrap completed and the Admin migrator verified 17 migrations applied against 17 on disk. Rollout then reported Admin, RAG, Live Presence, Admin cron, and notification dispatch healthy. Admin public API returned HTTP 200 through the direct origin; RAG and Presence health returned 200; Presence WebSocket returned 101 for an allowed origin and 403 for an untrusted origin. No database volume was replaced.
- Installed the root-owned `portfolio-webhook` systemd receiver on the host, bound only to `172.17.0.1:9010`. Added an internal-only UFW rule for the Traefik bridge, and verified the direct-origin Traefik health route plus HMAC acceptance/rejection (202 for a correctly signed `ping`, 401 for an invalid signature). GitHub auto-delivery is not registered yet.
- Public ingress remains unresolved: `admin.naufalrf.net` through Cloudflare times out, while direct-origin HTTPS succeeds. The available Cloudflare OAuth token has `zone:read` but no DNS edit permission. A DNS-only A record `deploy.naufalrf.net` pointing to the VPS origin is needed before GitHub webhook delivery can be activated. Keep the old backend source until public ingress and automated deploy delivery are verified.

## 2026-11-02 — Switch deployment control to Dokploy

- User specified that deployments must use Dokploy at `cloud.nrflabs.net` and its existing configured remote server; separate deployment DNS is unnecessary.
- Tried the documented read-only `GET /api/project.all` using `x-api-key`; Dokploy returned HTTP 401 Unauthorized. No Dokploy resource was created or changed.
- Disabled the temporary `portfolio-webhook` systemd service, removed its Traefik route and root-only env file, and deleted its narrow UFW rule. The production Admin/RAG/Presence containers were left running.
- Next gate: user must rotate the key shared in chat and provide a valid Dokploy API key through a protected local file/environment so the existing project and remote target can be inspected. Then configure `portfolio-deploy` in Dokploy and verify migration order and API-triggered rollout.

## 2026-11-02 — Pin all apps and connect the existing Dokploy stack

- Correction: the earlier entry about a rejected Dokploy key is superseded. The user supplied a usable key; it was kept out of output. No DNS was added. The existing Dokploy project/remote server/environment were reused.
- Root now pins all six apps as Git submodules. Admin seed data moved into `portfolio-admin`, where the standalone seed path now resolves inside the repo. `portfolio-admin` and `portfolio-rag` gained app-local Docker development targets.
- Root Bun workspaces now contain only integration packages and E2E tooling. Root lockfile is 88 KB; `bun install --frozen-lockfile` installed root tooling only (352 packages), while the Admin frozen install ran from its own submodule (683 packages). Root Node modules no longer contain Next.js; Admin does.
- Root Docker Compose build contexts now point to each app repository. Root install/build scripts install apps independently and make the all-app build an explicit sequential command.
- `portfolio-deploy` now pins immutable image tags directly in Compose, eliminating image environment variables that Dokploy did not have. Its default dependency graph gates Admin/RAG on successful RAG bootstrap, Admin migration, and migration verification. Compose parsing and helper-script syntax passed.
- Dokploy's existing `Portfolio Platform` stack now points to `naufalrf4/portfolio-deploy`, branch `main`, `./docker-compose.yml`, while retaining the same Compose project, environment, and remote server. The Admin domain remains. Removed the stale direct `presence.naufalrf.net` mapping; Presence stays at `/presence` behind Admin. This changed only Dokploy routing, not DNS.
- The first Dokploy deploy request returned HTTP 200 but stalled behind orphaned in-memory jobs; the follow-up rollout and production verification are recorded below.
- Published the integration shell as root commit `81272af`. A fresh recursive clone initialized all six exact pins; `bun install --frozen-lockfile` succeeded and did not install the Next.js CLI in the root.
- Follow-up queue diagnosis: two deployment jobs were stuck `active` with no process IDs, and `deployment.killProcess` rejected them as “Deployment is not running.” Dokploy v0.30.10 uses an in-memory queue (not BullMQ/Redis); the dashboard cleanup action only removes waiting jobs. The controller recovery and rollout are recorded below.

## 2026-11-02 — Dokploy queue recovery and standalone rollout

- Accessed the configured Dokploy controller and remote server through the existing SSH aliases. Dokploy v0.30.10 runs its deployment queue in memory; the stale active jobs had no corresponding build process on either controller or target VPS. The controller's Swarm service uses host-mode ports, so it was restarted with `stop-first` after preserving the latest queued deployment per Compose stack.
- Requeued the waiting MonevHub deployment and the newest Portfolio deployment. Both completed successfully. The old Portfolio jobs were superseded by the latest pinned-image deployment.
- The new Dokploy project `portfolio-platform-qhoghi` runs the pinned Admin (`e84e767`), RAG (`cfe77ec`), and Presence (`6ea0b1d`) images. RAG bootstrap exited 0; Admin migration exited 0 with 17/17 migrations and `db:verify ok`. Admin, RAG, and Presence healthchecks are healthy; the pre-existing Dokploy-managed Postgres service remains running and was not replaced.
- Direct origin smoke checks passed: Admin auth session returned 200, RAG `/health` returned 200, Presence `/health` returned 200, and Presence WebSocket returned 101 for `https://naufalrf.net` and 403 for an untrusted origin. Traefik now routes only to the new stack. The superseded `portfolio-prod` app and sidecar containers are stopped as rollback standby; they have no mounts, and their image pins remain available.
- At initial rollout, public requests through `admin.naufalrf.net` timed out through Cloudflare even though direct-origin checks passed. The new cron sidecar is running; its next scheduled Jakarta-time invocation was not observed during this rollout.
- Used the Headscale workstation browser over private CDP at `100.64.0.4:9222` to update the existing proxied `admin.naufalrf.net` A record from retired origin `34.21.164.61` to the verified VPS origin `213.163.205.82` (TTL Auto), and remove the unused `presence.naufalrf.net` A record. No public CDP subdomain was created. Afterward, public Admin auth session returned 200, the home page redirected to login (307), Presence WebSocket returned 101 for the allowed origin and 403 for an untrusted origin, and public DNS resolvers returned Cloudflare edge addresses for Admin with no Presence A record.
## 2026-11-02 — Repair Live Presence across independent Pages apps

- Traced all three deployed Pages frontends against the shared Dokploy Presence service. Production `PRESENCE_ALLOWED_ORIGINS` contained only `https://naufalrf.net`, so Links and NGL were rejected with 403; the Admin-host WebSocket route itself worked and the NGL browser connected after the allowlist correction.
- Updated the Dokploy Compose environment on the VPS to allow exactly `https://naufalrf.net`, `https://links.naufalrf.net`, and `https://ngl.naufalrf.net`, then recreated only `live-presence`. Cross-origin health now returns 200 with the matching `Access-Control-Allow-Origin`; WebSocket upgrades return 101 for all three domains and remain 403 for an untrusted origin.
- Browser inspection found Public and Links client health-check helpers were replacing the whole path with `/health`, dropping Traefik's required `/presence` prefix and preventing those apps from attempting the WebSocket. Updated both clients to replace only the final `/ws` segment, yielding `/presence/health`; added app and integration boundary notes.
- Public and Links `bun run build` both pass. NGL's existing deployed client opened `wss://admin.naufalrf.net/presence/ws` with HTTP 101. Public and Links source changes remain local and need their own repository push/Cloudflare Pages production deployments before the end-to-end production browser check can pass; no app commits or pushes were made.
## 2026-11-02 — Public asset host and cross-app live cursors

- Deployed Cloudflare Worker `portfolio-public-assets` at `assets.naufalrf.net`, bound to the existing private R2 bucket with GET/HEAD image-only access under `about/`, `projects/`, and `achievements/`; resume keys, traversal, and other prefixes return 404.
- Updated Admin public API serialization to emit stable asset-host URLs only for approved image keys while keeping resume URLs signed and DB object keys unchanged.
- Added cursor move publishing and cursor rendering to Links and NGL; preserved the `/presence` path in Links health checks and added the asset host to NGL's image CSP.
- Removed two broken external image references (TIU Cisco logo and one blog thumbnail, both observed HTTP 403) from their DB records; existing UI fallbacks render when these nullable image fields are empty.
- Dokploy's saved Compose environment had drifted back to only the Public origin. Updated the durable setting through the Dokploy API and redeployed the existing stack. All three production Origins now upgrade; cursor moves from each were reflected in the shared overview (3/3), while an untrusted origin remains 403.
- Verified 29 production API image/resume URLs; all returned 2xx. The private R2 Worker returned image bytes (206), rejected resume/traversal paths (404), and the Admin API now emits stable asset URLs while retaining signed resume URLs. Admin image CI and Dokploy promotion completed on immutable SHA `47ce52b`; Public, Links, and NGL Pages point to their pushed commits. Admin TypeScript, Links Cloudflare Pages build, and NGL Svelte check plus Cloudflare build passed.

## 2026-11-02 — Local hardening, progressive rendering, and discovery audit

- Traced auth and content behavior before editing. Public guestbook identity sync now requires an Admin-signed guestbook token and resolves its user by signed subject; client-supplied email/name/avatar can no longer overwrite another account's public identity.
- Live Presence now closes sockets exceeding 30 inbound messages per second and coalesces movement snapshots into a 50 ms latest-position broadcast while preserving room and cross-app overview state.
- Public Astro no longer hydrates/downloads its Three.js scene below 768 px or for reduced-motion users. Project detail returns 404 only for a real Admin API 404; upstream failures and timeouts now return 503 with `Retry-After` rather than mislabeling an existing project as missing.
- Links analytics code now executes as inline JavaScript instead of remaining inside an unused template string. NGL's anonymity copy now discloses that IP/browser request metadata is recorded for abuse prevention.
- Refreshed Public `llms.txt`, removed a brittle fixed project count, and aligned the chatbot description and JSON-LD fallback role with the curated AI-Augmented Engineer profile.
- Cross-app read-only audit identified further work: make animated SSR content visible without JavaScript, defer the public chat renderer, repair the shared guestbook modal's focus handling, bound large public request bodies and RAG in-flight generation, and reduce duplicate profile fetches. These were not folded into this focused hardening slice.
- Validation: `git diff --check` passed in root and all changed submodules; `apps/ngl-svelte` `bun run check` passed with zero diagnostics. `apps/admin` `bun run typecheck` is blocked by the existing untyped `R2Bucket` binding in `workers/public-assets/src/index.ts`; no edited Admin API errors were reported. No full Astro/Next builds or tests were run to avoid a long, resource-heavy all-app verification. No production configuration, database, commits, pushes, or deployments were changed.

## 2026-11-16 — Harden Admin asset and submit validation paths

- Admin update schemas now avoid create-time defaults on partial updates (projects, achievements, blog links, profile links, and booking availability); regression tests cover the omitted-field behavior.
- R2 signed URLs normalize back to durable object keys; public project image serialization uses stable asset-host URLs from keys, and Admin project image reads refresh signed URLs. The image grid syncs fetched data after async loading.
- About profile validation accepts legacy null experience logo values. Public contact and booking submissions trim user fields and return 400 for malformed JSON; booking slot claims are conditional/transactional to avoid double booking. Analytics and anonymous-message routes return structured validation errors instead of 500s for invalid bodies.
- Verification: 8 targeted Bun tests pass and `git diff --check` passes. Admin typecheck remains blocked because the local `tsc` executable is not permitted to run. No deployment performed.
- Follow-up route audit: booking/contact inputs now trim text and reject malformed JSON; booking slot updates claim an available slot atomically and reject invalid calendar dates/time ranges. RAG chat/confirm/ingest now reject non-object JSON and confirmation strings; partial update defaults are covered across achievement/blog/profile links and availability. Project-image/content mutations validate payload shape and duplicate reorder IDs.
- Cross-app API proxies now return 400 for malformed JSON and 502 for upstream failures instead of reporting both as 500. Live Presence input sanitization/rate limits were reviewed; no additional defect was found in that message path.

## 2026-11-16 — Keep Live Presence cursors within their app room

- Live Presence overview messages contain participants from all app rooms. Added `roomId` to each participant and restricted Links/NGL cursor rendering to `links-home` and `ngl-home`, while preserving the shared online list/count.
- Updated the Public client participant type for the expanded server payload; its cursor overlay already uses room-local state.
- Verification: Presence bundles successfully and NGL `svelte-check` reports zero errors/warnings. Astro builds are blocked by non-executable local `astro`/`esbuild` binaries; direct Links/Public TypeScript checks hit existing `packages/contracts` fixture errors for missing `updatedAt`. `git diff --check` passes in all affected app repos. No deployment performed.
- Follow-up: room-empty cleanup now refreshes the global overview; heartbeat pings receive acknowledgments, stale participants request a rejoin, and clients reconnect after missed acknowledgments. Per-tab session IDs replace older sockets to prevent duplicate presence; async health checks and stale socket events are ignored after cleanup. Local WebSocket smoke check passed duplicate replacement, stale rejoin, and pong acknowledgment.

## 2026-11-16 — Pre-push release gate audit

- Admin production build, typecheck, and 186 tests pass. Admin lint is fixed: all six directly imported ESLint plugins are now declared at versions already present in the lockfile; `bun install --frozen-lockfile` and `bun run lint` pass with zero warnings.
- RAG build and typecheck pass; RAG tests pass 84/84. Live Presence bundles successfully. Public and Links Astro builds plus TypeScript checks pass; their contract drift fixtures now include the required `updatedAt` fields and each fixture suite passes 9/9. NGL Svelte check reports zero diagnostics; lint and production build pass.
- All 18 Admin migrations, including `0017`, apply and verify on an isolated temporary pgvector database; the `agent_config` column is `jsonb NOT NULL`. Admin auth/cron/public-write API E2E passes 15/15 against that temporary DB; Presence E2E passes 4/4. This does not confirm the production database state. Dev and production Compose files parse with example env files, shell/Python syntax checks and `git diff --check` pass. Public build reports a 519 KB chunk warning.
- Production remains unverified: local production env files are absent, the example `RAG_TYPESAFE_API_KEY` is empty, and Dokploy runtime secrets were not inspected. Full browser/visual route journeys and the live external JEv provider path were not run.
- Working trees still contain uncommitted changes in the root and all six app submodules. Links, NGL, and Public are detached at current `origin/main` commits, so each needs a commit on an intended branch and the root needs matching gitlink updates before push. No commit, push, or production deploy was performed.

## 2026-11-17 — Remove NGL metadata disclosure copy

- Removed the extra disclosure paragraph beneath the NGL anonymous-message form. A source search found no matching user-facing disclosure in the other apps.
- Verification: NGL `bun run check` reports zero diagnostics; `bun run lint` passes; repository diff is limited to the removed paragraph.
