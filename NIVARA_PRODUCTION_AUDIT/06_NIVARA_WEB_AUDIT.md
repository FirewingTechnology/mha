# 06 — Public Web Platform & Wellness Zone Technical Audit

**Target**: `D:\mha\mha\nivara_web\`  
**Framework**: Next.js 16.2.9 (App Router), React 19.2.4, Tailwind CSS v4, Three.js 0.185, GSAP 3.15  
**Auditor**: Independent Principal Systems & Security Auditor  
**Date**: November 2026  

---

## 1. Executive Summary

`nivara_web` represents the public-facing brand presence and marketing landing portal for NIVARA. It features high-end visual design, smooth scrolling via Lenis, WebGL 3D neural graphics via Three.js, and client-side interactive self-care widgets ("Wellness Zone").

However, an exhaustive source code audit reveals that **`nivara_web` is currently an unintegrated presentation prototype**. It has **zero backend API communication**, relies entirely on static mock arrays, and fails production linting rules.

---

## 2. Architecture & Page Inventory

The web project uses the Next.js App Router (`src/app/`):

| Page Route | Purpose | Technical Implementation | Production Reality |
| :--- | :--- | :--- | :--- |
| `/` (`page.tsx`) | Primary Landing Page | Hero 3D Scene, Mood Selector, Wellness Zone, Expert Directory, AI Preview, Enterprise CTA | 100% client-side UI. No backend integration. |
| `/about` | Company story & leadership | Static text, team cards with Unsplash image links | Purely static marketing content. |
| `/assessments` | Self-assessment quizzes | Interactive client quiz forms | Local state only. Responses not saved to backend. |
| `/become-expert` | Provider acquisition page | Form capturing practitioner interest | Non-functional CTA buttons. |
| `/experts`, `/experts/[id]` | Expert browsing & directory | Filters by language, category, rating, price | Reads from static array in `src/lib/data.ts`. |
| `/admin-demo`, `/expert-demo`| Demo walkthroughs | Embedded UI simulators for presentations | Simulated UI with synthetic states. |
| `/security`, `/trust` | Privacy & compliance | Outlines HIPAA, GDPR, encryption commitments | Informational static documentation. |

---

## 3. The Core Finding: Disconnection from Backend

### 3.1. Zero HTTP / Socket Integration
A comprehensive code search for network primitives (`fetch(`, `axios`, `XMLHttpRequest`, `WebSocket`, `socket.io-client`) across all `.ts` and `.tsx` source files in `src/` yielded:
- **Zero occurrences of backend API calls**.
- Environment variable `NEXT_PUBLIC_API_URL` defined in `.env.local` is **never imported or referenced anywhere in application code**.

### 3.2. Static Mock Datastore (`src/lib/data.ts`)
All displayed clinical professionals, ratings, hourly fees, patient reviews, and languages are statically defined in `src/lib/data.ts`:
- 5 hardcoded experts (e.g., Dr. Ananya Sharma, Dr. Vikram Singh).
- Simulated online indicators (`isOnline: true/false`).
- Hardcoded price tags (`pricePerMin: 15, 25, 10`).

**Impact**: Real clinicians registered via the mobile app or approved in the admin portal **do not appear** on the website. Patients cannot actually book consultations or deposit funds from the web platform.

---

## 4. The Wellness Zone (Interactive Self-Care Suite)

Located in `src/components/widgets/` and `src/components/widgets/Exercises/`:
1. **Interactive Breathing Widget**: Functional canvas-based breathing pacer (Box breathing, 4-7-8 rhythm).
2. **Meditation Timer**: Client-side countdown with visual interval rings.
3. **Gratitude Journal**: Local storage entry logging.
4. **Healing Soundscape**: Audio player interface (mocked sound playback with placeholder refs).
5. **Eye Relaxation & Focus Game**: Interactive canvas exercises designed to reduce cognitive strain.
6. **Smile Therapy & Affirmation Cards**: Interactive quote decks with smooth animations.

*Assessment*: While entirely disconnected from the backend database (no progress syncing to patient health records), these widgets function well as client-side self-care tools.

---

## 5. Build, Linting & Performance Verification

### 5.1. ESLint Failure Report
- **Command Executed**: `npm run lint` in `D:\mha\mha\nivara_web\`
- **Result**: **FAILED (Exit Code 1) with 141 problems (73 errors, 68 warnings)**.
- **Critical Lint Failures**:
  - React 19 Hook Violation (`react-hooks/set-state-in-effect`): Calling `setState` synchronously inside `useEffect` bodies in `AIAssistant.tsx`, `MoodCalendar.tsx`, `HealingSoundscape.tsx`:
    ```tsx
    useEffect(() => {
      setMounted(true); // Avoid calling setState() directly within an effect
    }, []);
    ```
  - Unescaped Entities (`react/no-unescaped-entities`): Unescaped apostrophes (`'`) in `become-expert/page.tsx`, `careers/page.tsx`, and `contact/page.tsx`.
  - Unused Imports & Variables: Across 12 distinct routes.

### 5.2. Performance & Asset Weight
- **WebGL & Three.js Canvas**: `NeuralNetwork.tsx` and `Hero3DScene.tsx` mount full Three.js canvas instances. On mobile devices without hardware GPU acceleration, this can trigger noticeable frame drops.
- **Unoptimized Images**: ESLint flagged multiple instances of raw `<img>` tags instead of Next.js optimized `<Image />` components (e.g., in `about/page.tsx`, `blog/page.tsx`, `contact/page.tsx`), hurting Largest Contentful Paint (LCP).

---

## 6. SEO, Accessibility & Compliance
- **Metadata**: [src/app/layout.tsx](file:///d:/mha/mha/nivara_web/src/app/layout.tsx) includes basic OpenGraph tags and JSON-LD schema (`@context: https://schema.org`).
- **Emergency Helplines**: The website displays crisis support numbers in footer links, but lacks an omnipresent persistent "Get Immediate Crisis Help" emergency banner across all pages.
