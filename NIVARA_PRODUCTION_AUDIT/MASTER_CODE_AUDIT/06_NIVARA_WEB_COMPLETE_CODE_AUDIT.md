# 06 — Website Complete Code Audit (`nivara_web/`)

**Audit Date:** 2026-12-05  
**Scope:** `D:\mha\mha\nivara_web\` (33 `page.tsx` routes, components, `lib/api.ts`, `lib/data.ts`)

---

## 1. Automated Checks

- `.\node_modules\.bin\tsc.cmd --noEmit`: **0 errors** (`exit 0`).
- `npm run lint` (`eslint`): **Failed (`exit 1`) — 146 problems (74 errors, 72 warnings)** (`react/no-unescaped-entities`, `react-hooks/set-state-in-effect`, unused vars, `@next/next/no-img-element`).
- `next build`: Passed on VPS (`36/36` routes).
- **Unit / E2E Tests:** **0 test files exist.**

---

## 2. Route Classification (33 `page.tsx` files)

- **Live Backend Integrated (0 routes):** None fully live without static fallback.
- **Hybrid (API + Static Fallback) (1 route):**
  - `/experts` (`src/app/experts/page.tsx`): Calls `fetchPublicExperts()` (`src/lib/api.ts`) for `/api/doctors?limit=50` & `/api/counselors?limit=50`, falling back to `expertsData`. *Defects:* Language checkboxes, price slider, "Online Now" checkbox, and Chat/Voice/Video buttons have no state/handlers.
- **Demo / Mock-Only (4 routes):** `/admin-demo`, `/expert-demo`, `/product-tour`, `/wellness-quiz` *(Defect: moderate score links to non-existent `/categories/clinical-psychologist`)*.
- **Static / ComingSoon (28 routes):**
  - **Dynamic (3):** `/experts/[id]` *(only reads `expertsData` — clicking live backend experts 404s)*, `/categories/[slug]`, `/mental-health/[slug]`.
  - **ComingSoon Template (6):** `/case-studies`, `/communities`, `/courses`, `/mental-health`, `/partners`, `/research`.
  - **Static Marketing / Calculators (19):** `/`, `/about`, `/assessments`, `/become-expert` *(unwired Apply Now button)*, `/blog` *(unwired search/filters)*, `/careers` *(unwired Apply)*, `/community`, `/contact` *(`<form>` has no `onSubmit`)*, `/download`, `/enterprise`, `/founder-story`, `/investors`, `/media`, `/press`, `/pricing`, `/resources`, `/roi-calculator`, `/security`, `/status` *(hardcoded operational list)*, `/trust`, `/users`.

---

## 3. Broken Links, SEO, Performance & Security

- **Broken Internal Links:**
  - `Footer.tsx`: `/hospitals`, `/corporate`, `/privacy`, `/terms`, `/refund` (routes do not exist).
  - `CommandPalette.tsx:27`: `/faq` (does not exist).
  - `wellness-quiz/page.tsx:68`: `/categories/clinical-psychologist` (not in `categories`).
- **Env Var Mismatch:** `.env.local` sets `NEXT_PUBLIC_API_URL`, whereas `src/lib/api.ts:29` reads `NEXT_PUBLIC_API_BASE_URL`.
- **SEO & Assets:** No `sitemap.ts`, no `robots.ts`, no `openGraph`/`twitter` metadata; `public/manifest.json` references missing `/icon-192x192.png` and `/icon-512x512.png`.
- **Images & Error Boundaries:** `next/image` is unused (22+ raw `<img>` tags); no `error.tsx`, `global-error.tsx`, or `not-found.tsx`.
- **Security Headers:** `next.config.ts` is empty (no CSP, HSTS, `X-Frame-Options`). `WellnessZone.tsx:85` uses `dangerouslySetInnerHTML` for global scrollbar CSS.
