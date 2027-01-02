# DESIGN.md — naufalrf.net Cross-App Design Contract

> **Authoritative.** The shared design contract covers `links-astro`, `ngl-svelte`, and `admin`. Public owns its light archive design in `apps/public-astro/DESIGN.md`. Each color, font, spacing value and motion rule in these apps must come from this document or `@naufalrf/design-tokens`.

---

The separate playable experience at `3d.naufalrf.net` owns an isolated comic palette, display type, render budget and game HUD in `apps/3d-astro`. Its readers keep conventional links, focus states, reduced motion and static alternatives. Keep its game styles scoped to that app.

## 0. Source of Truth

| Artifact | Path | Role |
|---|---|---|
| Design tokens (CSS) | `packages/design-tokens/tokens.css` | Canonical custom properties + Tailwind 4 `@theme` map |
| Package | `@naufalrf/design-tokens` | Workspace package imported by all 3 apps' `globals.css` / `app.css` |
| This document | `DESIGN.md` (root) | Cross-app visual contract: principles, scene map, layout grammar, motion budgets, accessibility |

All three apps import tokens via `@import '@naufalrf/design-tokens';` at the top of their entry CSS. No app defines its own color tokens. The `neu-*` utility class names persist in admin as a backwards-compatible naming layer, but their values are flat dark-first shadows defined in admin `globals.css`.

---

## 1. Design Principles

1. **Dark-first.** Dark mode is the default across all apps. Light mode is an optional toggle via `[data-theme='light']`. Both modes must pass WCAG AA contrast.
2. **Technical, not generic SaaS.** Every visual element should feel connected to a builder identity (IoT, web, AI, automation). No template portfolio look.
3. **Proof, not placeholder.** Real screenshots, real data, real achievements. No empty states that look unfinished.
4. **Motion with purpose.** Animation serves navigation, hierarchy, or feedback. No decorative infinite loops on non-interactive elements.
5. **One token system.** `@naufalrf/design-tokens` is the only source. No app-local color definitions, no hardcoded hex values in components.

---

## 2. Design Tokens

### 2.1 Color

| Token | Dark (default) | Light (`[data-theme='light']`) | Function |
|---|---|---|---|
| `--bg` | `#0b0d10` | `#faf8f4` | Main background |
| `--bg-elevated` | `#14171b` | `#f2eee6` | Panel, sidebar, elevated surface |
| `--bg-card` | `#171b1f` | `#ffffff` | Card background |
| `--border` | `#262b31` | `#e4dfd5` | Divider, card border |
| `--border-hover` | `#3a434d` | `#d2caba` | Hover border state |
| `--text-primary` | `#e8eaed` | `#211c15` | Headings, primary body text |
| `--text-secondary` | `#8b93a1` | `#6b6558` | Descriptions, meta text |
| `--text-tertiary` | `#565e68` | `#9a9384` | Small labels, timestamps |
| `--teal` (primary accent) | `#3ed9c4` | `#0f8577` | Links, CTAs, "live" status |
| `--amber` (secondary accent) | `#f2a64c` | `#b5701e` | Achievement highlight, badge |
| `--teal-glow` | `rgba(62,217,196,0.14)` | `rgba(15,133,119,0.12)` | Accent glow overlay |
| `--teal-soft` | `rgba(62,217,196,0.08)` | `rgba(15,133,119,0.07)` | Subtle accent tint |
| `--amber-soft` | `rgba(242,166,76,0.1)` | `rgba(181,112,30,0.1)` | Subtle amber tint |
| `--error` (light only) | — | `#c2413d` | Error state |

### 2.2 Typography

| Role | Font | Tailwind Token |
|---|---|---|
| Display / Heading | `Space Grotesk` | `--font-display` |
| Body | `Inter` | `--font-sans` |
| Mono (tag, URL, date, code) | `JetBrains Mono` | `--font-mono` |

### 2.3 Radius

| Token | Value | Usage |
|---|---|---|
| `--radius-container` | `16px` | Large containers, modals |
| `--radius-card` / `--radius-base` | `12px` | Cards, buttons, inputs |
| `--radius-inner` | `8px` | Inner elements |

### 2.4 Tailwind 4 `@theme` Mappings

The `@theme` block in `tokens.css` maps all CSS custom properties to Tailwind color utilities:

```
--color-bg → var(--bg)
--color-bg-elevated → var(--bg-elevated)
--color-bg-card → var(--bg-card)
--color-line → var(--border)
--color-line-hover → var(--border-hover)
--color-text-primary → var(--text-primary)
--color-text-secondary → var(--text-secondary)
--color-text-tertiary → var(--text-tertiary)
--color-teal → var(--teal)
--color-amber → var(--amber)
```

Admin additionally maps semantic Tailwind colors (`--color-background`, `--color-foreground`, `--color-card`, `--color-primary`, `--color-accent`, `--color-border`, `--color-muted`, etc.) to the same shared tokens so shadcn/ui and Radix components resolve correctly.

---

## 3. Cross-App Scope

| App | Theme | Tokens imported | Key visual direction |
|---|---|---|---|
| `links-astro` | Dark-first | `@naufalrf/design-tokens` in `globals.css` | Compact identity transmission panel, lightweight ambience |
| `ngl-svelte` | Dark-first | `@naufalrf/design-tokens` in `app.css` | Anonymous message terminal, restrained radar/signal field |
| `admin` | Dark-first | `@naufalrf/design-tokens` in `globals.css` | Operational dashboard: persistent left nav, compact header, dense tables/forms, NO WebGL, NO cinematic animation |

---

## 4. Visual Blueprint — Scene & Layout Contract

### 4.1 Ambience

**Links-astro and NGL:** lightweight CSS/SVG ambience matching the terrain/circuit language. No full WebGL canvas.

**Admin:** no WebGL. Static CSS grid/circuit motifs only.

### 4.2 Layout Grammar

| Page | Layout family |
|---|---|
| Links | Identity transmission panel: profile top, indexed destination rows |
| NGL | Message terminal: single prompt, focused field, telemetry |
| Admin | Persistent left sidebar + compact command header + content area (max-w-7xl) |

### 4.3 Page Transition Grammar

- Transform/opacity/filter only. No layout-property animation.
- Links/NGL: simple fade/slide transitions, no scene morphing.
- Admin: no page transition animation. Instant route changes.

### 4.4 Responsive Fallbacks

Keep mobile content linear with no pointer-only information. With reduced motion, show content immediately and lose no features.

---

## 5. Motion Budgets

### 5.2 Links-astro / NGL-svelte

- Entry fade/slide on load.
- Hover brightness/border-color on interactive elements.
- NGL submission success: single meaningful pulse.
- `prefers-reduced-motion` fully static.

### 5.3 Admin

- **NO cinematic animation. NO WebGL.**
- Instant hover: `border-color` transition 150ms.
- Instant focus: `outline` ring 2px, `border-color` to accent.
- Loading: skeleton shimmer (existing `neu-skeleton` utility).
- Modal in/out: 200ms / 150ms scale+fade (existing `modal-in`/`modal-out` keyframes).
- No scroll-triggered reveals, no parallax, no magnetic physics.

---

## 6. Accessibility

- **Contrast:** WCAG AA minimum (4.5:1 body, 3:1 large text). Dark mode: `--text-primary` on `--bg` = 14.8:1. Light mode: `--text-primary` on `--bg` = 15.2:1.
- **Focus visibility:** `:focus-visible` → `outline: 2px solid var(--color-ring)` with `outline-offset: 2px`.
- **Keyboard nav:** all interactive elements reachable via Tab. No pointer-only information.
- **Reduced motion:** `prefers-reduced-motion: reduce` collapses all animation to static across all apps.
- **Semantic landmarks:** `<nav>`, `<main>`, `<aside>`, `<footer>` used correctly.
- **Canvas:** WebGL canvas is `aria-hidden="true"`, `pointer-events: none` when not interactive.
- **Color is not the only signal:** status indicators use text + icon + color, not color alone.

---

## 7. Admin Shell Contract

The admin shell is intentionally less cinematic. It prioritizes information density and operational clarity.

- **Persistent left sidebar** (`AppSidebar`): navigation, collapsible on desktop, hidden on mobile (replaced by `BottomNav`).
- **Compact command header**: sticky, `h-16`, backdrop-blur, system status indicator.
- **Content area**: `max-w-7xl mx-auto`, padding `p-4 md:p-6 lg:p-8`.
- **Tables/forms**: clear hierarchy with `border` dividers, not heavy shadows.
- **Shadows**: flat dark-first (`0 2px 8px -2px rgba(0,0,0,0.3)`). No light-neumorphic dual shadows.
- **No neu remnants**: the `neu-*` utility class names persist but map to flat dark-first values. No `rgba(163,177,198)` or `rgba(255,255,255,0.5)` light neumorphic shadows anywhere in admin source.

---

## 8. Accepted Visual Debt

- Admin `neu-*` utility class names are retained as a backwards-compatible naming layer. Their values are flat dark-first shadows, not neumorphic. Renaming all class references across 100+ files is deferred as low-risk cosmetic debt.
- Links-astro and NGL retain `neu-*` class names in component markup; values resolve to shared dark-first tokens.

---

## 9. Functional Preservation

The following must not change regardless of visual redesign:

- Routing, all API routes/proxies, form submissions (contact/booking/guestbook/anonymous)
- Google sign-in flow, AI chat logic, analytics, SEO/structured data
- Admin RBAC, all CRUD/form/table flows, all routes
- Public/links/ngl stay API-only consumers; no database access in shared packages
- Admin keeps API authority

---

## 10. Token Verification

All values in Section 2.1 match `packages/design-tokens/tokens.css` exactly. Run this check to verify:

```bash
grep -E '^\s+--(bg|border|text|teal|amber|radius)' packages/design-tokens/tokens.css
```

No legacy aliases (`--background`, `--surface`, `--foreground`, `--accent` as standalone custom properties) exist in the canonical tokens file. Admin maps these as Tailwind `@theme` color aliases pointing to shared tokens, which is the correct pattern.
