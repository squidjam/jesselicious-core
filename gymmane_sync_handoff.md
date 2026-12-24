# GymMane synchronization handoff

Status: **selected feature sync applied; validation incomplete; not pushed**.
No GymMane code was changed. This update adopts four bounded training behaviors
from the pinned source; it is not a wholesale merge of GymMane's changes.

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
  checkpoint `5a3a9a1`. At the start of this refresh, the feature branch was
  five commits ahead of local `main` (`8e46916`) and zero commits behind. These
  are local refs; nothing has been pushed.
- The old `main` worktree registration points to the missing
  `.worktrees/remove-scale-sdk` path. Its stale registration must be cleared
  before `main` can be safely fast-forwarded; no worktree files exist there.
- Preserve the local `.codebase-memory` changes and plan updates. The GymMane
  checkout has untracked `.archify/` review artifacts; leave them untouched.
- Do not deploy to or use a physical device without explicit authorization.
  Windows cannot compile the iOS app.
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
  Future-dated sessions are excluded. Both features have focused passing tests.

The initial commit also includes chart precision, recovery editing and refresh,
weekly-goal streak, voice cues, imported-cardio defaults, recovery timers and
other baseline adaptations. Do not treat this summary as an exhaustive list.

## Completed feature classification

### Present or substantially adapted

The feature inventory above is present in the Jesselicious branch as adapted
code, not as proof of upstream edge-case parity. In particular, health and
workout integrations, routes, workout imports, nutrition/progress views,
catalog additions, Wear support, seasonal UI, and folder sync have Jesselicious
implementations. Their hardware, data-integrity, and lifecycle limits remain
separate validation items below.

### Adopted in this sync batch

- **Create routine from workout history:** workout details now offer a localized
  action that creates an editable routine from known exercises and logged set
  values. A widget test covers the route and set data.
- **Routine-specific sided settings:** the routine model stores an optional
  per-slot `sd` map, and the editor/session use that choice for rep- and
  time-based exercises. Older routine JSON without `sd` remains valid and falls
  back to the existing global preference; copy/duplicate and slot removal keep
  the new setting coherent.
- **Parked sessions:** stepping out no longer pauses an active workout or
  cancels its rest timer. Returning restores the same session; a regression test
  checks the route and rest deadline.
- **Similar suggestions:** the trainee's own active custom exercises are ranked
  before built-ins, while archived custom exercises remain excluded.
- This batch is deliberately selective: no GymMane files were changed, and the
  wider 149-commit/988-path upstream delta was not merged. The optional `sd`
  routine field is additive; no existing logged-session record was rewritten.

### Still missing or materially different

- **Health features:** Health Connect nutrition export with explicit opt-in and
  safe edit/deletion behavior is not present. The blood-pressure page and its
  local/Health Connect readings are also not present; any later work needs
  careful health-category wording and must not imply a diagnosis.
- **Recovery and durable workout actions:** actionable recovery notifications
  and lock-screen controls are incomplete. Android workout notification
  actions do not yet have a demonstrated safe replay contract when the Dart
  process is absent or killed.
- **Configurable day boundary:** no equivalent user setting was found in the
  Jesselicious Dart/native sources reviewed. This remains a gap; it affects
  date grouping, stats, nutrition, reminders, widgets, Health Connect windows,
  and historical interpretation.
- **Progress, sharing, and presentation parity:** current muscle heatmaps,
  share cards, stickers, and medal effects do not establish parity with
  upstream's optional detailed muscle picker/breakdown, all share/sticker/video
  styles, or textured medal rendering/performance. Classify as partial pending
  design and platform review, not as a safe bulk port.
- **Training-log MCP server:** the upstream read-only MCP service is not found
  in Jesselicious' `server/` package. It is a separate product/security
  surface, not a dependency of the mobile app; evaluate auth, read-only
  enforcement, data minimization, and deployment before any implementation.

### Fork-specific or intentionally excluded

- Jesselicious branding, local storage/backup semantics, opt-ins, Health
  Connect/Apple Health and native bridges, and app-specific UI should remain
  overlays rather than being overwritten by upstream defaults.
- The legacy scale/openScale workflow is intentionally excluded from this
  branch. Keep manual weight entry and Health Connect weight reads; do not
  restore the standalone scale CSV/ZIP importer.
- The optional third navigation tab appeared in upstream history but was
  removed before the selected target revision; there is no latest-revision
  feature to port.
- Upstream Proxmox/self-host deployment adjustments are infrastructure-specific
  and should be assessed against Jesselicious' own `server/` and self-host
  contract, separately from mobile feature sync.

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

- This sync changed routine/session models, state, UI, tests, and this report.
  `git diff --check` passed. Focused Flutter tests and Dart analysis were
  attempted but could not run because Flutter and Dart are unavailable on
  `PATH`; system Gradle points to an invalid `JAVA_HOME`, and Windows cannot
  compile the iOS app. No device build or hardware test was run.
- The comparison is feature-level across the full 149-commit/988-path change
  set, with targeted source checks for the named workout gaps, weight precision,
  and MCP/day-boundary presence. It is not a line-by-line audit of every asset,
  translation, or source change.
- Folder sync still needs crash-durability, concurrency, migration, and real
  multi-device testing. `Store.setNote` does not await SharedPreferences writes,
  and old peers may reintroduce deletions; do not call the sync crash-safe.
- Notification action work needs durable acknowledgements, stable session/action
  identities, rejection of stale/repeated actions, and crash-window tests.
- Health Connect, BLE/headphone/watch behavior, Wear lifecycle, timed holds,
  nested safe-area sizing, and voice-language load/reset paths need their
  respective device or focused validation before release.
- Existing translations and generated localization warnings need review;
  assistant-authored text requires native-speaker review.
