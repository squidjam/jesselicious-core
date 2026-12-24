---
sessionId: session-261223-154006-fk81
---

# Requirements

### Overview & Goals
Deliver the requested work in sequence: verify the current announcer volume and music-duck behavior; establish that no Tuya/Silvergear APIs or SDKs are implemented; add journal context that relates training performance to existing mood and period data; remove the rejected scale integration; then perform a read-only GymMane comparison and recommend a sustainable compatibility-layer sync approach.

### Scope
- Keep the existing saved announcer slider at its honest native-TTS range of 10–100%. Do not display or promise 150%: both platform TTS bridges clamp to the native 0–1 range. Verify the setting reaches speech and that music ducking remains requested.
- Compute journal/workout/mood/period context locally and on demand from existing records. Preserve separate storage, existing entries, and current opt-ins; do not migrate or rewrite data. Describe observed associations, not medical causes or diagnoses.
- Verify there is no Tuya/Silvergear implementation or SDK dependency. Remove their remaining current-tree references as part of the final cleanup so those product names are absent from maintained source, docs, and tests.
- Remove standalone weight-only CSV and ZIP import support associated with the rejected scale workflow. Preserve manual weight entry, Health Connect, GymMane backup import, and unrelated workout imports/exports.
- Do not change weight-entry precision yet. After the upstream comparison, report whether GymMane already supports tenths of a unit; if not, leave precision changes as a separately approved follow-up.
- The final GymMane step is verification and design only: compare the handoff’s documented source revision and existing Jesselicious code, classify what remains, and propose compatibility-layer boundaries and a repeatable sync workflow. Do not port features, modify GymMane, push, or deploy.

### Out of Scope
- A software audio amplification pipeline above native TTS volume.
- Merging tracker records into journal records, changing tracker opt-ins, or adding cloud/third-party analytics.
- Implementing upstream features during the final comparison.

# Technical Design

### Current Implementation
- `lib/widgets/voice_sheet.dart` exposes a 10–100% slider. `lib/state/settings_state.dart` clamps and persists it; `lib/state/fit_state.dart` loads and backs it up. `android/.../VoiceBridge.kt` clamps TTS gain and requests `AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK`; `ios/Runner/Bridges/VoiceBridge.swift` clamps utterance volume and uses `.duckOthers`. `test/settings_test.dart` covers persistence, bounds, and backup behavior.
- `GymNote.date`, `MoodEntry.date`, `PeriodEntry.startDate`, and workout-session dates are independent. `MoodState` and `PeriodState` retain explicit enable switches. `StatsState.weekInsights` and `fit.homeInsight` already provide a derived-history pattern; `NotesScreen` currently renders journal notes without this context.
- `lib/services/workout_import.dart` contains standalone weight-only format parsing and `weightCsvFromZip`; `lib/screens/settings_screen.dart` dispatches that ZIP fallback and applies imported weights. The GymMane backup parser is separate and should remain. Current repository text references for the rejected device paths are concentrated in `docs/feature-implementation-roadmap.md` and the handoff, with related UI/test references; no device SDK/API implementation was found in the initial source scan.
- The current `main` checkout has existing staged and unstaged work in `gymmane_sync_handoff.md`, modified `.codebase-memory` artifacts, and an untracked `devtools_options.yaml`. Preserve these; do not reset, regenerate, or overwrite them incidentally.

### Key Decisions
- Retain native TTS and its 100% ceiling; verify that saved volume and music ducking pass through both platform bridges instead of adding a misleading 150% control.
- Derive same-day context and longer-term comparisons only when requested, using existing records and tracker enablement. Persist no derived results and make no schema or migration changes.
- Evaluate the user-selected compatibility-layer approach only after earlier work: compare upstream responsibilities and Jesselicious-specific overlays, then recommend boundaries and a repeatable sync workflow without implementing adapters in this task.

### Proposed Changes
Add an on-demand journal context/insights view using existing workout statistics as the calculation pattern. Present date-matched performance alongside available mood dimensions and cycle context, with quick routes to the existing tracker screens. Suppress tracker-derived context when its corresponding tracker is disabled, show no conclusions for insufficient data, and keep language non-causal. Remove standalone weight-only CSV/ZIP paths and their tests/UI while preserving unrelated imports. Scrub rejected product references from maintained documentation, including the handoff, with surgical edits that retain its useful comparison notes.

### Architecture Diagram
```mermaid
graph LR
  N[GymNote dates] --> S[On-demand StatsState join]
  W[Workout sessions] --> S
  M[Enabled mood entries] --> S
  P[Enabled period entries] --> S
  S --> J[NotesScreen context]
  J --> T[Existing tracker screens]
```

### File Structure
- Update in place as needed: `lib/widgets/voice_sheet.dart`, `lib/state/settings_state.dart`, `lib/state/fit_state.dart`, `android/app/src/main/kotlin/com/jesselicious/app/VoiceBridge.kt`, `ios/Runner/Bridges/VoiceBridge.swift`, and `test/settings_test.dart`.
- Journal integration: `lib/state/stats_state.dart`, `lib/screens/notes_screen.dart`, localization ARB catalogs under `lib/l10n/`, and focused tests such as `test/stats_totals_test.dart` plus journal widget tests.
- Scale cleanup: `lib/services/workout_import.dart`, `lib/screens/settings_screen.dart`, focused import tests, `docs/feature-implementation-roadmap.md`, and `gymmane_sync_handoff.md`. Audit `pubspec.yaml` and native dependency manifests; change them only if an actual rejected dependency is found.

### Risks
- Audio ducking depends on the platform and the media app honoring audio-focus/session requests; source-level checks cannot prove perceived loudness on every device.
- Mood and cycle records are sensitive. Opt-in state must gate their use and display; generated insights must not imply causation or provide medical advice.
- The handoff is already staged and further modified. Documentation cleanup must preserve its existing unrelated edits and comparison evidence.

# Testing

### Validation Approach
- Run focused Flutter tests for settings, tracker-derived calculations, journal rendering, and import behavior; run analysis and `git diff --check` after implementation.
- Verify Android/iOS bridge parameters statically and compile the relevant native targets where the environment permits. Actual mixed-audio behavior remains a device-level confirmation, not a claim based only on unit tests.
- After the cleanup, scan maintained source, tests, manifests, docs, and filenames for the removed vendor/integration terms; confirm no SDK dependency remains and unrelated backup/workout imports still work.
- Keep the final upstream comparison read-only and report its source revision, categorized feature findings, compatibility seams, unresolved validation gaps, and whether decimal weight precision already exists upstream.

# Delivery Steps

### ✓ Step 1: Verify announcer volume and audio ducking
The existing announcer setting is confirmed end-to-end at its supported 10–100% range, with music ducking retained on Android and iOS.
- Check the `voice_sheet.dart` slider, `SettingsState` clamping/persistence, and backup round-trip in `test/settings_test.dart`.
- Verify `VoiceBridge.kt` and `VoiceBridge.swift` receive the saved volume and retain their current music-duck requests.
- Fix only a demonstrated wiring or persistence defect; do not add a 150% control that native TTS cannot honor.

### ✓ Step 2: Verify Tuya and Silvergear are not implemented
No Tuya/Silvergear API or SDK implementation or dependency is present in maintained runtime code and manifests.
- Search Dart, Android/iOS native sources, dependency manifests, and generated dependency metadata for implementation or SDK references.
- Remove any executable integration or dependency if the broader check finds one; current source search found only planning/documentation references.
- Leave documentation scrubbing for the later scale-cleanup stage to preserve the user’s requested order.

### ✓ Step 3: Add on-demand journal performance context
The journal presents locally derived context relating workout performance to available mood and period records without changing stored entries.
- Extend the existing derived-insight pattern in `StatsState` and render date-specific summaries/insights in `NotesScreen`.
- Read existing `GymNote`, workout-session, `MoodEntry`, and `PeriodEntry` records only when the view is requested; gate mood and cycle inputs by their existing enable switches.
- Add quick navigation to current mood/period screens, localized copy, and focused tests for date matching, missing/disabled data, and non-causal language.
- Do not add a new persisted record, migrate data, or infer medical explanations.

### ✓ Step 4: Remove standalone scale imports and references
Standalone weight-only CSV/ZIP import and its product-specific references are removed while unrelated weight and workout flows remain intact.
- Remove the weight-only format/parser and `weightCsvFromZip` fallback from `workout_import.dart` and its dispatch in `settings_screen.dart`.
- Update related tests/UI while preserving manual entry, Health Connect, GymMane backup ingestion, and unrelated workout import/export behavior.
- Scrub rejected vendor and scale-integration names from `docs/feature-implementation-roadmap.md`, `gymmane_sync_handoff.md`, maintained code, tests, manifests, and file names as applicable; preserve all other staged and unstaged handoff content.
- Defer tenths-of-a-unit weight entry until the upstream check determines whether GymMane already provides it.

### ✓ Step 5: Assess GymMane compatibility-layer sync strategy
A read-only comparison produces a categorized upstream gap report and a practical compatibility-layer/sync recommendation, with no features ported.
- After the earlier stages, inspect the GymMane source and the current handoff’s documented revision; use the documented comparison baseline unless the user later requests a newer source revision.
- Classify upstream changes against current Jesselicious code as present, missing, fork-specific, or requiring risk/validation review.
- Recommend stable adapter boundaries and a repeatable update workflow that preserves Jesselicious-only behavior; do not edit the GymMane repository or implement those adapters.
- Report whether decimal weight entry is already upstream or belongs in a separately approved follow-up.