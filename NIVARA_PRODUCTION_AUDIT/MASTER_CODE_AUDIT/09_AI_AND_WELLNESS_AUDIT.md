# 09 — AI & Wellness Modules Audit

**Audit Date:** 2026-12-05  
**Scope:** Backend AI services, Flutter AI/Wellness screens, Website AI/Wellness widgets

---

## 1. Implementation Reality Matrix

| Module | Backend Status | Frontend / Mobile Status | Verdict |
|---|---|---|---|
| **AI Companion** | `llm_manager.py` supports OpenAI/Gemini/Groq, **returns `[MOCK]` strings when keys unset** | `mental_health_flutter` calls OpenAI **directly from client** (`--dart-define=OPENAI_API_KEY`); `nivara_web` `AIAssistant.tsx` is **mock keyword matching** | **Partial / Misarchitected** |
| **Post-Session AI Summary** | `ai_consultation_routes.py:23-61` returns hardcoded mock string (`"The session went well..."`); `GET .../summary/{id}` is unauthenticated | Wired in consultation summary flow | **Mocked + Security Bug** |
| **Assessment AI Analysis** | `llm_service.py:60` calls synchronous Groq inside `async def` with raw prompt interpolation | `mental_health_flutter` `AssessmentsScreen` is local-only hardcoded PHQ-9/GAD-7; `nivara_web` `/wellness-quiz` is `setTimeout` mock | **Partial / Sync Blocking** |
| **Crisis Risk Engine** | `crisis_risk_engine_routes.py:15-59` uses naive substring matching (`kw in text_lower`), logs only, no real-time escalation | `EmergencySupportScreen` SOS button `onTap` is empty (`L80-82`) | **Stub / Incomplete** |
| **AI Journal / Recovery / Mood / Wellness Zone** | Backend `/wellness/summary`, `/wellness/log` exist | Flutter `AIJournalScreen` (fake `"Analyzed by AI"`), `MoodTrackingScreen`, `WellnessScreen`, `RecoveryCoachScreen` are static mocks; `WellnessTrackingScreen` is wired | **Mostly Mocked** |

---

## 2. Clinical & AI Safety Gaps

- **Prompt Injection Risk:** `llm_service.py` interpolates raw `answers` and `category` directly into LLM prompts without delimiters.
- **Event-Loop Blocking:** `GeminiProvider.generate_completion` (`llm_manager.py:43`) and `analyze_assessment` (`llm_service.py:60`) invoke synchronous SDK calls inside `async def`.
- **Missing Clinical Disclaimers & Escalation:** `crisis_risk_engine_routes.py` lacks clinical non-diagnostic disclaimers and automated crisis escalation notifications.
