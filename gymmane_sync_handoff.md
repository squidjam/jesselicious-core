# GymMane synchronization handoff

Status: **in progress; not ready to commit or push**. This document records the
state on 2026-12-19 so work can resume after an interruption.

## Scope and working location

- This task is a read-only comparison of the documented GymMane revision and a
  recommendation for a sustainable compatibility-layer sync workflow. Do not
  port upstream features until a separate implementation task is approved.
- Work in the primary Jesselicious checkout and preserve its pre-existing
  changes. Keep GymMane read-only.
- GymMane at `C:\Projects\GymMane` is **read-only**. Do not use Git there;
  inspect source files or the Jesselicious ref `gymmane-sync/main`.
- The compared GymMane revision is
  `782a9960eac14ac7009f43ea1987556c5fada6d7`, also represented by
  `gymmane-sync/main`. The shared baseline was
  `de325c94d4bb5bcc8461bb52754b66494a2c229c`. Confirm whether the user
  requests a newer source revision before changing this comparison.
- Local `main` contains initial sync commit `8e46916`, one commit ahead of the
  **last-fetched** `origin/main`. Extensive subsequent changes are
  uncommitted. No push has been authorized for this sync.
- Preserve unrelated untracked `assets\docs\context\` and
  `jesselicious.code-workspace`.
- Do not deploy to or use a physical device without explicit authorization.
  Windows cannot compile the iOS app.
- The target codebase-memory index was last indexed at 2026-12-19 14:01:22 UTC
  and is stale. Prior reindexing changed tracked `.codebase-memory` artifacts;
  protect those artifacts and verify current source before relying on it.

## Implemented or substantially adapted

These are implementation claims, not a claim that hardware behavior or all
upstream edge cases have been verified.

- Heart rate: BLE strap, watch and LibrePods integrations; separately opted-in
  daily and workout heart metrics via Health Connect or Apple Health.
- Workouts: repeatable timed holds with separate side targets; routine-specific
  sided settings including repeated slots; independent voice language;
  warm-up-aware previous summaries; final-set cue handling; parking a workout
  without pausing its clock or rest; session continuation preserves health,
  route, deload and check-in data.
- Routines: selective saving of workout changes; create a routine from a past
  workout; full-library alternate selection; automatic muscle arrangement and
  superset pairing with guarded undo; routine-editor muscle map; pinned
  exercise filters; stopwatch; repeated rotation routines.
- Exercise catalog: 44 upstream-only exercises and artwork, bringing the
  built-in catalog to 515; aliases, progression chains, timing and equipment
  metadata; Russian and Ukrainian catalogs; three detailed calisthenics
  programs. New exercise-provider matches remain explicitly unassessed.
- Imports and routes: Flex/Flexify CSV, Flex SQLite/ZIP, Hevy shared text,
  bounded GymKeeper Realm/ZIP import, StrongLifts time handling, FIT/Zepp,
  mixed GPX/FIT files and bounded archives;
  duplicate comparison and ambiguous legacy timestamp confirmation. Route
  traces, splits, personal bests, browser, monthly totals and an opt-in route
  sticker are present.
- Health Connect: opted-in workout import with stable source identities and
  deletion-aware seen IDs; separately opted-in estimated exercise-segment
  export with 30-day backfill. Segment times are estimates, not measurements.
- Nutrition and progress: supplement schedule history and ordering; quick-food
  saving; weight history, averages and deletion confirmation; editable
  progress-photo notes; muscle-radar heat colors and relative intensity; 21
  additional nutrition, distance, long-term and seasonal medals.
- UI and settings: keyboard-first numeric entry; AI-feature visibility toggle;
  overflow fades and status-bar/keyboard-aware sheet sizing; recovery enabled
  for new installs while legacy settings remain unchanged; headphone alert
  warm-up with cancellation safeguards; translated strings in 22 ARB catalogs.
- Wear: exercise-note sync, weight wheels, ambient lifecycle overlay and
  ongoing workout activity with native bridge and retry/reconciliation.
- Folder sync: deletion-aware ledger and tombstones, legacy merge, foreground
  sync and preservation of device-local settings. Durability is not yet proven.
- Most recent additions: progress muscle-map readouts link to the filtered
  exercise library for week, recovery and untrained views; conflicting
  library filters are cleared. Activity explanations and an optional
  workout-derived activity suggestion appear in profile and calorie calculator.
  Future-dated sessions are excluded. Both features have focused passing tests.

The initial commit also includes chart precision, recovery editing and refresh,
weekly-goal streak, voice cues, imported-cardio defaults, recovery timers and
other baseline adaptations. Do not treat this summary as an exhaustive list.

## Confirmed missing or incomplete

1. Health Connect nutrition export, including safe edit/deletion handling and
   an explicit opt-in.
2. Blood-pressure page, including local and Health Connect readings. Review
   health-category wording carefully; do not present low readings as inherently
   normal without assessment.
3. Actionable recovery notifications and lock-screen controls.
4. Workout notification persistence and safe action replay after process
   death. Android currently cancels the notification when Dart is absent.
   The upstream implementation is reference material, not proof of safe
   exactly-once replay. Verify session identity, stale actions, ordered and
   repeated actions, durable acknowledgement and crash windows.
5. Additional upstream share/sticker styles, trained-muscle visuals and video
   sharing. Compare privacy, platform support and device behavior.
6. Medal rendering parity and celebration performance: upstream textured
   rendering, prewarming, frame rebuilds, resource disposal and stale work
   need assessment while preserving Jesselicious branding.
7. Startup performance: assess dependencies and measure before parallelizing
   initializers. The current startup is sequential; `Store.init()` sets the
   SharedPreferences prefix before accessing preferences. No startup or
   notification-replay changes were made during the latest investigation.
8. Complete the upstream change-set classification, including remaining
   `08a6cb3` and `2b64a41` workout changes. The session SQL feature tracker
   was **selected and non-exhaustive**, and is not a permanent source of truth.

## Areas requiring comparison before classification

- Configurable day boundary and its effects on statistics, nutrition,
  reminders, widgets, native code and migration.
- Detailed muscle tracking, resizable/transparent home widgets, seasonal
  celebration and year recap, and GymMane weight-entry precision behavior.
- Read-only MCP training-log server and its deployment/security contract.
- Onboarding/profile behavior, workout note and number presentation, watch
  distribution/documentation, catalog artwork updates and translations.
- GymMane's configurable third navigation tab was introduced and then
  removed; it is absent from the compared latest checkout.

## Validation and known risks

- Last full Flutter suite: **1,619 passed, 3 skipped**. It predates the final
  notification action fix and the newest muscle navigation/activity work.
  Those changes passed focused suites separately.
- Standalone `packages\sync` tests: **14 passed**.
- Latest focused library/progress navigation tests and calculator/profile
  activity-guidance tests passed. Focused `flutter analyze --no-fatal-infos`
  passed with existing informational deprecation/style diagnostics.
- Localization generation succeeded, with existing ICU and untranslated-key
  warnings. New activity keys and `{level}` placeholder were checked in all
  22 catalogs. Assistant-authored translations need native-speaker review.
- `git diff --check` passed, with existing CRLF warnings.
- Earlier Android debug build passed before the latest UI changes. Real
  Health Connect, headphone, watch and other hardware behavior is unverified.
- GymKeeper tests use synthetic fixtures, not a real backup. Folder sync needs
  crash-durability, concurrency, migration and real multi-device testing;
  `Store.setNote` does not await SharedPreferences writes, and old peers may
  reintroduce deletions. Do not describe it as proven crash-safe.
- Review sheet height with nested safe areas, Wear lifecycle, timed holds and
  voice-language load/reset paths for additional edge cases. Voice-language
  state exists in both settings and the localization global.

## Resume sequence

1. Recheck worktree status and this handoff; preserve all existing changes.
2. Continue source-versus-target classification and document the compatibility
   boundaries and repeatable sync workflow. Do not port features during this
   comparison.
3. Resolve the data-integrity and lifecycle risks above; retain explicit
   hardware and iOS limitations until they can be verified.
4. When all requested sync work is complete, regenerate localizations and run
   targeted analysis, `git diff --check`, the full Flutter suite, standalone
   sync tests from `packages\sync`, and an Android debug APK build. Do not run
   Flutter commands concurrently; they share the SDK cache.
5. Report remaining unverified behavior and obtain authorization before
   deploying or pushing. Do not commit incomplete work as a completed sync.
