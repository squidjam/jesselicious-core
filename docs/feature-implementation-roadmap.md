# Jesselicious Feature Implementation Roadmap

**Last reviewed:** 2026-12-07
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
- Mood and period data models, persistence, and opt-in controls exist, but logging screens and navigation do not. Do not treat opt-in controls as a complete tracking feature.
- Routine templates, weekly plans, recovery metrics, nutrition and meal plans, and deterministic weekly insights already exist. Reuse these foundations.
- The WebStorm checkout has uncommitted and untracked experiments. It is not a verified source of truth: its program builder has incomplete state, its Health Connect workout importer has no demonstrated native handler, and some AI flows send data to Gemini. Consider individual ideas only after independent verification.

## Overlap Decisions

| Landscape idea | Overlap and decision | Preferred foundation | Status |
|---|---|---|---|
| Prioritized home insight | Extend existing `weekInsights`; do not create a second analytics engine. | Jesselicious rules; GymCoach prioritization as a product reference | Done |
| Data-grounded coaching debrief | Combine GymCoach's debrief and WebStorm progress/workout AI concepts into one optional coaching flow. Start with deterministic facts and no provider. | GymCoach's more developed coaching patterns; Jesselicious session and recovery data | Done |
| Constrained plan generation | Combine program builder and AI routine-generation ideas into one validated draft workflow, with manual composition first. | Endurance Coach's template/schema validation and GymCoach's draft/validation patterns; existing Jesselicious routines | Done: single-routine draft |
| Training/rest-day nutrition | Extend existing nutrition goals and meal plans, not a second planner or food database. | Jesselicious nutrition; AI Fitness Planner as a coordination reference | Done |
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

**Status:** Approved on `feat/validated-routine-draft`; awaiting commit and merge.
**Outcome:** Compose an editable draft from existing exercise catalog, equipment, goals, and schedule; validate it before an explicit save. Begin without an AI provider.

- Adapt Endurance Coach's contract-first template validation and GymCoach's draft-before-persist approach to existing Jesselicious routines; do not import their data formats or backend wholesale.
- First slice is a single routine draft. Add multi-week phases and progress only as a subsequent focused slice after the underlying model, editing, migrations, backup and restore, and validation are proven.
- Test invalid exercise references, unavailable equipment, boundary values, draft cancellation, edits, persistence, backup compatibility, and no mutations before approval.
- Do not use the incomplete WebStorm builder as the default implementation. Target anchors: `lib/catalog/program_templates.dart`, `lib/state/routines_state.dart`, `lib/screens/routines_screen.dart`.

### 3. Weekly coaching debrief

**Status:** Approved on `feat/weekly-coaching-debrief`; awaiting commit and merge.
**Outcome:** A local, grounded weekly summary with links to the sessions behind its claims and editable next steps.

- Start with deterministic rules and insufficient-data handling. Later add an optional provider interface only when there is a concrete benefit and a verified local/self-hosted option.
- Consolidate WebStorm's separate progress, workout, and routine AI ideas here; do not add multiple overlapping Gemini-only flows.
- Per-call disclosure and consent are required before sending any data externally. Mood, period, and other sensitive context stay excluded by default and require separate explicit consent if ever included.
- Test data provenance, missing data, offline behavior, provider failure, validation, and no plan changes before user approval.

### 4. Training-day nutrition

**Status:** Approved on `feat/training-day-nutrition`; awaiting commit and merge.
**Outcome:** Optional training-day and rest-day targets within existing nutrition and meal-plan views, with clear assumptions and editable values.

- Use actual scheduled training and user goals; no gender-derived recommendations or automatic medical claims. Keep current manual goals and offline food library available.
- Test switching days, no scheduled workout, goal changes, manual overrides, persistence, and units.

### 5. Mood and period logging

**Status:** Approved on `feat/mood-period-logging`; awaiting commit and merge.
**Outcome:** Complete the existing opt-ins with usable local logging, history, editing and deletion. Before starting, verify whether another workspace implementation has a better-tested equivalent; WebStorm screens are reference material, not a presumed finished port.

- Clarify or disable any opt-in that promises logging before the UI exists if it would otherwise mislead users. No data leaves the device by default; do not infer cycle phases as medical facts.
- Test disabled/enabled state, persistence, backup/restore, deletion, empty data, and privacy boundaries.

### 6. Scanner improvements

**Status:** Deferred; core scanner is implemented.
**Outcome:** Improve existing scanner only where a verified gap warrants it: serving labels, product image handling, or camera controls.

- Preserve manual entry, local history, opt-in lookup, and clear Open Food Facts attribution. Do not assume a volume equals a food's mass without known density or an explicit package value.
- Test parsing, unsupported or ambiguous units, offline and permission failures, and explicit image-network consent if images are introduced.

### 7. Health Connect workout import

**Status:** Deferred; source prototype is incomplete.
**Outcome:** Evaluate a native, permission-gated import with preview and duplicate protection. Select a verified Android integration before committing to an implementation.

- Test permission denial, partial records, duplicate imports, deletion/rollback, local-only processing, and backup behavior. Do not treat the WebStorm method-channel stub as functional.

### 8. On-device form coaching

**Status:** Research.
**Outcome:** Assess a small opt-in, on-device prototype for one exercise only after core slices are stable.

- Validate model and asset licensing, supported devices, camera permissions, accessibility, performance, false positives, and camera placement. No upload or recording by default; provide a clear stop and manual fallback.
- GymGenie's browser implementation has relevant detector and camera tests, but browser code is not an Android port and tests do not establish clinical accuracy.

### 9. Curated evidence for coaching

**Status:** Planned alongside slice 3, not a standalone RAG project.
**Outcome:** Reviewed, dated references and confidence/limitations for a small set of coaching claims, linked from the relevant advice.

- Verify provenance and licenses, distinguish evidence from inference, and avoid unsupported diagnostic claims. Add retrieval only if the catalog later warrants it.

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

## Evidence and Limitations

- Landscape: [app-feature-landscape-report.md](app-feature-landscape-report.md). Its scanner description is historical and has been superseded by the integrated scanner.
- Jesselicious: `lib/state/stats_state.dart` (`weekInsights`), `lib/services/food_scanner.dart`, `lib/screens/nutrition/scanner_screen.dart`, `lib/catalog/program_templates.dart`, `lib/state/mood_state.dart`, and `lib/state/period_state.dart`.
- GymCoach: `lib/program-generation.ts`, `lib/schemas/program-generation.ts`, and `lib/program-generation-recovery.test.ts` in the workspace's `gymcoach` project. Its source includes sex in a generation payload; do not carry that choice into Jesselicious.
- Endurance Coach: `src/schema/compact-plan.schema.ts`, `src/expander/expander.ts`, and `tests/cli/validate-command.test.ts` in `endurance-coach-skill`.
- GymGenie: `features/exercise/pose-vision-controller.ts` and `tests/unit/mediapipe-vision.test.ts` in `GymGenie`.
- The WebStorm checkout is outside the indexed workspace and has uncommitted changes. This comparison is feature-level and not an exhaustive audit. Source test files were inspected as maturity evidence; their test suites were not run as part of this planning exercise.