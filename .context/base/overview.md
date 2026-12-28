# Overview

`naufalrf-portfolio` is an integration repository coordinating seven independent applications that together form a portfolio ecosystem: a public portfolio site, a playable 3D portfolio, an admin dashboard and API authority, a links page, an anonymous message app, a realtime cursor-presence service, and a TypeScript (Bun + Hono) RAG service.

The main portfolio remains at `naufalrf.net`. The playable portfolio lives at `3d.naufalrf.net` and shares public data and Presence with the existing apps. Its game controls and palette are isolated as documented in root `DESIGN.md`. The other visual apps share `@naufalrf/design-tokens`.

Primary user:

- NaufalRF as the owner/operator who maintains content, public presence, and AI-assisted portfolio exploration through multiple connected apps.

Core value:

- Present portfolio content, contact channels, AI-assisted exploration, and lightweight live presence through separate apps that share one centralized Postgres database policy and clear service boundaries.

Workspace boundaries

- The root Bun workspace contains `packages/*` and `e2e`. Each app has its own repository and dependency installation.
- Install shared tooling with `bun install` at the root, then use `bun run install:apps` for the independent app lockfiles.
- Initialization work should not rewrite application behavior unless a repo truth contradiction must be corrected.
