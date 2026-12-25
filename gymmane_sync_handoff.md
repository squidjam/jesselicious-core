# GymMane synchronization handoff

Status: **sync execution in progress; current Jesselicious batch is uncommitted and not deployed**.
The target starts at `3edb4a4` on `feat/journal-device-cleanup-gymmane-sync`;
this batch adds the shared sheet-scroll primitive, ruler input modes, and the
Android workout-video/Instagram Story source port. GymMane remains read-only;
the remaining upstream gaps and device-validation limits are listed below.

The comparison uses the fixed GymMane revision below. It covers 149 commits and
988 changed paths (77,029 insertions and 4,146 deletions) at the feature-area
level; it is not a line-by-line audit of every changed path.

## Scope and working location

- This update ports a selected feature batch after the documented comparison;
  the rest of the upstream delta remains subject to separate review.
- Work in the primary Jesselicious checkout and preserve its pre-existing
  changes. Keep GymMane read-only.
- GymMane at `C:\Projects\GymMane` was inspected read-only. Do not modify its
  source checkout or its untracked review artifacts.
- The compared GymMane revision is
  `782a9960eac14ac7009f43ea1987556c5fada6d7`, also represented by
  `gymmane-sync/main`. The shared baseline was
  `de325c94d4bb5bcc8461bb52754b66494a2c229c`. Confirm whether the user
  requests a newer source revision before changing this comparison.
- The selected training batch is committed as `55f28af` on
  `feat/journal-device-cleanup-gymmane-sync`, following the modularization
  checkpoint `5a3a9a1`. At refresh start, the feature branch was five commits
  ahead of local `main` (`8e46916`). Local `main` was fast-forwarded to
  `fc8e666` for the comparison; the final handoff update is also being kept on
  both local branches. The last fetched `origin/main` remains `7df3e4f`; no
  fetch or push was done.
- At comparison snapshot `fc8e666`, local `main` had 41 commits not in GymMane,
  while pinned GymMane had 149 commits not in local `main`. This is a broad
  feature divergence, not a clean merge or a line-by-line parity result.
- The stale registration for the missing `.worktrees/remove-scale-sdk` path
  was cleared so local `main` could be advanced; no files existed at that path.
  The GymMane checkout still has untracked `.archify/` review artifacts; leave
  them untouched.
- A visual home-screen comparison of the already-installed apps was performed
  at the user's request. The new APK was not installed and no video/Story
  export was launched; seek explicit approval before either action. Windows
  cannot compile the iOS app.
- The pinned source revision and direct source inspection are authoritative;
  indexed graph data is only supporting context. Do not regenerate or overwrite
  the pre-existing `.codebase-memory` changes.

## Implemented or substantially adapted

These are implementation claims, not a claim that hardware behavior or all
upstream edge cases have been verified.

- Heart rate: BLE strap, watch and LibrePods integrations; separately opted-in
  daily and workout heart metrics via Health Connect or Apple Health.
- Workouts: repeatable timed holds with separate side targets; independent
  voice language; warm-up-aware previous summaries; final-set cue handling;
  session continuation preserves health, route, deload and check-in data.
- Routines: selective saving of workout changes; full-library alternate
  selection; automatic muscle arrangement and superset pairing with guarded
  undo; routine-editor muscle map; pinned exercise filters; stopwatch;
  repeated rotation routines.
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
  Future-dated sessions are excluded. Both features have focused regression
  tests; this comparison did not rerun them.

The initial commit also includes chart precision, recovery editing and refresh,
weekly-goal streak, voice cues, imported-cardio defaults, recovery timers and
other baseline adaptations. Do not treat this summary as an exhaustive list.

## Branch changes since the earlier comparison

- **Added/adopted:** routine creation from logged workouts, per-routine/per-slot
  side settings, parked workouts that keep the rest timer running, and Similar
  ranking that leads with the trainee's active custom exercises.
- **Kept isolated:** the on-demand journal/performance context and the internal
  `jesselicious_contracts`, `jesselicious_journal_insights`,
  `jesselicious_training`, and `jesselicious_sync` boundaries. Existing journal,
  mood, and period entries remain separate and retain their opt-ins.
- **Removed intentionally:** standalone weight-only CSV/ZIP import. Manual
  weight entry, Health Connect weight reads, app backups, and unrelated workout
  imports remain. The rejected scale workflow is not a GymMane sync candidate.

## GymMane feature sync matrix

The status column describes the current local `main` after the fast-forward.
“Yes” means the behavior is present as a Jesselicious adaptation, not that every
upstream implementation detail is identical. “Partial” means a related feature
exists but the upstream behavior or lifecycle contract is not fully matched.
The comparison is feature-level, not a line-by-line certification of all 988
paths changed since the common baseline.

| GymMane feature | Synced in current branch? | Plan for missing or partial work |
| --- | --- | --- |
| Create a routine from a logged workout (`08a6cb3`) | **Yes** | Keep the history-detail action and test that unknown/removed exercises are skipped while logged set values survive. |
| Routine-specific, per-slot side settings (`2b64a41`) | **Yes** | Keep optional `sd` data additive; legacy routine JSON falls back to the existing global setting. Test copy, duplicate, and slot removal. |
| Keep a parked workout and rest timer running (`2b64a41`) | **Yes** | Preserve the current session lifecycle and rest deadline; retain the park/return regression test. |
| Prioritize active custom exercises in Similar (`2b64a41`) | **Yes** | Keep archived custom exercises excluded and preserve the ranking regression test. |
| Advanced progression: top sets, pyramids, 5/3/1, and custom warm-up ramps (`88f635c`, `d00a9a4`) | **No** | The current training package has manual, linear, double-progression, volume, and AMRAP rules, but not these GymMane modes. Compare rule semantics first; add portable calculations to `jesselicious_training`, then adapt routine/session UI without changing old serialized plans. Add calculator and legacy-round-trip tests. |
| Remaining routine, session, and exercise-catalog additions | **Partial / adapted** | Many catalog entries, progression chains, timing/equipment metadata, filters, and routine tools are present. For each new upstream batch, diff stable exercise IDs and fields, add only missing upstream records, preserve custom IDs/aliases, and validate artwork and localization separately. |
| Workout imports, route tracking, and cardio support | **Mostly present** | FIT/Zepp, Flex, Hevy, bounded GymKeeper imports, route data, and related views exist. Keep each importer independent; test real-format fixtures and archive bounds before accepting parser changes. Do not revive the removed weight-only CSV/ZIP path. |
| Health Connect workout/metric exchange and exercise-segment export | **Mostly present** | Jesselicious has opted-in workout/metric import, stable source identities, weight reads, and exercise-segment export. Preserve permission/opt-in gates, source IDs, deletion handling, and estimate labeling through the health adapter; validate on device. |
| Send meals/nutrition to Health Connect (`eb6320f`) | **No** | Add only behind the existing health adapter and an explicit opt-in. Define stable record identity and edit/deletion behavior first; cover permission denial, duplicate writes, corrections, and deletion before a platform rollout. |
| Blood-pressure data and GymMane's dedicated pressure screen (`b132f1a`) | **Partial; data path exists** | Local manual measures and Health Connect blood-pressure import already exist, but the upstream dedicated screen is not present. Compare its navigation and visualization, reuse current records/imports rather than duplicating them, and review health wording with no diagnostic claims. |
| Recovery-timer lock-screen actions (`f0cb3ed`) | **Partial** | Rest/recovery timers exist, but full actionable notification parity is not established. Route actions through the app-owned notification adapter, preserve permissions and session identity, and test expiry, stale actions, and Android/iOS lifecycle differences. |
| Workout notification survives process death with safe pause/resume (`02f494f`, `364fb65`) | **No proven safe replay** | Before porting, define durable action IDs, acknowledgements, idempotent replay, stale-session rejection, and crash-window behavior in native/app adapters. Add process-death and repeated/out-of-order action tests; do not treat a visible notification as proof of safe replay. |
| Configurable time when a training day starts (`cdc3a03`) | **No** | Introduce a small day-key policy and keep persisted timestamps unchanged. Route stats, nutrition, reminders, widgets, and Health Connect date windows through it only after cross-feature and daylight-saving tests; avoid scattered local-midnight edits. |
| Detailed muscle selection/breakdown (`32f0754`, `71ca846`) | **Partial** | Muscle maps, heat colors, and filtered readouts exist; parity with the searchable detailed picker and breakdown is not confirmed. Compare the DTO/data model first, then add a separate UI slice and tests without replacing existing muscle statistics. |
| Widgets: resize, transparent background, blur, One UI behavior (`3ef9224`, `6c5d637`, `18d780d`, `d019840`) | **Partial** | Home/nutrition widget bridges exist, but visual and launcher-resize parity is not certified. Diff provider capabilities and native layouts; retain Jesselicious data/branding, then test Android launchers and widget refresh lifecycle. |
| Workout share cards/sticker editor and rendered MP4/Instagram Story (`89e59b1`, `6f72571`) | **Video/story ported; device validation pending** | Kept Jesselicious' independent PNG editor and added animated MP4 capture plus Android save/Story adapters in `lib/features/workout_video_share/`. Protocol tests cover frame order, progress, failure, and cancellation; an Android build passes. Verify actual codec output, gallery playback, Instagram Story handoff, and export performance on device before claiming runtime parity. |
| Profile/onboarding, exercise notes, number presentation, and localization polish | **Mostly present; not exhaustively audited** | Profile data, onboarding, workout notes, and many translated catalogs exist. Review individual upstream changes by screen/key, keep Jesselicious navigation and branding, and merge translation changes without replacing local strings wholesale. |
| Ruler input modes and switching kg/lb in workout load picker (`0d0efcb`, `a1d733a`) | **Ported; device validation pending** | Added `RulerUnit`, saved typed-first mode, and unit conversion to the shared picker; workout reps and loads opt in. Focused tests cover conversion and mode switching; verify the UI and session persistence on device. Bodyweight entry remains unchanged at 0.1-unit increments. |
| Fading sheet scroll affordance (`11f1846`) | **Partial; reusable component present** | Ported `SheetScroll`/`ScrollFade` into `lib/widgets/ui_kit.dart` and adopted it in `AppSheet` and `share_sheet.dart`; additional direct GymMane call sites still need review. Focused tests cover non-overflow and scrolling content. This does not establish a performance improvement; compare frames on-device before making that claim. |
| Wear OS, watch workout activity, and heart-rate integrations | **Present/adapted; device parity unverified** | Watch links, workout activity, notes, weight controls, BLE/Health integrations exist. Preserve source identity and retry/lifecycle contracts; verify with supported devices before claiming parity. |
| Shared-folder synchronization with deletions (`d759999`) | **Present/adapted; durability unverified** | Keep GymMane-compatible `packages/sync` separate from Jesselicious archive identity/policy in `packages/jesselicious_sync`. Before accepting upstream changes, test crash durability, concurrent edits, tombstones, older peers, and backup round-trips. |
| Read-only training-log MCP server (`9d98080`) | **No** | Treat it as a separate optional server, not mobile sync. Before implementation, review authentication, strict read-only enforcement, data minimization, rate limits, and deployment exposure; add security and authorization tests. |
| Proxmox installer architecture detection (`76228f7`) | **Not a mobile feature** | Review separately against Jesselicious `server/` and self-host deployment requirements; do not mix infrastructure changes into the Flutter sync batch. |
| Manual bodyweight entry in tenths | **Yes** | Both projects already use 0.1-unit steps. Keep this separate from workout-load increments and do not add a precision migration. |
| Standalone scale-export/import workflow | **Intentionally excluded** | Keep the weight-only CSV/ZIP importer removed; preserve manual weight entry and Health Connect reads. Do not restore this workflow while syncing unrelated importers. |
| Jesselicious journal/mood/period context | **Fork-only overlay, not a GymMane gap** | Keep on-demand analysis in `jesselicious_journal_insights`; retain separate records and opt-ins. Propose only a product-neutral insight contract upstream, not Jesselicious persistence or sensitive-data assumptions. |

The third navigation tab appeared in upstream history but is absent from the
pinned target revision, so it is not a sync item.

### Sync policy classification

This applies the current base-first rule to the `v2.5.0..v2.9.0` comparison:

- The source and target both changed 229 of the same paths (GymMane changed 988
  paths; Jesselicious changed 1,766 since the common baseline). This is only a
  path-overlap measure, not a reason to overwrite those files. Generated
  localization accessors, branding, app identity, and deliberate privacy/data
  changes must be reviewed separately.
- **Refresh shared base, then restore only incidental local edits:** begin with
  shared files whose Jesselicious delta is small relative to GymMane's change.
  Hunk review of `lib/screens/share_sheet.dart` (2 changed Jesselicious lines
  vs. 303 upstream), `lib/screens/moments_screen.dart` (2 vs. 872),
  `lib/widgets/ruler_picker.dart`, `lib/widgets/medal.dart`,
  `lib/services/quick_tiles.dart`, and the Android widget layout found
  deliberate Jesselicious branding, palette, and channel-name changes—not safe
  candidates for wholesale restoration. Apply GymMane's missing shared behavior
  while carrying those intentional hunks forward; inspect any other low-churn
  path separately before removing a local change. Defer analyzer/configuration
  churn.
- **Keep as Jesselicious overlays:** preserve journal/mood/period analysis in
  `packages/jesselicious_journal_insights` and its contracts; retain
  Jesselicious identity, food-scanner privacy, and Health Connect opt-ins. Use
  existing feature packages/adapters where their API is stable. Do not extract
  unrelated code merely to create packages.
- **Port missing or incomplete upstream behavior after the base refresh:**
  advanced progression/warm-up modes, meal export to Health Connect, the
  dedicated blood-pressure screen, configurable training-day start, the
  detailed muscle picker, widget presentation parity, annual/seasonal/3D
  presentation, and safe notification replay need feature-specific ports or
  completion. Keep stable calculations in `jesselicious_training` where they
  fit its contract; use focused platform adapters for native behavior.
- **Share/video port status:** Jesselicious retains its substantial PNG editor
  and now adds frame animation, `video_export.dart`, Android `VideoBridge`, and
  the Instagram Story bridge under `lib/features/workout_video_share/`. The
  source is ported; actual device encoding, playback, and Story handoff still
  need verification. Do not replace the Jesselicious editor with GymMane's
  larger screen.
- **Ruler utility follow-up:** GymMane's `RulerUnit` / typed-input preference
  is a cross-cutting shared picker feature (`0d0efcb`, `a1d733a`), not a small
  visual hunk. Port only after the preference is given a Jesselicious-owned
  persistence contract; preserve the current 0.1 bodyweight increment.
- **Keep present/adapted behavior and validate rather than re-porting blindly:**
  routine/session adaptations, import/route flows, health/watch integrations,
  widgets, and folder sync are listed above; hardware parity and folder-sync
  durability remain unverified.
- **Live home-screen cross-check:** on the connected Samsung, the installed
  GymMane home shows routine/week/steps/activity cards; Jesselicious retains
  that shared structure and adds weight, mood, period, and readiness cards.
  Treat those added cards as intentional Jesselicious overlays. GymMane's Steps
  Today card still has a visible outline, so the earlier removal of the default
  `SoftCard` border does not imply that every explicit upstream border should
  be removed. The installed APK's exact source SHA was not verified, and this
  visual comparison is not a performance benchmark.
- **Keep excluded/separate:** do not restore Tuya/Silvergear or openScale and
  weight-only CSV/ZIP import. Treat the MCP server and Proxmox work as separate
  security/infrastructure reviews, not mobile feature ports.

### Current batch validation

- `flutter gen-l10n` completed successfully for the new localized labels.
- `flutter test --no-pub`: 1,489 passed, 3 skipped.
- `flutter analyze --no-pub --no-fatal-infos`: exit 0, no errors, 188 deferred
  informational diagnostics.
- `flutter build apk --debug --no-pub` succeeded. Existing Kotlin Gradle Plugin
  notices remain for `app_settings`, `file_picker`, `home_widget`, and
  `share_plus`; the build also emitted a `medal.frag` shader warning.
- `git diff --check` passed. No APK was installed; video codec, gallery playback,
  Instagram Story handoff, and ruler controls remain device-unverified.

### Weight precision

No precision follow-up is needed. Both current Jesselicious and the selected
GymMane revision's `lib/screens/progress_screen.dart` log manual bodyweight
with a one-decimal display and a `RulerPicker` step of `0.1` in the selected
unit. The workout-load increments in `FitCore` are a separate setting and do
not limit manual bodyweight precision. Health Connect reading remains a
separate input path.

## Compatibility boundaries and recommended sync workflow

Keep the common workout/domain core close to GymMane and isolate fork behavior
behind narrow, tested boundaries:

- **Persistence and backup adapter:** map shared domain records to Jesselicious
  local storage and backup formats; preserve migrations, stable IDs, opt-ins,
  tombstones, conflict resolution, and device-local preferences.
- **Health/device adapters:** own Health Connect, Apple Health, BLE/watch data,
  permissions, source identities, deduplication, deletion, and platform-specific
  capability checks.
- **Platform services:** wrap notifications/actions, background execution,
  audio/TTS, routing, media, and sharing so upstream UI/state changes do not
  bypass Jesselicious lifecycle and safety contracts.
- **Fork UI overlay:** keep branding, navigation, translations, and explicitly
  fork-only or rejected features out of shared upstream logic where possible.
  Avoid a broad abstraction layer over ordinary shared widgets or workout
  calculations; add an adapter only at a real persistence/platform seam.
- **Existing feature boundaries:** keep small pure contracts in
  `packages/jesselicious_contracts`; isolated calculations in
  `packages/jesselicious_training` and `packages/jesselicious_journal_insights`;
  and UI/state integration in app-owned `lib/features/` adapters. `FitState`,
  existing records, and persistence remain host-owned until a tested boundary
  exists.
- **Sync packages:** keep `packages/sync` compatible with GymMane and keep
  Jesselicious archive identity/schema policy in `packages/jesselicious_sync`.
  Test both archive contracts; do not make GymMane's shared package path carry
  fork-specific archive behavior.

For each update batch: pin the GymMane source SHA; compare from the last accepted
SHA and group changes by feature; classify each group as present, missing,
fork-specific, or risk/validation review; merge clean shared-core changes and
keep selected feature adaptations in small, separate commits; resolve conflicts
through the adapter contracts rather than editing Jesselicious storage or
platform behavior into upstream code; run focused contract/migration/import
tests, localization checks, analysis, the full Flutter suite, and Android
build; then run the relevant hardware checks and record the source SHA, accepted
commits, rejected features, conflict resolutions, and outstanding risks. Do not
push or deploy until reviewed and explicitly authorized.

## Validation status and remaining risks

- This assessment changed documentation and plan status only. No tests, Dart
  analysis, full Flutter suite, Android build, or device checks were run for
  this refresh. Prior attempts found Flutter/Dart unavailable on `PATH`, so no
  test assertions are claimed here. Windows cannot compile the iOS app.
- Regression tests for the four adopted behaviors are present, including
  legacy routine JSON and session lifecycle cases, but were not executable in
  this environment. Do not describe this refresh as a newly passing test run.
- **Follow-up build validation (2026-12-24):** Resolved the app compilation
  blockers and added the missing translated `close` label. The full Flutter
  suite passed 1,465 tests with 3 skipped; analysis completed without
  warning/error-level findings (185 info-level lints remain); and the Android
  debug APK built successfully. Installation and device checks remain pending
  at the user's request; wireless ADB has not been paired.
- The comparison is feature-level across the full 149-commit/988-path change
  set, with targeted source checks for the named training gaps, Health Connect
  nutrition export, pressure screen, day-boundary setting, progression methods,
  and MCP server. It is not a line-by-line audit of every asset, translation,
  or source change.
- Folder sync still needs crash-durability, concurrency, migration, and real
  multi-device testing. `Store.setNote` does not await SharedPreferences writes,
  and old peers may reintroduce deletions; do not call the sync crash-safe.
- Notification action work needs durable acknowledgements, stable session/action
  identities, rejection of stale/repeated actions, and crash-window tests.
- Health Connect, BLE/headphone/watch behavior, Wear lifecycle, timed holds,
  nested safe-area sizing, and voice-language load/reset paths need their
  respective device or focused validation before release.
- **Localization follow-up (2026-12-24):** The audit against GymMane
  `782a9960eac14ac7009f43ea1987556c5fada6d7` started with 4,584 missing
  locale/key entries across 21 non-English catalogs, including 209 distinct
  keys used in UI code. Matching shared copy was aligned where appropriate;
  68 shared entries each were reused in German, Portuguese, and Ukrainian.
  Remaining Jesselicious-specific user-facing messages were translated across
  the supported catalogs. `flutter gen-l10n` now reports no untranslated
  messages and no Russian/Ukrainian ICU-overlap warnings.
- The pending and nutrition-beta exemption lists were removed; no untranslated
  user-facing keys remain exempted. The i18n test checks complete catalog
  coverage instead of subtracting those lists.
- Localization validation passed: 30 focused i18n tests and the full Flutter
  suite (1,480 passed, 3 skipped); `git diff --check` passed. Assistant-authored
  translations still require fluent-speaker review; no reviewer signoff is
  claimed.
- Analyzer and plugin notices remain deferred for the next GymMane sync review.
  The latest recorded analysis had 185 info-level findings and no warning- or
  error-level findings; Android Kotlin notices remain for `app_settings`,
  `file_picker`, `home_widget`, and `share_plus`. No analyzer suppressions,
  broad Flutter API migration, or local `home_widget` fork was introduced.
