---
sessionId: session-261223-154006-fk81
---

# Requirements

### Overview & Goals
**Jesselicious modularization** will keep GymMane as the maintained base while moving Jesselicious-only behavior behind small, explicit feature boundaries. The goal is to reduce recurring upstream merge conflicts, preserve the current user-facing behavior and stored data, and make suitable enhancements separable as focused proposals GymMane can evaluate. The previous plan recommended a sync strategy; this plan adds the concrete extraction and compatibility work that recommendation did not cover.

“Full compatibility” means keeping the app compatible with the selected GymMane baseline and checking each later upstream update against explicit build, data, and behavior contracts. No architecture can guarantee zero conflicts with unknown future upstream edits; the plan minimizes overlap and makes remaining conflicts visible and testable.

### Scope
- Compare against the GymMane revision pinned in `gymmane_sync_handoff.md` (`782a9960eac14ac7009f43ea1987556c5fada6d7`) and classify current differences before moving code. Record later source revisions as separate update batches.
- Keep GymMane-owned files and package paths in place wherever possible. Use internal packages for genuinely separable Jesselicious logic and thin `lib/features/<feature>/` host adapters for UI, state, storage, and platform access that remain coupled to the app.
- Establish small, directional contracts for features. Feature packages must not import `FitState`, app-global `fit`, private persistence helpers, or native implementation details; host adapters translate between stable feature contracts and existing app services.
- Isolate retained Jesselicious feature families incrementally: folder-sync policy; journal/mood/period context; workout, routine, exercise-catalog and progression additions; and health, wearable, voice, notification, media, and other platform-facing behavior identified by the inventory.
- Preserve existing serialized keys, record identifiers, backup/archive compatibility, opt-ins, permissions, and behavior unless a separately approved migration is necessary. Preserve manual weight entry and Health Connect; do not reintroduce the rejected Tuya/openScale scale workflow.
- For every extracted feature, document whether it is directly suitable for GymMane, needs product-neutralization, or is intentionally fork-specific. Prepare clean, separately reviewable upstream proposal material where appropriate; do not submit or push it without authorization.
- For the current sync batch, use the available GymMane source revision and adopt selected missing features as focused changes; do not merge the entire divergent upstream history or overwrite Jesselicious persistence/platform behavior.

### Out of Scope
- Moving the GymMane application wholesale into a new shared-core package or redesigning every shared screen.
- Replacing Jesselicious persistence, renaming existing data formats, or changing feature behavior merely to obtain a package boundary.
- Making every Jesselicious feature an independently publishable plugin; packages remain internal path dependencies unless separately approved.
- Editing the separate GymMane checkout, automatically opening upstream PRs, or promising that future upstream changes will never conflict.
- Restoring the rejected scale/device integration or changing weight precision, which already matches the compared GymMane revision.

# Technical Design

### Current Implementation
- The handoff `gymmane_sync_handoff.md` pins GymMane at `782a9960eac14ac7009f43ea1987556c5fada6d7` and contains the existing feature-level comparison and compatibility-boundary recommendation. It identifies many Jesselicious adaptations, but the prior comparison is not a line-by-line ownership map for modular extraction.
- GymMane and Jesselicious use the same broad `lib/` layout. Both compose `FitState` from many `part` files; Jesselicious `FitCore` is a broad mutable state/persistence boundary. For example, `MoodState` in `lib/state/mood_state.dart` is a mixin on `FitCore` and directly calls `_persist`, listeners, and `TrackingReminder`. Moving such code into a package unchanged would preserve the coupling, not isolate it.
- The root `pubspec.yaml` depends on `packages/sync` by local path. That package path is a direct collision with GymMane’s package of the same name: Jesselicious uses `jesselicious-auto-` and a different local-only policy, while the compared GymMane package uses `gymmane-auto-` and includes `detailed_muscles.dart` and `merged_exercises.dart`. The local package currently has only `sync.dart` and `merge_test.dart`. This is a concrete first extraction target, not something to resolve by blindly overwriting one implementation.
- Journal/tracker data, workout/routine state, health integrations, and UI/native bridges currently cross `FitState`, the `lib/` screens and services, `main.dart`, and Android/iOS bridge code. The voice, health, and platform code therefore needs app-side adapters even when pure calculations or policy move into packages.
- The previous assessment found manual bodyweight entry already uses tenths in both projects. The plan preserves existing audio, journal, scale-removal, and data-retention decisions; it does not reopen those features as redesign tasks.

### Key Decisions
- Use a hybrid boundary, as requested: create a distinct internal Dart package when code can stand alone behind a small contract; keep app-coupled composition in `lib/features/<feature>/` until it can be separated without changing shared behavior. Do not create a package for every screen or extract the entire upstream core.
- Keep GymMane-owned source paths canonical and make the app shell the integration point. Packages depend inward on small Jesselicious contracts; the host supplies persistence, permissions, routing, native services, and existing domain records through adapters.
- Resolve the `packages/sync` collision explicitly. Move Jesselicious archive identity/schema policy behind a distinct `packages/jesselicious_sync/` boundary and keep `packages/sync/` aligned with GymMane’s contract. Reuse upstream merge code only where its public API preserves Jesselicious behavior; otherwise keep the fork-specific implementation isolated and protect its intentional delta with parity fixtures until a generic upstream API is accepted.
- Preserve the existing persisted format and independent tracker opt-ins. New feature interfaces exchange derived inputs/results; they do not merge records or silently migrate storage.
- Treat every extracted module as a contribution candidate with its own API, tests, and portability classification. Only product-neutral, tested changes are proposed upstream; fork-only behavior remains an overlay.

### Proposed Changes
Create an ownership/compatibility matrix from the pinned upstream tree before moving code. Add a small contracts package and dependency-direction checks, then isolate the conflicting sync policy and extract feature families in order: local journal/mood/period analysis; training/routine/catalog logic; and platform-facing health, wearable, voice, notification, media, and related services. For each family, leave the shared app entry points thin, route existing UI and stored data through adapters, and extract only logic with a stable independent API. Retain the current implementation if an extraction would require breaking a data contract or altering upstream-owned behavior; record that boundary for a later safe slice.

### Architecture Diagram
```mermaid
graph LR
  G[GymMane shared app] --> H[Jesselicious host composition]
  H --> P[Jesselicious feature packages]
  P --> C[Small feature contracts]
  H --> A[Thin in-app adapters]
  A --> C
  A --> S[Existing state and platform services]
```

The host remains the only layer that knows both GymMane app internals and Jesselicious services. A feature package can be tested independently against its contract; it cannot reach into `FitState` or bypass the adapters.

### File Structure
- Preserve upstream-owned paths in `lib/state/`, `lib/screens/`, `lib/models/`, and existing platform folders wherever possible; add thin adapters under `lib/features/<feature>/` rather than relocating shared entry points.
- Add `packages/jesselicious_contracts/` for the minimum stable DTOs/ports, and named internal packages such as `packages/jesselicious_sync/` or `packages/jesselicious_<feature>/` only for isolated logic. Each package owns its focused tests and API documentation.
- Keep `packages/sync/` as the GymMane-compatible package boundary; update root `pubspec.yaml` and lock data for distinct path dependencies only as needed. Do not let a Jesselicious package depend on files under the app’s `lib/` tree.
- Add `docs/jesselicious-modularization.md` for feature ownership, the pinned baseline, package rules, migration order, and upstream candidacy. Keep Android/Kotlin and iOS/Swift bridge files in their platform projects and access them through app-owned adapters.

### Risks
- `FitCore` and its `part` mixins expose many implicit state and persistence dependencies; forced package extraction can create a large API or change serialization. Start with pure logic and adapt one seam at a time.
- The same-named `sync` package has meaningful format and behavior differences. Keeping a fork-specific implementation may temporarily duplicate merge logic; parity tests and a documented delta are safer than silently changing archive compatibility.
- Package boundaries can become a new source of friction if contracts mirror the whole app. Keep contracts small, version the boundary through focused tests, and add no abstraction without a demonstrated feature need.
- Health, wearable, notifications, audio, and background behavior depend on native lifecycle and hardware. Package-level unit tests cannot establish device behavior; retain platform checks and mark hardware validation explicitly.
- GymMane evolves. This plan reduces merge surface and supplies a compatibility gate; it cannot promise conflict-free automatic updates or guarantee that GymMane accepts every proposal.

# Testing

### Validation Approach
- Capture the pinned GymMane baseline and current Jesselicious behavior before each feature moves. Preserve representative persisted JSON, backup, archive, and sync fixtures and compare old/new behavior at the adapter boundary.
- Run each package’s focused unit tests and static analysis, then the app’s focused widget/state tests and full Flutter suite after each feature family. Add an architecture test that rejects imports from feature packages into app-private `lib/state`, `lib/services`, or screen implementation paths.
- Verify package dependency direction, localization coverage, backup round-trips, record IDs, tracker opt-ins, and root app composition. Run Android build checks where available; iOS, Health Connect, Apple Health, BLE/watch, audio ducking, notifications, and background behavior require platform/device validation where available.
- For upstream compatibility, compare against the pinned source and rerun the documented tests after each adopted GymMane revision. Report environmental blockers and unverified hardware behavior rather than marking them passed.

### Key Scenarios
- Both GymMane-format and Jesselicious-format sync archives remain identifiable and merge according to their respective local-only, media, deletion, and conflict policies; older Jesselicious archives remain readable.
- Journal insight inputs honor mood/period enable switches and missing dates; derived values do not alter source entries or imply causation.
- Extracted workout/routine/catalog behavior preserves session restore, existing routine/workout JSON, custom-exercise matching, and existing routes.
- App-owned adapters preserve Health Connect/Apple Health permissions and opt-ins, wearable/source identity, notification action lifecycle, and native voice behavior.
- A package can be tested without initializing the global app state; app UI integration can still reach the current storage and platform services through the declared adapter.

### Test Changes
- Extend `packages/sync/test/merge_test.dart` and add package-specific tests with fixtures for upstream/Jesselicious format compatibility and intentional policy differences.
- Add focused package tests for each extracted pure feature and app adapter tests for serialization, opt-ins, missing/disabled data, and route/lifecycle integration.
- Add a dependency-boundary check for `packages/jesselicious_*` and `lib/features/`; retain existing tests rather than replacing them with package-only tests.
- Do not treat successful compilation as proof of hardware behavior; list any device-only acceptance checks that could not be run.

# Delivery Steps

### ✓ Step 1: Map feature ownership and compatibility baseline
A pinned upstream-to-fork ownership matrix identifies which Jesselicious changes can be isolated and what behavior must remain compatible.
- Compare the current checkout with GymMane revision `782a9960eac14ac7009f43ea1987556c5fada6d7` recorded in `gymmane_sync_handoff.md`.
- Classify each retained delta as shared/upstream-owned, Jesselicious-only, a shared-file adaptation, or a known gap; map its state, persistence, route, localization, and platform dependencies.
- Record package candidates, app-coupled boundaries, upstream proposal status, and existing tests in `docs/jesselicious-modularization.md`.
- Capture baseline fixtures for current persisted data, backups, sync, and representative feature behavior before extraction; do not relocate code in this stage.

### ✓ Step 2: Establish feature contracts and dependency boundaries
The app has a minimal contract layer that lets new modules be tested without importing its global state or private services.
- Add `packages/jesselicious_contracts/` for only the DTOs and ports required by the first extraction slices.
- Define the dependency rule: app composition may depend on feature packages; feature packages may depend on contracts, but not on `FitState`, `fit`, app-private storage, screens, or native files.
- Add thin `lib/features/<feature>/` adapter scaffolding and an architecture test that catches reverse dependencies.
- Keep `lib/state/fit_state.dart`, `FitCore`, and existing records in place until a specific extraction has a tested adapter and no serialization break.

### ✓ Step 3: Separate Jesselicious sync policy from GymMane’s package path
`packages/sync` remains compatible with GymMane while Jesselicious folder-sync identity and policy live behind a distinct package boundary with preserved behavior.
- Move Jesselicious-specific archive naming and schema/local-only policy into `packages/jesselicious_sync/`; align `packages/sync/` with the pinned GymMane package rather than carrying a product-specific replacement at the same path.
- Reuse the upstream merge API only if it can represent Jesselicious policy without changing GymMane behavior; otherwise isolate the necessary implementation and document that intentional duplicate until a generic upstream contract is available.
- Update the root path dependencies and app adapter while preserving the `jesselicious-auto-` archive identity and compatibility with existing Jesselicious archives.
- Extend sync tests with fixtures for both package contracts, old archive names, media/deletion behavior, and deterministic conflict resolution.

### ✓ Step 4: Extract local tracking and training-domain feature slices
Journal/tracker analysis and selected workout/routine/catalog additions are isolated behind package or feature APIs without changing current records or app flows.
- Extract pure journal-performance correlation from `StatsState` into a focused `packages/jesselicious_journal_insights/` module; adapt `GymNote`, workout sessions, enabled `MoodEntry`, and `PeriodEntry` through `lib/features/journal/`.
- Keep existing journal, mood, and period screens and persistence in the app host; preserve opt-ins, IDs, JSON fields, and non-causal insight wording.
- For workout/session/routine/exercise-catalog/progression differences found in Step 1, move standalone calculations and policies to named modules and keep coupled `FitState` mixins/screens in `lib/features/training/` adapters until contract tests prove safe extraction.
- Add focused unit and widget/regression tests for calculations, session restore, routine behavior, data round-trips, and upstream-owned flows that must not change.

### ✓ Step 5: Isolate platform-facing features and prepare upstream candidates
Health, wearable, voice, notification, and other retained platform-facing additions have explicit app adapters, and each extracted feature has a compatibility-tested contribution classification.
- Place Dart-side feature logic behind `lib/features/health/`, `lib/features/voice/`, or equivalent app adapters; keep existing Kotlin, Swift, Health Connect, Apple Health, BLE/Wear, alarm, and notification implementations in their platform-owned locations.
- Route permissions, opt-ins, source identity, callbacks, and lifecycle-sensitive operations through small contracts without letting packages bypass existing state or native bridges.
- For each module, document `upstream-ready`, `needs product-neutralization`, or `fork-only` status with its API, tests, and focused proposal notes; do not submit or push proposals without authorization.
- Run package tests, architecture checks, focused app tests, localization validation, the full Flutter suite, and available Android builds; list iOS/device-only checks and any blocked verification explicitly.

### ✓ Step 6: Adopt selected GymMane training behavior
The first implementation batch adopts four focused GymMane training improvements while preserving Jesselicious persistence, global defaults, and existing session behavior outside these seams.
- Add a history-detail action that creates a routine from a logged workout, retaining known exercise sets and ignoring exercises no longer in the library.
- Add backward-compatible per-routine, per-slot side settings with the existing global choice as the fallback.
- Keep an active workout and its rest timer running when the trainee parks it outside the session screen.
- Rank the trainee’s own active exercises ahead of built-in exercises in Similar suggestions.
- Add focused regression tests and update `gymmane_sync_handoff.md` with the adopted features and the pinned GymMane SHA; do not modify GymMane, push, or deploy.

### ✓ Step 7: Identify a bounded GymMane feature sync
The current upstream delta is classified at feature level, and the first sync batch is selected without a wholesale merge.
- Use the GymMane source ref `gymmane-sync/main` at `782a9960eac14ac7009f43ea1987556c5fada6d7`; leave the separate GymMane checkout and its untracked review artifacts untouched.
- Compare the source and Jesselicious behavior for creating routines from workout history, routine-specific side settings, rest continuing when leaving a session, and prioritizing the trainee’s own exercises in Similar results.
- Record the current shared-base divergence and exclude unrelated upstream-only features from this batch unless they are demonstrably small and compatible.

### ✓ Step 8: Port the selected training feature batch
Selected GymMane training behavior is adopted in Jesselicious with backward-compatible records and focused regression tests.
- Keep existing app entry points and Jesselicious adapters; change only the relevant training state, routine/session UI, and matching policy.
- Preserve older routine data and existing workout/session restore behavior when adding per-routine settings or history-based routine creation.
- Add targeted tests for each adopted behavior and its legacy-data or lifecycle edge cases.

### ✓ Step 9: Validate and record the sync
The adopted feature batch is checked against existing Jesselicious contracts and documented with its exact source revision and remaining verification gaps.
- Run focused tests, relevant package tests, static analysis, and diff checks where the installed tooling permits; do not claim device behavior without device validation.
- Update `gymmane_sync_handoff.md` with what was adopted, source SHA, compatibility decisions, and anything intentionally deferred.
- Preserve pre-existing `.codebase-memory` edits and all GymMane review artifacts; do not push or modify the GymMane checkout.