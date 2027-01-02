# Jesselicious Feature Implementation Roadmap

**Last reviewed:** 2026-12-08
**Purpose:** Record feature decisions and progress across sessions. This is the default working plan until the user changes it; it does not authorize committing or merging without the agreed review.

## Decision Rules

1. Prefer existing Jesselicious capabilities and better-developed source implementations with relevant tests over the untested, unverified WebStorm prototypes. Source tests are evidence of maturity, not proof that a port works; verify the exact source and tests when starting each slice.
2. Extend Jesselicious natively. Preserve its UX, branding, data model, local storage, and existing workflows. Compare behavior and contracts rather than copying entire projects or broad WebStorm diffs.
3. Keep the core app useful offline and private by default, but do not describe Jesselicious itself as strictly no-network. Connected features are allowed when the user explicitly opts in, receives a clear disclosure, and can continue without the feature. Camera, sensitive tracking, network access, and external AI must never be activated silently.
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
| Voice-announcer audibility | Fix the user-visible defect first: the TTS volume is too quiet over even low-volume music and has no independent control. | Existing Android/iOS native VoiceBridge, VoiceCoach settings sheet, rest-audio audio-focus pattern, Count for me/OpenHIIT cue-ducking patterns | **Highest priority** |
| Prioritized home insight | Extend existing `weekInsights`; do not create a second analytics engine. | Jesselicious rules; GymCoach prioritization as a product reference | Done |
| Data-grounded coaching debrief | Combine GymCoach's debrief and WebStorm progress/workout AI concepts into one optional coaching flow. Start with deterministic facts and no provider. | GymCoach's more developed coaching patterns; Jesselicious session and recovery data | Done |
| Constrained plan generation | Combine program builder and AI routine-generation ideas into one validated draft workflow, with manual composition first. | Endurance Coach's template/schema validation and GymCoach's draft/validation patterns; existing Jesselicious routines | Done: single-routine draft |
| Training/rest-day nutrition | Extend existing nutrition goals and meal plans, not a second planner or food database. | Jesselicious nutrition; AI Fitness Planner as a coordination reference | Done |
| Safe backup/import preflight | Add bounded archive inspection, preview, duplicate reporting, and limits around existing import/restore flows. | Jesselicious backup services; Strength Training Coach's tested archive inspector as a reference | Done |
| Readiness and return to training | Add optional, explainable pre-session readiness and conservative post-layoff guidance before any provider-backed coaching. | Jesselicious sleep/energy and recovery data; GymCoach's tested readiness/progression patterns as a reference | Done |
| On-device form cues | Build as a dev-gated, one-exercise prototype for founder-led gym evaluation, not a prerequisite for coaching. Keep it removable if it does not meet the user's standards. | GymGenie's pose pipeline and detector tests as an implementation reference; evaluate MediaPipe/native and on-device-model options | Prototype authorized |
| BLE measurement and equipment devices | Direct scale integration was removed; continue importing weight through Health Connect. Other device research remains historical. | Health Connect | Deferred |
| Guided workout execution blocks | Reuse the existing circuit/timer player as attachable warm-up, conditioning, mobility, and cooldown blocks around a strength routine, with configurable voice cues and optional music ducking. | Count for me, OpenHIIT, Ironvellum; Jesselicious circuit/rest/voice services | Research; high-value if it stays lightweight |
| Calendar adherence and flexible rescheduling | Turn weekly plans into a practical calendar: mark planned/completed/missed, move or skip without losing the original plan, and optionally export calendar events. | Endurance Coach's movable plan calendar/ICS exporter; wger/Ironvellum planning patterns | Planned research |
| Goal ETA and milestone checkpoints | Add conservative projected dates/ranges for explicit trainee goals and intermediate checkpoints, with “not enough data” rather than false precision. | RepForge goal completion estimates; Jesselicious records and weekly progress | Planned research |
| Contextual exercise substitutions and skill progressions | Rank replacements by muscle, movement, equipment, unilateral status, load type, and user preference; add guided bodyweight skill steps separately from ordinary exercises. | Existing swap flow; coaching skills; Kalimory; Ironvellum exercise/skill paths | Planned research |
| Portable trainee/trainer handoff | Extend reports into an expiring, selectable, privacy-preserving read-only handoff or encrypted feed for a coach/trainee workflow. Keep manual PDF/Markdown export first. | Existing Jesselicious reports and planned trainer marketplace; LiftLog's E2E feed and wger's self-hosted multi-user/API patterns | Research; do not copy AGPL implementations |
| Evidence references | Add a small curated source catalog when coaching claims need it; do not build general RAG first. | Reviewed exercise-science sources; coaching skills as references | Planned, scoped to coaching |

## Implementation Queue

Statuses: **Done** means landed and verified; **In progress** means actively being implemented; **Planned** means selected but not started; **Deferred** means intentionally not in the next slices; **Research** means no implementation commitment until feasibility is established. Update the status, date, branch/commit, verification, and next step after each slice.

### 0. Voice-announcer volume and music audibility

**Status:** **Highest-priority planned fix**; implement before the other queued feature work.
**Problem:** The announcer is too quiet to hear over low-volume music. Jesselicious currently sends only text/language to the native TTS bridges; there is no app-level voice-volume setting, and the Android bridge does not explicitly apply an utterance volume or manage transient audio focus. iOS configures spoken-audio mode with `duckOthers`, but relies on the default utterance volume.
**Outcome:** Make rest countdowns, “go,” next-exercise cues, and voice previews clearly audible over music without unexpectedly raising unrelated alarms or the phone's system volume.

- Add a persistent, independently adjustable **Announcer volume** control in the existing voice settings sheet. Provide a preview button beside or below it and apply the selected value immediately to the sample.
- Default and migrate existing users to an audible normal level rather than the native/default quiet behavior. The final default should be chosen by real-device listening with music at low volume, not by a guessed numerical constant.
- Pass volume into both `say` and `sayWait`.
  - Android: set the TTS utterance `KEY_PARAM_VOLUME` (clamped to the platform-supported `0.0`–`1.0` range), use a speech/navigation audio usage, and acquire/release transient audio focus with `may duck`.
  - iOS: set `AVSpeechUtterance.volume` and keep the spoken-audio session with temporary ducking; deactivate and notify other audio correctly when speech finishes or is cancelled.
- Prefer short music ducking during the spoken cue over permanently lowering music or hijacking the media slider. If a device/engine cannot duck, the selected announcer volume must still work independently.
- Do not route voice unexpectedly through the alarm/ringtone stream merely to make it louder. The app-specific slider should affect voice only; system accessibility, media, alarm, and notification volume remain under the user/platform.
- Add an optional **Duck music while announcing** setting, default enabled for the voice coach. Keep it separate from the rest-alarm “loud/quiet/vibrate” setting and from AI-generated audio, which may have different sources.
- Test Android speaker, wired/Bluetooth audio, and headphones; iOS speaker, headphones, AirPlay/Bluetooth; music playing before and during speech; countdown transitions; stop/cancel; a denied/unavailable TTS engine; and app restart persistence.
- Validate with:
  - music at a quiet but normal gym level;
  - the system media volume left unchanged;
  - every announcement path (`rest`, `3/2/1`, `go`, next exercise, switch sides, and voice preview);
  - TalkBack/VoiceOver labels and value text for the slider.
- Do not implement an unsafe “boost above 100%” as distortion/clipping. If normal `1.0` TTS volume is still insufficient after ducking, investigate a separately reviewed synthesized-audio gain path rather than overdriving TTS.
- Relevant anchors: `lib/services/voice_coach.dart`, `lib/widgets/voice_sheet.dart`, `lib/state/workout_state.dart`, `android/app/src/main/kotlin/com/jesselicious/app/VoiceBridge.kt`, and `ios/Runner/Bridges/VoiceBridge.swift`.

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

**Status:** Partially complete; complete external workout-session import remains deferred. Heart-rate reading has been removed.
**Outcome:** Continue using the native, permission-gated read path for supported Health Connect metrics and weight. A later slice may bring complete external workout sessions in after a preview and duplicate-protection design exists.

- Test permission denial, missing stage data, estimate handling, local-only processing, and backup behavior for metric reads. Complete-session import must still cover preview, duplicate protection, permission denial, deletion/rollback, and malformed records before implementation.

### 8. On-device form coaching

**Status:** Prototype authorized; internal experiment first.
**Outcome:** Build a removable, dev-gated, opt-in biceps-curl prototype for founder-led gym evaluation. Iterate on thresholds, camera placement, cue wording, and model/runtime choice based on observed sessions; remove the feature if it does not meet the user's standards.

- Start with one exercise and expose experimental output separately from normal workout completion. Detected reps may be shown for evaluation, but the athlete must confirm before a detected rep changes a logged set.
- Support explicit processing modes: local deterministic pose analysis, on-device inference when the platform/device exposes it, an enabled developer model such as the GGUF simulation path, or a separately disclosed BYOK provider. Never send camera frames through a connected path without per-mode consent and a visible active indicator.
- For an internal prototype, one device and one qualified trainer/operator can be the test matrix and accuracy study. Record observations and false/positive misses, then benchmark additional devices only before widening availability.
- Use Google's first-party `mediapipe_vision` Flutter stack as the primary candidate. Current official docs require Flutter 3.44+ and Android API 28, while Jesselicious currently uses API 24; decide whether to raise the app floor or isolate/replace the feature on older devices. iOS 15 meets the documented floor.
- **Explicit product intent:** the owner will test this feature in the gym on a capable Android device (initially a Samsung Galaxy A35). During the pilot, produce an API-28+/Android-9+ `vision` build alongside the existing ABI APKs if that preserves current Android 7/8 users without delaying the experiment. If the trial confirms that form coaching is feasible and worth retaining, Jesselicious intends to drop Android 7, Android 8.0, and Android 8.1 from future APK/release options, raise the Android minimum to API 28, and use a normal opt-in feature instead of a separate long-term compatibility flavor.
- Distinguish product-flavor and runtime gating: the vision flavor or eventual API-28 minimum controls where the native dependency can install; the app must still check capability/platform support at runtime and hide the feature cleanly if the device or model runtime cannot operate.
- Bundle the official Lite Pose Landmarker model at build time and record its pinned SHA-256 and Apache-2.0 notices. Current model metadata identifies `pose_landmarker_lite.task` as Apache-2.0, 5.78 MB, with SHA-256 `59929e1d1ee95287735ddd833b19cf4ac46d29bc7afddbbf6753c459690d574a`.
- Disclose that native MediaPipe sends usage/performance metrics to Google even though frames remain on-device; the current package provides no logging-off API. Model downloads remain disabled/bundled by default. A demo repository's MIT license is not needed as proof for the official model/package pair.
- Include a clear stop control, visible processing state, pause/resume, manual set entry, permission denial, and no automatic diagnosis, treatment, or training-load change. Under low confidence or missing landmarks, show “uncertain/not detected,” not a corrective instruction.
- Retain no video or landmarks by default. If the operator opts into a research capture for comparison, disclose its purpose, where it is stored, and how to delete it.
- Use the package's `LIVE_STREAM` mode, which can accept camera frames and drop stale queued work when busy. Convert camera-frame buffers to the package's documented pixel format and expose dropped-frame/task-close latency during the prototype.
- GymGenie's browser implementation has relevant detector and camera tests, but browser code is not an Android port and tests do not establish exercise-cue accuracy. Treat the gym operator's labelled observations as the primary internal validation input.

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

### 12. BLE measurement and fitness-device ingestion

**Status:** Historical research only. Direct scale integration and live heart-rate reading were removed at the user's request; weight continues through Health Connect.
**Outcome:** Retain these notes as research only. Do not restore direct scale integration or live heart-rate reading; preserve manual entry and Health Connect weight import.

- **Cost guard:** this feature can require many returnable devices, cables, adapters, model revisions, and gym/session time. Do not acquire a broader hardware collection speculatively or begin a paid dependency/implementation branch merely because a device appears compatible.
- **Activation rule:** begin a slice only when a concrete test device is already available or the owner has explicitly approved that device's purchase. Prefer the existing Silvergear Action scale, existing Galaxy Fit3, or equipment already present in the gym before buying alternatives.
- Keep the shortlist as research inventory, not a shopping commitment. Reconfirm the exact model, Amazon Spain seller/return policy, price, firmware, and current FOSS support immediately before any approved purchase.

#### Feasibility conclusion

- **Smart scales: feasible and the best first slice.** Bluetooth SIG Weight Scale Service (`0x181D`) and Body Composition Service (`0x181B`) are standards-based paths. openScale demonstrates a broad driver registry with advertised-name, service-UUID, manufacturer-data, GATT, broadcast, and pairing/credential variants.
- **Cheap scale coverage is broader than the standards alone.** Many consumer Xiaomi, Renpho, Etekcity, FitIndex, Beurer, Sanitas, Huawei, Yunmai, and similar models use proprietary variants. openScale has reusable protocol evidence and GPL-3.0 handlers, but not every handler can be dropped into Flutter unchanged.
- **RENPHO is a high-value multi-protocol brand, not a single-driver brand.** Common `ES-CS20M`, `ES-32MD`, Elis 1, FITINDEX, and Sencor models can use QN-family frames; newer `ES-CS20M` revisions on service `0x1A10` use a RENPHO-specific protocol; `ES-26BB-B` is a distinct GATT model; and `R-MSC04` MorphoScan Nova is another long-running, profile-sensitive protocol. Verify the exact model on the underside/listing plus advertisement/service UUIDs before selecting a driver.
- **Silvergear/Action is an especially useful local white-label test family.** Action sells both generic smart scales and Silvergear-branded scales, and Silvergear retail products span at least older Fitdays/Fitdays-style and newer Fitdays+/8-sensor variants. Article number, app name, physical shape, service UUIDs, manufacturer data, and protocol must be recorded together. “Silvergear” is not enough to assume the Tuya `tzc1` driver for one batch applies to another product.
- **Smart measuring tapes: feasible only model by model.** No common Bluetooth tape service was found. A RENPHO RF-BMF01 (`ES-Tape`) custom service has been reverse engineered on one device, but this is experimental and does not establish compatibility with all RENPHO/FitIndex/other tapes.
- **Cardio machines: feasible through FTMS.** Bluetooth Fitness Machine Service (`0x1826`) covers treadmill, cross-trainer, step/stair climber, rower, and indoor-bike data, capabilities, ranges, status, and optional control. Not every machine claims full or correct FTMS support, so capabilities must be discovered and tested per model.
- **Budget machine coverage is real but heterogeneous.** QZ (`qdomyos-zwift`) demonstrates broad support for named commercial and budget bikes, treadmills, rowers, and walking pads. It combines FTMS with reverse-engineered FitShow, WalkingPad/KingSmith, vendor, and white-label protocols. QZ's compatibility list is valuable evidence, but “FTMS-like,” model-name, or shared module alone is not a compatibility guarantee; feature availability varies even within a model family.
- **Common chipset is a useful search key, not a support promise.** QN/Qingniu, Chipsea, FitShow, and similar families reduce the number of decoder classes, because one packet family can cover multiple retail brands. Firmware/service revisions can still change payloads or handshakes. Treat the exact model, advertisement, service UUID, firmware/feature variant, and captured fixture as the compatibility unit.
- **Standard sensors extend the ecosystem beyond whole machines.** Bluetooth Heart Rate, Cycling Speed and Cadence (`0x1816`), Cycling Power, and Running Speed and Cadence profiles provide lower-complexity integrations for straps, cadence sensors, speed sensors, and power meters. RunnerUp already demonstrates BLE/ANT+ heart-rate integration patterns, while GoldenCheetah demonstrates FTMS/ANT+ FE-C trainer and cycling-performance use cases.
- **Fitness bands are feasible through multiple routes, but no single BLE band profile covers activity history.** A band can expose the standard Heart Rate Service (`0x180D`) for live HR while keeping steps, sleep, SpO2, workouts, notifications, and historical records inside proprietary GATT or vendor-cloud protocols. The Bluetooth Physical Activity Monitor Service exists but has not become a reliable universal discovery path across consumer bands.
- **Samsung/major brands should use Health Connect by default.** Samsung Health can share supported records through Health Connect after the user opts in. Galaxy Fit-class devices are paired through the vendor app, but a device may additionally expose standard live services. For example, public Fit3 experiments report standard `0x180D` live heart rate on a specific firmware, while full Fit3 activity/sleep sync remains a Samsung Health concern. Firmware and model behavior can change, so this is a live-sensor capability test rather than a promise of Fit3 support.
- **Budget bands have a broad FOSS evidence base.** Gadgetbridge supports many Xiaomi/Mi Band, Amazfit/Zepp, Colmi, Haylou, Pebble, HPlus, and niche devices through model-specific implementations. This is stronger evidence than “it has Bluetooth,” but it is not equivalent to universal compatibility: pairing may require a vendor token, a first pairing in the vendor app, device settings, an authentication key, or a single-owner BLE connection.
- **Strength machines are not covered by one universal “weight/reps” standard.** FTMS includes resistance/power-oriented fields for applicable machine types but does not provide a general cable-stack/plate-loaded exercise, set, repetition, and kilogram contract. Proprietary smart gyms require separate drivers and should not be inferred from a generic FTMS connection.
- **Health Connect is complementary, not a BLE discovery layer.** It is the easiest broad route for brands whose apps already export weight/body/workout records. Direct BLE is for local capture, cloud-free models, faster pairing, and devices whose vendor app does not export useful data.
- **Gadgetbridge is an ecosystem discovery source, especially for wearables, heart-rate sensors, generic scales, and niche gadgets.** It is AGPL-3.0, so using it as research or interoperability evidence is separate from copying code. A Jessie implementation based on Gadgetbridge code would need a license/contribution strategy before adoption.
- **Multiple saved devices and concurrent sources are a core requirement.** A trainee may own multiple scales, bands, HR straps, cadence sensors, bikes, or trainers. The catalog must hold any number of enrolled devices; simultaneous live connections are limited only by device/app connection ownership and Android/phone resources. A single physical band generally permits one active companion connection, so Jessie, the vendor app, and another fitness app must not be assumed to coexist concurrently.

#### Recommended architecture

- Add a small device-ingestion boundary independent of screens: a driver registry, a device-discovery/connection service, and an app-owned normalized measurement contract. Drivers should emit timestamp, unit, metric, value, device model/address, source, confidence/status, and provenance rather than raw bytes.
- Normalize into existing body and workout models. Never let a device driver save directly to a repository; the UI shows a preview and duplicate/source check before acceptance.
- For Jesselicious, implement the Android transport in Kotlin and bridge events/results to Flutter. openScale's driver/decoder behavior is useful reference material, but its Hilt, Compose, Room, permission, and measurement-state wiring is not portable wholesale into this Flutter app.
- Support four transport/data categories in the contract: connected GATT, advertisement-only/BLE broadcast, local authenticated band sync/history, and platform synchronization such as Health Connect. This avoids forcing real-time sensor data and historical wearable records into one protocol.
- Model compatibility at four progressively narrower levels: adopted Bluetooth service, protocol/chipset family, exact retail model/advertisement/firmware, and enabled metric/command capability. A positive scan result must not imply all live fields or control commands work.
- Model a wearable as a source capability matrix, not a binary “supported” flag. Example flags: live HR, steps/history, sleep, SpO2, workouts/GPX, battery, pairing/authentication required, background reconnect, vendor app coexistence, and one-connection-only behavior.
- Give every enrolled device a stable local record: display alias, category, exact advertised model, protocol/driver version, capability matrix, credential state, last successful contact, source precedence, and an optional gym asset identifier. The user must be able to add, rename, disable, forget, and re-authenticate each instance independently.
- Support “same product, more than one physical device.” A trainer might have several Silvergear scales or a trainee might move among home/gym bikes. Never key state by product model alone; key sessions and credentials by a stable local device identifier plus model/firmware fingerprint.
- Allow multiple data sources in one session where they are complementary—for example an FTMS bike plus a standard HR strap plus a second cadence sensor. Keep one authoritative value per metric or require the user to select; do not silently merge competing readings.
- Add source precedence controls only after a concrete conflict occurs. Suggested default: direct live device for the active session, explicitly selected device history for delayed import, then Health Connect fallback. Never write a direct reading back into the path and import the same record again as a second source.
- Keep raw BLE packet capture, unknown-device diagnostics, and protocol replays opt-in and dev-only. Do not upload captures by default.
- Do not depend on `flutter_blue_plus` without a licensing decision: its current package uses restrictive commercial terms for for-profit use. A native Android adapter or another appropriately licensed BLE layer is the safer first architecture investigation.

#### Proposed implementation order

1. **Standards-based weight pilot**
   - Implement WSS and, where present, BCS measurement parsing.
   - Test one standard-compliant scale and one real multi-metric scale.
   - Support live indication/notification, stable-reading preview, duplicate suppression, cancellation, disconnect, reconnect, low battery, no-body-data, and malformed payload cases.
   - Add explicit driver capability flags for weight, body composition, history read, battery, user sync, and time sync.

2. **One popular proprietary scale**
   - Choose a model that is physically available, commonly sold, and has captured fixtures plus a clear license/protocol owner.
   - Port only the model decoder/handshake needed, not a broad vendor SDK.
   - Prefer a no-credential advertisement/GATT protocol for the trainee pilot.
   - Shortlist protocol families using the openScale and BLE Scale Sync matrices; QN and Chipsea are strong candidates because many Renpho/Arboleaf/FITINDEX/Sencor/white-label devices share related formats. Never choose a driver from retail branding alone.

3. **Silvergear/Tuya evaluation**
   - Use the supplied openScale handoff and PR `#1559` as evidence for a modular Tuya BLE driver, not as a production-ready dependency.
   - PR `#1559` is still open and not merge-clean. The maintainer has recently adapted the branch, but still requested testing on real hardware and a real advertisement capture.
   - This driver requires `device_id`, `uuid`, `local_key`, and `sec_key` credentials. Acquiring those may involve the Tuya/Smart Life cloud or development tooling, so it is unsuitable as the default trainee onboarding experience unless Jesselicious can make that extraction straightforward, disclosed, and safe.
   - Treat Action/Silvergear batch `3005338` / `33236h34` as one captured hardware target, not proof that every Silvergear or Tuya scale behaves identically.

4. **Smart tape pilot**
   - Evaluate RENPHO RF-BMF01 with the `ES-Tape` service only in a developer module.
   - Require the physical display/confirmation button to agree with decoded millimetres and reject unknown units or malformed packets.
   - Add drivers only for models with repeatable captures from more than one physical unit. Until then, manual circumference entry remains the reliable path.

5. **Standard sensor ingestion**
   - Add read-only Heart Rate, Cycling Speed/Cadence, Cycling Power, and Running Speed/Cadence discovery where Jesselicious has a corresponding workout field.
   - Use Sensor Location/battery capabilities when supplied, but keep cadence, wheel circumference, and power calibration/configuration explicit rather than guessing.
   - Treat ANT+ as a separate roadmap item. RunnerUp and GoldenCheetah prove useful patterns, but Android ANT+ support depends on device radio/USB-dongle/plugin availability and is not interchangeable with BLE.
   - Advertise standard Heart Rate Service support as compatible with any band, watch, chest strap, or armband that exposes `0x180D`; do not require the device to be marketed as a heart-rate strap. This gives Galaxy Fit3 and other closed bands a useful capability even when their history remains proprietary.

6. **Fitness-band history pilot**
   - First use Health Connect for Samsung Health, Google Fit-derived apps, and other major-brand paths. Expand Jesselicious's existing Health Connect read bridge for steps, active calories, sleep, heart rate, workouts, and body metrics before attempting vendor-band decryption.
   - For direct BLE bands, select one physically available budget model with strong public protocol evidence and a complete lifecycle: scan, pair/authenticate, read battery, fetch historical steps/sleep/HR, fetch workouts, disconnect, and reconnect after restart.
   - Treat Gadgetbridge's per-device matrix as a research catalog, not as distributable code by default: Gadgetbridge is AGPL-3.0 and a copied implementation may materially change Jesselicious's licensing/source obligations. Reimplement a small protocol from protocol evidence or establish an explicit compatible distribution strategy before copying.
   - Prefer devices/protocols that coexist with no cloud account and do not require extracting credentials. Where a vendor token is unavoidable, require the user to initiate a clearly disclosed pairing/import flow and store the key only in app-protected local storage with deletion/re-pair controls.
   - Detect connection ownership before sync. Many bands accept only one active companion connection, so Jessie must not silently disconnect the vendor app, steal pairing, or promise background history sync while another app owns the band.
   - Distinguish live/session capture from delayed history import. A live HR session can be saved during exercise without claiming that overnight sleep or missed steps are synchronized.
   - For Galaxy Fit3 and similar major-brand devices, the default route is: vendor app → user-enabled Samsung/brand Health Connect sync → Jessie read with per-type consent. If standard HR GATT is present, offer a separate optional live-HR connection; do not attempt private notification/history protocols as the first experiment.
   - Prototype with an inexpensive, specifically named model rather than “generic smart band.” Record firmware, pairing requirements, supported fields, historical-gap behavior, and whether the vendor app must remain installed.

7. **FTMS equipment ingestion**
   - Begin read-only: discover features, subscribe to the machine-specific data characteristic, and import duration, distance, speed, cadence, stroke count/rate, power, resistance level, and machine identity where exposed.
   - Use QZ and GoldenCheetah as model/protocol research for budget equipment and feature negotiation. Reimplement the narrow protocol behavior needed in Jessie rather than embedding a desktop/training-console architecture.
   - Create a machine-capability record from the advertised FTMS feature/range characteristics; do not request control merely because a generic vendor console application supports it.
   - Do not expose resistance-control commands in the first slice. Control can change a moving machine and requires a separate explicit user action and safety review.
   - For strength-equipment sessions, do not translate an FTMS resistance level into kilograms or infer repetitions unless the specific machine driver defines and validates that mapping.
   - **Matrix gym pilot:** inspect and classify the actual consoles in the operator's gym before writing drivers. Current Matrix product documentation confirms FTMS and CSCS on supported connected consoles, but this is not proof that older installed Matrix consoles expose a data service. Some older consoles may only provide Bluetooth heart-rate/audio or a CSAFE port.
   - The pilot should solve machine identity with a local learned-device catalog rather than displaying raw RSSI/device names to trainees. During setup, the trainer records the Matrix machine type, model/console label, floor/asset name, and a stable fingerprint from its advertisement/service UUIDs and—when available—Device Information serial/model data.
   - Add an optional asset QR/NFC label to the existing scanning infrastructure. Scanning a machine label can select its saved BLE fingerprint even when several anonymous devices are nearby. If no label exists, show only compatible nearby devices and ask the operator to start the target machine; a live changing stream plus RSSI can confirm which candidate is active.
   - Save aliases such as “Cardio area / Matrix treadmill 3” locally. Do not treat raw BLE MAC addresses as a safe permanent identity: rotating/random addresses, console replacement, or maintenance can change them. Prefer a stable identity composed of device-information fields, service fingerprint, and the gym's assigned asset code.
   - Capture a first-session fingerprint without saving workout data: start/stop each machine, record advertised name/address, services, characteristics, FTMS feature/range fields, and one short sample stream. Group candidates by machine type and flag unsupported/ambiguous devices.
   - For an FTMS machine, subscribe read-only and correlate the selected machine's elapsed time, speed/cadence/power/resistance, and heart rate with the console. Begin saving only after the trainer confirms the mapping.
   - For an older Matrix console that has no FTMS/CSCS, test its CSAFE port separately. CSAFE is normally a wired master/slave protocol rather than a phone BLE service; integration may require a dedicated, gym-authorized serial/USB/BLE bridge and is a separate feasibility project. Do not connect adapters to gym equipment without permission.
   - **Investigate the visible USB ports only with gym/operator approval.** A consumer USB socket may be charge-only, media-only, service/firmware-only, or a serial/CSAFE gateway exposed through another dedicated port. Photograph the console model, socket shape, nearby labels, and manual; do not infer protocol support from connector presence.
   - For each USB-equipped console, first connect with a passive/known-safe USB inspector or authorized Android OTG setup and record only device enumeration: USB vendor/product IDs, advertised classes, device name, and whether the phone sees mass storage, HID, audio, USB-serial, or no host-visible device. Stop immediately on unexpected behavior; never run firmware-update media, write files, expose the machine to a phone charger as a test, or install unknown software.
   - Treat USB-serial/CSAFE discovery as a separate wired integration. Capture the console model/manual, port pinout, supported CSAFE commands, serial framing, and operator-approved test procedure before building an adapter. A successful USB enumeration is evidence for a protocol experiment, not authorization to control the machine.
   - A gym-supported phone/OTG/CSAFE bridge could later offer the same saved asset identity and workout-preview flow as BLE, but phone USB host support, connector/power direction, cable reliability, and the risk of tying the phone to a moving machine must be evaluated before public use.
   - Use a “nearby recognized / nearby possible / unsupported for data” result. A console advertising Bluetooth audio or only a heart-rate receiver is not a training-data source and must not be inferred to be one.

8. **Health Connect expansion**
   - Jesselicious already has a native Health Connect weight-read path, but its Flutter metric enum does not expose weight alongside the currently visible health metrics.
   - Expand the bridge incrementally for weight, body fat, lean mass, body water, bone mass, and any circumference record confirmed by the actual compile-time SDK. Verify source metadata, timestamps, units, permissions, and duplicate handling before import.
   - Keep user-confirmed local/BLE readings and Health Connect-origin readings distinguishable so an app sync cannot create a feedback loop or silently overwrite a manual measurement.

#### Amazon Spain pilot shortlist

The links below are discovery references, not price guarantees. Listings, sellers, model revisions, and regional stock can change; before buying, verify the exact model number on the Amazon product/offer and use an easy-return seller. Prices should be checked at purchase time.

| Priority | Amazon Spain candidate | Protocol/evidence reason | Pilot use | Main return caveat |
|---|---|---|---|---|
| Existing | **Action smart scale article `3005338`**, batch `33236h34` | Supplied target for openScale PR #1559; Tuya BLE driver requires device/UUID/local/sec keys. | Primary Silvergear pilot: validate local-key onboarding, GATT login, stable weight, impedance, zero-weight suppression, and duplicate behavior. | Keep the box/label photo, article number, advertised name, service UUIDs, manufacturer data, and batch. This evidence identifies one product revision, not every Silvergear scale. |
| 1, local replacement/control | [Action article `3005338`](https://www.action.com/es-es/p/3005338/balanza-inteligente/) | The nearby Action shop can supply a same-SKU control unit or a replacement if stock differs. | Compare a second identical article/batch against the user's current scale, then repeat with a different batch if available. | The store may rotate supplier/batch under the same article. Photograph the current packaging and compare EAN/model/advertised protocol before purchase. |
| 1a | [Silvergear 14-metric Fitdays scale](https://www.amazon.es/-/en/Silvergear%C2%AE-Bathroom-Bluetooth-Analysis-Measures/dp/B07N1QNVQV) | Official Silvergear article 108 family; current retail evidence describes Fitdays/Google Fit integration and a 150/180 kg-capacity listing discrepancy. FOSS scale matrices include similar Fitdays/AAA broadcast families. | Compare a branded, likely non-`tzc1` Silvergear implementation against Action `3005338`: advertisement shape, GATT connection, weight, impedance, and user/profile behavior. | Do not buy as an exact Action replacement. Confirm underside model/EAN and test; the protocol may differ from the Tuya target despite similar app claims. |
| 1b, later | [Silvergear 8-sensor handle scale](https://www.amazon.es/Silvergear-Silvergear%C2%AE-B%C3%A1scula-de-ba%C3%B1o/dp/B0H8K8RSYD) | Newer multi-segment composition model advertising Fitdays, 8 sensors, and 24 users. It is useful for segment/8-electrode protocol research. | Test whether it uses a documented connected protocol, a broadcast/QN family, or a currently unsupported Fitdays+ variant. | High protocol uncertainty and no current exact-driver claim. Buy only after ordinary Silvergear/ES-CS20M drivers and UI mapping are working. |
| 1 | [RENPHO Elis 1 / ES-CS20M](https://www.amazon.es/-/en/RENPHO-Bathroom-Tracking-Precision-Composition/dp/B01N1UX8RW) | One of the best-attested affordable scale models across openScale/BLE Scale Sync; may use classic QN, broadcast-only, or a newer RENPHO `0x1A10` protocol depending on revision. | First RENPHO purchase: classify its exact advertisement, capture QN/RENPHO dialect, validate weight + impedance, history, and repeated reconnect. | The product name alone is insufficient. Confirm the listing/device says `ES-CS20M`; capture services before deciding the adapter. |
| 1b | [RENPHO R-A012 Elis Solar](https://www.amazon.es/RENPHO-Digitales-Inteligente-Analizador-Smartphone/dp/B0BDF4QCR2) | BLE Scale Sync reports a Renpho `R-A012`/Elis Solar path; useful protocol contrast with a battery-free model. | Test a second RENPHO protocol/product revision and wake/advertisement behavior without relying on normal battery power. | Current evidence is less extensive than ES-CS20M; verify advertised model and return if it resolves to an unimplemented revision. |
| 1c | RENPHO ES-26BB-B / `R-MSC04` MorphoScan Nova | Dedicated RENPHO adapters exist. `ES-26BB-B` is comparatively straightforward; `R-MSC04` includes a long post-weight session and profile-sensitive body-composition bytes. | Later advanced comparison: connected impedance, stored readings, profile use, body-composition provenance, and device-specific timing. | Do not buy by marketing name alone. Confirm the exact ES-26BB-B or R-MSC04 model number and expect more setup for R-MSC04. |
| 1 | [HAYLOU Watch 2 Pro (LS02 Pro)](https://www.amazon.es/HAYLOU-Watch-Pulgadas-Pantalla-Inteligente/dp/B0CDM46YS7) | Gadgetbridge marks it mostly supported and **no-vendor pairing**; useful low-risk proprietary-band baseline. | First full band-history pilot: pair, battery, steps, HR, sleep, workout, reconnect, single-connection ownership. | “Haylou Watch 2 Pro” and LS02 Pro name must match; stress sync is known incomplete. |
| 2 | [Amazfit Band 7](https://www.amazon.es/Amazfit-Rastreador-Incorporado-Frecuencia-Resistente/dp/B0B5TTLRBS) | Gadgetbridge has initial Band 7 support and a documented Zepp/Huami-style authentication path. | Second band protocol; verifies vendor-token extraction and encrypted/private history sync. | Requires vendor-app pairing/token; test only if the token process remains acceptable. |
| 3 | [Xiaomi Smart Band 8](https://www.amazon.es/Xiaomi-Smart-Band-Actividad-Deportivos/dp/B0CD2MP728) | Gadgetbridge labels Mi Band 8 highly supported and its Xiaomi protobuf implementation is mature relative to newer models. | Main Xiaomi protocol-family pilot for steps, HR, sleep, workouts, and history. | Requires a Xiaomi-token workflow; firmware revisions can still differ. |
| 4, optional | [Xiaomi Smart Band 9](https://www.amazon.es/Xiaomi-Smart-Band-Actividad-Autonom%C3%ADa/dp/B0D98FDQ6B) | Gadgetbridge marks it mostly supported; useful as a newer-firmware comparison after Band 8. | Compare protocol/UX drift between Xiaomi generations. | Requires Xiaomi token and has documented feature gaps; buy only after Band 8 works. |
| 5, additional screenless candidate | [Amazfit Helio Strap](https://www.amazon.es/Amazfit-Helio-Strap-Seguimiento-Entrenamiento/dp/B0F9J3TFMB) | **Screenless wrist/upper-arm tracker** with 24/7 activity, sleep and HR; Gadgetbridge added Helio Strap support in newer experimental Zepp-device work. This is an additional candidate, not a replacement for the screened HAYLOU/Xiaomi/Amazfit choices. | Test screenless onboarding, authenticated activity/sleep/history sync, workouts, token storage, and connection ownership. | Support is still experimental; requires Zepp/Huami-style authentication and model/firmware verification. More expensive than generic screenless bands. |
| 6 | [COOSPO HW807 armband HR sensor](https://www.amazon.es/Frecuencia-Cardiaca-Bluetooth-Entrenamiento-Card%C3%ADaca/dp/B09985CYFN) | **No information display**, Gadgetbridge partial support, no-vendor pairing, Bluetooth + ANT+, and stored HR sessions. | Cheapest screenless sensor for direct live HR plus limited delayed HR-session import. | Not a full health band: no general steps, sleep, or SpO2 history. |
| 7 | [COOSPO H808S chest-strap HR sensor](https://www.amazon.es/CooSpo-Bluetooth-Waterproof-Training-concept2/dp/B08HVT1WVV) | Standard live BLE HR baseline without relying on a full tracker. | Validate universal `0x180D` live HR, multiple sensors, Sensor Location, reconnect, and conflict handling alongside a machine or band. | Confirms live HR, not steps/sleep/history. Chest strap rather than a band. |
| 8 | [Magene S3+ speed/cadence sensor](https://www.amazon.es/Magene-Velocidad-Inal%C3%A1mbrico-Bicicleta-Bluetooth/dp/B085Q5C62J) | Standard Bluetooth CSC plus ANT+; one physical sensor is speed **or** cadence at a time. | Validate `0x1816`, wheel/cadence mode, cumulative revolution rollover, calibration, and simultaneous FTMS-bike + sensor behavior. | Two units are needed to test speed and cadence simultaneously. |
| 9 | [RENPHO RF-BMF01 smart body tape](https://www.amazon.es/Inteligente-Aplicaci%C3%B3n-RENPHO-Retractable-Circunferencia/dp/B082W886W9) | Exact model covered by the experimental `ES-Tape` decoder and one physical unit. | Test live/provisional versus confirmed circumference packets and map into existing measurements. | Protocol evidence currently covers one unit; verify exact RF-BMF01 product code. A newer “Tape Measure+” listing is not automatically the same protocol. |
| 10 | [Xiaomi Mi Smart Scale 2 listing](https://www.amazon.es/Inteligente-Bluetooth-Pantalla-Almacena-Usuarios/dp/B0DPG1XDWJ) | openScale/BLE Scale Sync support includes the Xiaomi Mi Scale 2 family with no pairing for common weight-only variants. | Compare against Silvergear and validate a second saved scale plus multi-scale selection. | Amazon listings can mix “Mi Body Composition Scale 2,” “Mi Smart Scale 2,” and regional model numbers. Confirm exact `XMTZC04HM`/`XMTZC05HM` marking. |
| 11 | [eufy Smart Scale P2 Pro (T9149)](https://www.amazon.es/Bluetooth-incluyendo-frecuencia-card%C3%ADaca-corporal/dp/B09NHR4NX7) | openScale/BLE Scale Sync have Eufy P2/P2 Pro protocol evidence; tests connected body-composition versus broadcast weight. | Third-party multi-metric GATT pilot and source-provenance testing. | Buy only if the listing explicitly states P2 Pro/T9149; Wi-Fi/cloud data is unnecessary and should remain disabled. |
| 12 | [USB-C OTG/power-split adapter](https://www.amazon.es/IVIVTOR-Adaptador-OTG-USB-2-0/dp/B0F8N12YQD) | Enables read-only USB enumeration and, later, authorized serial/CSAFE experiments while preserving phone power. | Matrix console identification and USB VID/PID/class discovery. | This does not make a charge-only or service port expose workout data. Use only with gym approval. |
| 13 | NFC tags / QR asset labels | Reuses existing scanner/NFC direction and solves machine ambiguity in a crowded gym. | Label Matrix treadmill/bike/elliptical/rower units and select the correct learned BLE fingerprint. | Select normal NTAG-compatible labels; labels identify the asset, not the workout or trainee. Avoid unneeded cloud URLs. |

#### Recommended purchase batches

1. **Lowest-risk first basket**
   - HAYLOU Watch 2 Pro for the mature screened-band baseline
   - COOSPO HW807 for the cheapest screenless sensor/no-vendor-pair path
   - Magene S3+ (buy two only if testing speed and cadence simultaneously)
   - OTG adapter
   - Machine asset labels

2. **After basic BLE ingestion works**
   - Amazfit Helio Strap for the actual screenless 24/7 band pilot
   - Amazfit Band 7 for authenticated Zepp-family history
   - Xiaomi Smart Band 8 for the more mature Xiaomi protobuf route
   - RENPHO RF-BMF01 tape

3. **Scale protocol comparison**
   - Existing Action `3005338` Silvergear-family unit; photograph and retain article/batch evidence
   - A second `3005338` from the nearby Action store if available, preferably the same batch or one clearly different batch
   - Optional older Silvergear article-108/Fitdays Amazon model as a non-Tuya comparison
   - Defer Silvergear 8-sensor/Fitdays+ units until basic scale ingestion is stable
   - Exact RENPHO `ES-CS20M` as the primary cheap multi-revision scale
   - Optional RENPHO `R-A012`, then `ES-26BB-B` or `R-MSC04` only when testing those distinct RENPHO adapters
   - Verified Xiaomi Mi Smart Scale 2 regional model
   - Exact Eufy T9149 only if multi-metric GATT coverage is needed

4. **Matrix machines**
   - Buy no consumer cardio machine initially. The gym's existing equipment is better evidence. Use scanner/USB tooling and spend on a bridge or adapter only after one Matrix console is proven to expose useful data.

#### Multiple-device acceptance criteria

- Save and reselect at least three instances of the same device class, including two scale instances and two static bikes/machines.
- Connect one FTMS machine, one HR sensor, and one optional CSC sensor during the same workout without losing source attribution.
- The same physical band may not connect to Jessie and a vendor app simultaneously; show the owner of the connection and require explicit takeover.
- Scales are normally sequential: detecting two nearby scales must never select a neighbor silently. Use active advertisement, learned device fingerprint, and a confirmation reading.
- Each imported sample carries source device ID, driver/protocol, firmware when known, timestamp, unit, and a deduplication key.
- If a user removes/forgets a device, delete local credentials and pending data for only that device; records already accepted into the app remain unless the user separately deletes them.

#### Permissions and privacy

- Android 12+ requires runtime `BLUETOOTH_SCAN` and `BLUETOOTH_CONNECT`; use `neverForLocation` for scan if Jesselicious never derives physical location. The manifest currently has `BLUETOOTH_CONNECT` but no dedicated `BLUETOOTH_SCAN`.
- Android 7-11 discovery may require legacy Bluetooth/location permission behavior depending on scan strategy. Keep those requirements explicit and avoid requesting broad location permission on Android 12+.
- Bluetooth/device reading is local and should work without enabling AI, cloud, trainer sharing, or internet access. A local driver may still need one-time device credentials if the vendor encrypts its BLE protocol.
- Distinguish direct BLE readings from vendor/Health Connect history. Do not claim all data comes directly from a device when the app is reading vendor records that may already contain derived or cloud-synchronized values.
- Pairing or reading must show the selected device, requested metrics, active connection, stop/disconnect, and deletion/unpair actions. Device addresses or diagnostic names are sensitive identifiers and must not be uploaded without separate consent.
- BIA/body-composition values are vendor/model estimates. Store and display their provenance and optional confidence/limitations; do not present them as clinical measurements.

#### Release decision criteria

- A driver is eligible for release only after captured fixtures, parser unit tests, a real-device checklist, explicit capability metadata, permission-denial/offline tests, and documented licensing/attribution.
- Prefer broad standards over many brittle vendor drivers. A standard scale driver plus one proven cheap scale may provide better value than a large unsupported catalog.
- Treat FOSS compatibility lists as leads and captured evidence, not guarantees. A driver requires a physical model, exact UUID/advertisement metadata, packet fixtures, and protocol/license provenance before release.
- Keep unsupported devices discoverable in a diagnostic path but do not save guessed values. “Seen but unsupported” should lead to a model/request workflow, not fabricated measurements.
- If the pilot succeeds, direct BLE and Health Connect can share one ingestion review screen; they do not require separate user data models.

### 13. FOSS feature sweep: additional candidates

**Status:** Research backlog; prioritize native value and low-scope adapters before broad platforms.
**Purpose:** Record useful patterns found in current F-Droid/GitHub fitness projects while avoiding a second logger, second nutrition app, or copied commercial workflow.

#### Strong candidates

1. **Attachable workout execution blocks**
   - Jesselicious already has a circuit player, timed/hold exercises, rest alarms, warm-up set generation, and a live session. The missing product surface is composition: attach a named mobility/activation/conditioning/cooldown block before or after a strength routine, rather than requiring the trainee to leave the routine and open a separate timer.
   - Add work/rest cycles, rounds, unilateral-side changes, optional reps/countdown, and “continue to strength session”/“finish session” transitions. Keep the normal set logger and circuit player unchanged when no block is attached.
   - Research audio ducking so spoken phase cues temporarily lower background music and restore it. Count for me and a small GPL interval-timer implementation demonstrate the mechanism; audio focus must be opt-in and must not take ownership of unrelated media longer than the cue.
   - Add a conservative estimated finish time during the live session. Do not promise a deadline when rest time or remaining sets are unknown.
   - Inspiration: OpenHIIT (MIT), Count for me (GPL-3.0+), Ironvellum (GPL-3.0+), Feeel (timed home-workout flow).

2. **Calendar, adherence, skip, and move**
   - Jesselicious has weekly routines and a history calendar but no explicit planned-versus-completed-versus-missed workflow or safe rescheduling semantics.
   - Let a trainee distinguish: completed, moved, skipped with reason, replaced by another workout, and simply not reached. Preserve the original plan date and record the reason/cause separately.
   - Moving one planned workout should validate collisions and weekly volume; do not silently reorder the routine, reset progression, or hide missed work.
   - Export selected plans to standards-based `.ics` calendar events. Calendar export is a one-way convenience, not cloud sync.
   - Endurance Coach already provides tested move and ICS export patterns. Jessie should adapt the interaction and validation, not the endurance plan schema.

3. **Goal projections and milestones**
   - RepForge demonstrates goal completion estimates and readiness-adjacent Health Connect views. Jesselicious has records, progression, and weekly goals but not a cautious forecast.
   - Show a target, current rate, recent trend, confidence range, and next checkpoint. Require enough observations and degrade to “not enough data” or a non-numeric milestone.
   - Do not estimate injury risk, guaranteed achievement dates, body-fat outcomes, or medical readiness from sparse data. Projections must be editable/disableable and must not change a plan.

4. **Explainable substitutions**
   - A swap UI already exists and equipment matching is part of the data model. Improve the next step rather than add another swap screen.
   - Rank alternatives using movement pattern, muscles, equipment/place, unilateral state, bodyweight/load type, and saved preference; label why each option fits.
   - Keep pain/limitation substitutions conservative. A trainee can select “avoid this movement today,” but the app must not diagnose or prescribe rehabilitation. The coaching skills provide conservative wording; the user remains responsible for the substitution.
   - Preserve the original routine history while logging which replacement was actually performed.

5. **Bodyweight progression ladders**
   - Kalimory and Ironvellum demonstrate the useful pattern: a movement progression with prerequisites, clear standards, and the next step after successful practice.
   - Jessie should store optional skill ladders independently from ordinary PRs: for example supported version → lower assistance → full movement, with user-defined readiness and no forced form claims.
   - Start with a small curated set such as push-up, pull-up/chin-up, pistol-squat support, hanging, dip, and core holds. Avoid claiming a large “calisthenics certification” system.

6. **Portable trainer/trainee handoff**
   - Jesselicious already creates reports and plan PDFs/Markdown, and a trainer marketplace/cloud relationship is planned. The first new slice can be much smaller: choose fields and date range, preview exactly what is included, then create an expiring read-only file/handshake.
   - A later encrypted feed can take inspiration from LiftLog's end-to-end-encrypted sharing and wger's self-hosted multi-user/API model. Both are AGPL-3.0 ecosystems, so use them as architecture evidence unless the associated licensing/source-release decision is explicit.
   - Exclude mood, period, notes, photos, biometrics, nutrition, and body metrics by default unless separately selected.

#### Medium-priority observations

- **Hands-on execution quality:** Ironvellum's estimated finish time, warm-up checklist, back-off-set fill, live lock-screen workout, and one-tap carry-over are concrete UX leads. Most are already partly covered; audit the existing live session before implementing another overlap.
- **Small-step consistency:** Feeel-style short home routines and Office Break-style scheduled movement breaks can become optional circuit templates, not a separate habit system.
- **Outdoor/cardio recording:** RunnerUp and FitoTrack provide useful GPS, pace-zone, interval, route, and audio-cue patterns. This is lower priority than strength execution because Jessie is not currently a route tracker; implement only if user demand for run/cycle session capture becomes clear.
- **Community APIs and data portability:** wger's REST API and self-hostable server demonstrate useful automation. Jesselicious's self-host contract should be extended only where a real trainer/third-party use case exists; an API without a product workflow would create support and security cost.

#### Explicitly not added

- Another generic set/rep/rest logger: current capability is already broad.
- Another nutrition/food database: Jesselicious already has local food, meal-plan, barcode, and Open Food Facts paths.
- A universal AI plan generator: constrained routine drafting exists; future work should improve validation and UX before adding another model path.
- A generic social feed: use only if tied to an explicit trainer/trainee privacy workflow.
- Full GPS route tracking today: useful, but separate from the core gym product and potentially duplicative with RunnerUp/FitoTrack.
- Blindly porting wger, LiftLog, or Gadgetbridge code: wger/LiftLog/Gadgetbridge use AGPL-3.0; code reuse needs an explicit licensing/source-distribution decision.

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
| 2026-12-08 | Investigated | BLE measurement/device integration is feasible as a staged feature: standards-based scale first, selected proprietary driver second, smart-tape and FTMS pilots later. Health Connect remains complementary; the Silvergear/Tuya PR is usable as research but not production-ready. |
| 2026-12-19 | Removed | Direct scale integration and heart-rate reading were removed; Health Connect weight import remains. |

## Evidence and Limitations

- Landscape: [app-feature-landscape-report.md](app-feature-landscape-report.md). Its scanner description is historical and has been superseded by the integrated scanner.
- Jesselicious: `lib/state/stats_state.dart` (`weekInsights`), `lib/services/food_scanner.dart`, `lib/screens/nutrition/scanner_screen.dart`, `lib/catalog/program_templates.dart`, `lib/state/mood_state.dart`, and `lib/state/period_state.dart`.
- GymCoach: `lib/program-generation.ts`, `lib/schemas/program-generation.ts`, and `lib/program-generation-recovery.test.ts` in the workspace's `gymcoach` project. Its source includes a gender field in a generation payload; use that terminology consistently if the capability is ported.
- Strength Training Coach: `skills/strength-training-coach/scripts/inspect_backup.py` and `tests/test_inspect_backup.py` in `strength-training-coach`.
- Endurance Coach: `src/schema/compact-plan.schema.ts`, `src/expander/expander.ts`, and `tests/cli/validate-command.test.ts` in `endurance-coach-skill`.
- GymGenie: `features/exercise/pose-vision-controller.ts` and `tests/unit/mediapipe-vision.test.ts` in `GymGenie`.
- Personal Trainer Skill and Thesis Verifier: curated evidence/confidence conventions and source/link audit patterns in `personal-trainer/references/evidence.md` and `src/thesis_verifier/link_audit.py`.
- openScale: [supported scale matrix](https://github.com/oliexdev/openScale/wiki/Supported-scales-in-openScale), [GPL-3.0 repository](https://github.com/oliexdev/openScale), and [PR #1559](https://github.com/oliexdev/openScale/pull/1559). The PR was open/not merge-clean and awaiting real-device/advertisement validation at the research date.
- Bluetooth SIG: [Weight Scale Service](https://www.bluetooth.com/specifications/specs/weight-scale-service-1-0-1/), [Body Composition Service](https://www.bluetooth.com/specifications/specs/body-composition-service-bcs/), and [Fitness Machine Service](https://www.bluetooth.com/specifications/specs/fitness-machine-service-1-0-1/).
- Android: [Health Connect data types](https://developer.android.com/health-and-fitness/health-connect/data-types), [Health Connect setup](https://developer.android.com/health-and-fitness/health-connect/get-started), and [Bluetooth permissions](https://developer.android.com/develop/connectivity/bluetooth/bt-permissions).
- Smart tape evidence: the [RENPHO RF-BMF01 experimental Web Bluetooth decoder](https://github.com/akunopaka/smart-e-tape-measure-web-bluetooth), which currently reports one tested physical unit and a proprietary custom service. It is evidence of feasibility, not broad compatibility.
- Budget scale ecosystem: [BLE Scale Sync](https://github.com/KristianP26/ble-scale-sync) is GPL-3.0 and reports 43 protocol adapters plus a standard Bluetooth WSS/BCS catch-all; its [supported-scale matrix](https://blescalesync.dev/guide/supported-scales) is particularly useful for exact model, QN, Chipsea, broadcast-only, pairing, and credential limitations.
- RENPHO protocol evidence: [QN scale guide](https://blescalesync.dev/guide/scales/qn) covers ES-CS20M/ES-32MD/Elis 1 and firmware dialect differences; [RENPHO scale guide](https://blescalesync.dev/guide/scales/renpho) separately covers R-MSC04, newer ES-CS20M on `0x1A10`, ES-WBE28, A-R003, and ES-26BB-B. RENPHO Health also provides vendor-app/Google Health integration, but that is a separate fallback path from direct BLE.
- Silvergear/Action evidence: [Action Spain article `3005338`](https://www.action.com/es-es/p/3005338/balanza-inteligente/), the supplied PR #1559 Tuya handoff, [Silvergear article 108](https://silvergear.eu/en/health/bluetooth-smart-scale-black/), and current Silvergear/Amazon listings. Keep the exact article/model/batch and advertised GATT services with every result because the retail brand spans multiple suppliers/protocols.
- Budget fitness equipment ecosystem: [QZ/QDomyos-Zwift](https://github.com/cagnulein/qdomyos-zwift) is GPL-3.0 and documents broad named bike/treadmill/rowing support, but describes unsupported cases and black-box HCI capture as the usual source for new drivers. Its [compatibility matrix](https://github.com/cagnulein/qdomyos-zwift/wiki/Equipment-Compatibility) should be treated as model-level evidence, not an umbrella guarantee.
- Standard/protocol references: [Cycling Speed and Cadence Service](https://www.bluetooth.com/specifications/specs/cycling-speed-and-cadence-service/), [GoldenCheetah](https://github.com/GoldenCheetah/GoldenCheetah) (GPL-3.0 desktop cycling/trainer software), and [RunnerUp](https://github.com/jonasoreland/runnerup) (GPL-3.0 Android GPS/HRM/BLE/ANT+ patterns).
- Gadgetbridge: [the ecosystem](https://gadgetbridge.org/gadgets/) is useful for wearable, HR sensor, scale, and niche-device research, but [its project license is AGPL-3.0](https://github.com/Freeyourgadget/Gadgetbridge/blob/master/LICENSE). Do not copy protocol code into Jesselicious until the combined-work licensing consequence is reviewed; use its compatibility evidence independently.
- Band references: [Gadgetbridge Xiaomi devices](https://gadgetbridge.org/gadgets/wearables/xiaomi/), [Gadgetbridge Zepp OS support](https://gadgetbridge.org/basics/topics/zeppos/), [Samsung Health Connect documentation](https://developer.samsung.com/health/blog/en/accessing-samsung-health-data-through-health-connect), [Bluetooth Heart Rate Service](https://www.bluetooth.com/wp-content/uploads/Files/Specification/HTML/HRS_v1.0/out/en/index-en.html), and [Physical Activity Monitor Service](https://www.bluetooth.com/wp-content/uploads/Files/Specification/HTML/PAMS_v1.0/out/en/index-en.html). Fit3-specific live-HR reports were treated as firmware evidence, not a guarantee of full device support.
- Amazon Spain shortlist: products above are listed as currently discoverable Amazon.es links, but the exact model/offer must be verified before purchase; this is a pilot-return list rather than an endorsement or price commitment.
- The WebStorm checkout is outside the indexed workspace and has uncommitted changes. This comparison is feature-level and not an exhaustive audit. Source test files were inspected as maturity evidence; their test suites were not run as part of this planning exercise.
- FOSS feature sweep: [LibreFit](https://f-droid.org/packages/org.librefit.app/) (GPL-3.0+); [RepForge](https://f-droid.org/packages/com.devasy.repforge/index.html) (Apache-2.0); [Ironvellum](https://f-droid.org/packages/com.ironvellum.app/) (GPL-3.0+); [Count for me](https://f-droid.org/packages/com.al.countforme/) (GPL-3.0+); [OpenHIIT](https://github.com/a-mabe/OpenHIIT) (MIT); [RunnerUp](https://f-droid.org/packages/org.runnerup.free/) (GPL-3.0); [FitoTrack](https://f-droid.org/packages/de.tadris.fitness/); [Kalimory](https://f-droid.org/packages/io.github.wildebeast2521.kalimory/); [wger](https://github.com/wger-project/wger) (AGPL-3.0+); and [LiamMorrow/LiftLog](https://github.com/LiamMorrow/LiftLog) (AGPL-3.0).
- Feature claims were verified against official F-Droid/project pages and current repository READMEs. They are inspiration targets, not proof of code portability, release quality, or license suitability for copying into Jesselicious.
