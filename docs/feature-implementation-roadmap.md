# Jesselicious Feature Implementation Roadmap

**Last reviewed:** 2026-12-08
**Purpose:** Record feature decisions and progress across sessions. This is the default working plan until the user changes it; it does not authorize committing or merging without the agreed review.

## Decision Rules

1. Prefer existing Jesselicious capabilities and better-developed source implementations with relevant tests over the untested, unverified WebStorm prototypes. Source tests are evidence of maturity, not proof that a port works; verify the exact source and tests when starting each slice.
2. Extend Jesselicious natively. Preserve its UX, branding, data model, local storage, and existing workflows. Compare behavior and contracts rather than copying entire projects or broad WebStorm diffs.
3. Keep the app useful offline and private by default. Camera, sensitive tracking, network access, and external AI require explicit opt-in and clear disclosure. Never silently upload health data, video, or pose landmarks.
4. Gender and body-art choice are descriptive. Nutrition, training, and coaching calculations must not branch on them; use goals and relevant measurements instead. Respect the user's existing gender-free calculation decisions. We are a queer inclusive app, all features will be rewritten to match this decision when we implement them.
5. Generated suggestions are drafts: validate inputs and output, show assumptions and relevant source data, permit editing, and require explicit approval before saving or changing a plan. Invalid or unavailable AI must not block manual use.
6. Deliver one focused feature branch at a time: investigate the relevant source and licenses, implement, add focused tests, verify on Android when UI or device behavior matters, request visual approval, then commit and merge only with the user's authorization.
7. Respect source and third-party licenses and attribution before copying code or assets. Where compatibility is unclear, reimplement the product pattern using Jesselicious-owned code.

## Current Baseline

- Native barcode scanning, manual entry, local history, and opt-in Open Food Facts lookup are integrated. The attached landscape report predates this integration; do not build a second scanner or restore a companion-app dependency.
- A/B/C/D body art and gender-independent calculations were merged into `main` in commit `eaec932`.
- Mood and period logging, history, editing, deletion, opt-in controls, Home check-ins, predictions, reminders, and journal handoff are implemented locally.
- Routine templates, weekly plans, recovery metrics, nutrition and meal plans, and deterministic weekly insights already exist. Reuse these foundations.
- The WebStorm checkout has uncommitted and untracked experiments. It is not a verified source of truth: its program builder has incomplete state, its Health Connect workout importer has no demonstrated native handler, and some AI flows send data to Gemini. Consider individual ideas only after independent verification.

## Overlap Decisions

| Landscape idea | Overlap and decision | Preferred foundation | Status |
|---|---|---|---|
| Prioritized home insight | Extend existing `weekInsights`; do not create a second analytics engine. | Jesselicious rules; GymCoach prioritization as a product reference | Done |
| Data-grounded coaching debrief | Combine GymCoach's debrief and WebStorm progress/workout AI concepts into one optional coaching flow. Start with deterministic facts and no provider. | GymCoach's more developed coaching patterns; Jesselicious session and recovery data | Done |
| Constrained plan generation | Combine program builder and AI routine-generation ideas into one validated draft workflow, with manual composition first. | Endurance Coach's template/schema validation and GymCoach's draft/validation patterns; existing Jesselicious routines | Done: single-routine draft |
| Training/rest-day nutrition | Extend existing nutrition goals and meal plans, not a second planner or food database. | Jesselicious nutrition; AI Fitness Planner as a coordination reference | Done |
| Safe backup/import preflight | Add bounded archive inspection, preview, duplicate reporting, and limits around existing import/restore flows. | Jesselicious backup services; Strength Training Coach's tested archive inspector as a reference | Done |
| Readiness and return to training | Add optional, explainable pre-session readiness and conservative post-layoff guidance before any provider-backed coaching. | Jesselicious sleep/energy and recovery data; GymCoach's tested readiness/progression patterns as a reference | Done |
| On-device form cues | Keep as an opt-in experimental capability, not a prerequisite for coaching. | GymGenie's pose pipeline and detector tests as a reference; select a maintained native engine after feasibility review | Research later |
| Evidence references | Add a small curated source catalog when coaching claims need it; do not build general RAG first. | Reviewed exercise-science sources; coaching skills as references | Planned, scoped to coaching |

## Implementation Queue

Statuses: **Done** means landed and verified; **In progress** means actively being implemented; **Planned** means selected but not started; **Deferred** means intentionally not in the next slices; **Research** means no implementation commitment until feasibility is established. Update the status, date, branch/commit, verification, and next step after each slice.

### 1. One grounded home insight

**Status:** Done; merged into `main` as `d72e698` after user review.
**Outcome:** Show at most one useful, deterministic insight on the home screen with a link to the underlying session, progress, or recovery view. Include an unobtrusive empty state and no AI/network dependency.

- Reuse existing weekly insights and recovery/session data. Define and test an explicit priority order, tie-breaking, freshness, and insufficient-data behavior.
- Reference GymCoach's tested insight/coaching patterns where applicable; keep calculations local and independent of gender.
- Verify ranking, empty data, missing exercise references, navigation, localization, and phone layout. Do not duplicate existing progress insights without adding a clear home-screen action.
- Target anchors: `lib/state/stats_state.dart`, `lib/screens/progress_screen.dart`, `lib/screens/home_screen.dart`.

### 2. Validated routine draft and program foundation

**Status:** Done; merged into `main` as `5fb76f9` after user review.
**Outcome:** Compose an editable draft from existing exercise catalog, equipment, goals, and schedule; validate it before an explicit save. Begin without an AI provider.

- Adapt Endurance Coach's contract-first template validation and GymCoach's draft-before-persist approach to existing Jesselicious routines; do not import their data formats or backend wholesale.
- First slice is a single routine draft. Later evaluate multi-week phases, moving/completing scheduled workouts, validated plan imports, calendar/ICS export, and workout formats only after the underlying model, editing, migrations, backup and restore, and validation are proven. Keep planned dose distinct from completed dose.
- Test invalid exercise references, unavailable equipment, boundary values, draft cancellation, edits, persistence, backup compatibility, and no mutations before approval.
- Do not use the incomplete WebStorm builder as the default implementation. Target anchors: `lib/catalog/program_templates.dart`, `lib/state/routines_state.dart`, `lib/screens/routines_screen.dart`.

### 3. Weekly coaching debrief

**Status:** Done; merged into `main` as `c7ed0e3` after user review.
**Outcome:** A local, grounded weekly summary with links to the sessions behind its claims and editable next steps.

- Start with deterministic rules and insufficient-data handling. Later add an optional provider interface only when there is a concrete benefit and a verified local/self-hosted option.
- Consolidate WebStorm's separate progress, workout, and routine AI ideas here; do not add multiple overlapping Gemini-only flows.
- Per-call disclosure and consent are required before sending any data externally. Mood, period, and other sensitive context stay excluded by default and require separate explicit consent if ever included.
- Test data provenance, missing data, offline behavior, provider failure, validation, and no plan changes before user approval.

### 4. Training-day nutrition

**Status:** Done; merged into `main` as `f30a120` after user review.
**Outcome:** Optional training-day and rest-day targets within existing nutrition and meal-plan views, with clear assumptions and editable values.

- Use actual scheduled training and user goals; no gender-derived recommendations or automatic medical claims. Keep current manual goals and offline food library available.
- Test switching days, no scheduled workout, goal changes, manual overrides, persistence, and units.
- Later extend existing recipes, meal plans, and meal-prep batches with an optional local grocery-list view. Aggregate equivalent ingredients, preserve raw/cooked quantities, group by store section, and permit checking items off without network use.

### 5. Mood and period logging

**Status:** Done; merged into `main` as `e6c4c82` after user review.
**Outcome:** Complete the existing opt-ins with usable local logging, history, editing and deletion. Before starting, verify whether another workspace implementation has a better-tested equivalent; WebStorm screens are reference material, not a presumed finished port.

- Clarify or disable any opt-in that promises logging before the UI exists if it would otherwise mislead users. No data leaves the device by default; do not infer cycle phases as medical facts.
- Test disabled/enabled state, persistence, backup/restore, deletion, empty data, and privacy boundaries.

### 6. Scanner improvements

**Status:** Done; privacy, parsing, camera recovery, cache bounds, and image verification are implemented and verified. Further work resumes only for a concrete gap.
**Outcome:** Improve existing scanner only where a verified gap warrants it: serving labels, product image handling, or camera controls.

- Preserve manual entry, local history, opt-in lookup, and clear Open Food Facts attribution. Do not assume a volume equals a food's mass without known density or an explicit package value.
- Test parsing, unsupported or ambiguous units, offline and permission failures, and explicit image-network consent if images are introduced.

### 7. Health Connect workout import

**Status:** Partially complete; read support for watch-derived health metrics and workout heart rate is implemented. Importing complete external workout sessions remains deferred.
**Outcome:** Continue using the native, permission-gated read path for Health Connect metrics. Jesselicious already reads watch metrics and completed workout heart rate, imports weight once, and writes its own completed workouts. A later slice may bring complete external workout sessions in after a preview and duplicate-protection design exists.

- Test permission denial, missing stage data, estimate handling, local-only processing, and backup behavior for metric reads. Complete-session import must still cover preview, duplicate protection, permission denial, deletion/rollback, and malformed records before implementation.

### 8. On-device form coaching

**Status:** Research.
**Outcome:** Assess a small opt-in, on-device prototype for one exercise only after core slices are stable.

- Validate model and asset licensing, supported devices, camera permissions, accessibility, performance, false positives, and camera placement. No upload or recording by default; provide a clear stop and manual fallback.
- GymGenie's browser implementation has relevant detector and camera tests, but browser code is not an Android port and tests do not establish clinical accuracy.

### 9. Curated evidence for coaching

**Status:** Done; implemented as a local curated catalog, not a standalone RAG project.
**Outcome:** Reviewed, dated references and confidence/limitations for a small set of coaching claims, linked from the relevant advice.

- Record source title, author/body, date, stable identifier, and provenance for every curated item. Distinguish recorded facts, inferences, assumptions, and user preferences.
- Show confidence/strength and limitations for claims, invalidate stale or changed source fingerprints, and audit missing citations and unsafe or ambiguous links.
- Avoid unsupported diagnostic claims. Add retrieval only if the catalog later warrants it.

### 10. Safe backup and import preflight

**Status:** Done; merged into `main` as `55b2823` after user approval.
**Outcome:** Inspect archives and imported plans before mutation, show a useful preview, and refuse unsafe, ambiguous, oversized, or duplicate content without damaging existing data.

- Reuse Jesselicious backup/restore, media, and plan-import contracts. Show expected sessions, routines, notes, records, and media before explicit confirmation.
- Distinguish missing fields and invalid values from zero; report known subtotals with incomplete totals instead of inventing data.
- Test unsafe archive paths, duplicate entries, corrupt CRC/JSON, file and uncompressed-size limits, permission failures, idempotent re-import, rollback, and missing media.
- Preserve originals and apply nothing until the preview is accepted. Target anchors: `lib/services/backup_zip.dart`, `lib/state/fit_state.dart`, `lib/screens/settings_screen.dart`.

### 11. Readiness and return to training

**Status:** Done; deterministic first, merged into `main` as `e89f28a`.
**Outcome:** Offer optional pre-session readiness/soreness context and conservative post-layoff guidance, with explanations and explicit approval before changing a workout.

- Build on existing sleep/energy ratings, recovery, progression, and workout history. Keep soreness and readiness as user-reported inputs, not diagnoses.
- Explain hold/reduce suggestions, distinguish a true layoff from a new exercise, and preserve manual workouts and progression. No automatic plan mutation.
- Keep mood, period, biomarker, or other sensitive data excluded unless a later feature adds separate disclosure and consent.
- Test insufficient data, stale check-ins, high soreness, no matching muscle group, new exercises, long layoffs, persistence, accessibility, and gender-independent calculations.

## Progress Log

| Date | State | Result / next action |
|---|---|---|
| 2026-12-07 | Baseline recorded | Scanner integrated; body-profile refinement committed on feature branch; mood/period state and controls exist but UI is missing. |
| 2026-12-07 | Decisions recorded | Prefer mature tested foundations over WebStorm experiments. Next implementation slice: one grounded home insight. |
| 2026-12-07 | Approved | `feat/grounded-home-insight` reuses the first weekly insight and links to Progress. 50 home/statistics tests passed; the user reviewed the Android demo and approved it. |
| 2026-12-07 | Merged / in progress | Home insight merged as `d72e698`; the single-routine draft is on `feat/validated-routine-draft`, with Android review build installed and user approval pending. |
| 2026-12-07 | Approved | Validated routine draft passed 54 focused tests, was visually reviewed on Android, and was approved by the user. |
| 2026-12-07 | Merged | Validated routine draft merged as `5fb76f9`. |
| 2026-12-07 | Approved | Weekly coaching debrief passed 81 focused tests, was reviewed on Android with populated demo data, and was approved by the user. |
| 2026-12-07 | Merged | Weekly coaching debrief merged as `c7ed0e3`. |
| 2026-12-07 | Approved | Plan-aware training/rest nutrition passed 212 focused tests and was visually reviewed on Android with seeded goals and schedule data. |
| 2026-12-07 | Merged | Plan-aware training/rest nutrition merged as `f30a120`. |
| 2026-12-07 | Approved | Mood and period logging, Home check-ins, predictions, reminders, sleep/period guidance, and journal handoff passed focused tests and Android review. |
| 2026-12-07 | Merged | Mood and period logging merged as `e6c4c82`. |
| 2026-12-08 | Reassessed | Cross-workspace review found three concrete follow-ups: backup/import preflight, readiness/return-to-training guidance, and meal-plan grocery aggregation. Evidence requirements were expanded; Health Connect read/import wording was clarified. |
| 2026-12-08 | Merged | Safe backup/import preflight merged as `55b2823` with bounded archive inspection, CRC/path/link checks, limits, and confirmation preview. |
| 2026-12-08 | Merged | Deterministic readiness and conservative return-to-training guidance merged as `e89f28a`. |
| 2026-12-08 | Merged | Weekly meal-plan grocery aggregation merged as `e5e90ab`; equivalent ingredients aggregate by food/category with raw, cooked, and portions-aware totals. |
| 2026-12-08 | Implemented | Coaching evidence now uses a small reviewed HTTPS catalog with source metadata, provenance, fingerprints, age limits, and explicit limitations in weekly/progress advice. |
| 2026-12-08 | Merged | Scanner hardening now verifies image signatures, parses explicit localized metric serving units, and preserves liquid behavior for manual entry. |
| 2026-12-08 | Implemented | Health Connect read support adds opt-in VO₂ max, skin-temperature delta, deep/REM sleep, and total calories with per-metric permission and local-only storage. |
| 2026-12-08 | Implemented | Health Connect sleep below six hours now triggers a non-blocking readiness advisory. Opted-in watch heart rate is polled during live workouts with age-estimated zones, and average, peak, zone, and sleep context flow into workout detail and PDF reports. |

## Evidence and Limitations

- Landscape: [app-feature-landscape-report.md](app-feature-landscape-report.md). Its scanner description is historical and has been superseded by the integrated scanner.
- Jesselicious: `lib/state/stats_state.dart` (`weekInsights`), `lib/services/food_scanner.dart`, `lib/screens/nutrition/scanner_screen.dart`, `lib/catalog/program_templates.dart`, `lib/state/mood_state.dart`, and `lib/state/period_state.dart`.
- GymCoach: `lib/program-generation.ts`, `lib/schemas/program-generation.ts`, and `lib/program-generation-recovery.test.ts` in the workspace's `gymcoach` project. Its source includes a gender field in a generation payload; use that terminology consistently if the capability is ported.
- Strength Training Coach: `skills/strength-training-coach/scripts/inspect_backup.py` and `tests/test_inspect_backup.py` in `strength-training-coach`.
- Endurance Coach: `src/schema/compact-plan.schema.ts`, `src/expander/expander.ts`, and `tests/cli/validate-command.test.ts` in `endurance-coach-skill`.
- GymGenie: `features/exercise/pose-vision-controller.ts` and `tests/unit/mediapipe-vision.test.ts` in `GymGenie`.
- Personal Trainer Skill and Thesis Verifier: curated evidence/confidence conventions and source/link audit patterns in `personal-trainer/references/evidence.md` and `src/thesis_verifier/link_audit.py`.
- The WebStorm checkout is outside the indexed workspace and has uncommitted changes. This comparison is feature-level and not an exhaustive audit. Source test files were inspected as maturity evidence; their test suites were not run as part of this planning exercise.