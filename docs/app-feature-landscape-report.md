# App Feature Landscape and Jesselicious Opportunities

**Prepared:** 2026-12-06
**Scope:** 15 indexed projects in the local Projects registry: 9 user-facing apps/products and 6 supporting coaching or developer tools. Jesselicious core is included as the comparison target.

## Executive Summary

Jesselicious already has a broad offline-first training log: routines and weekly plans, exercise progression, deloads, nutrition, exercise and food libraries, imports/exports, Health Connect, Strava FIT export, wearables, self-hosting, and a separate barcode scanner. Most tracker features seen elsewhere are therefore not clear gaps.

The most useful additions to investigate are:

1. An internal, opt-in, one-exercise form-coaching prototype inspired by GymGenie, evaluated directly in the gym before deciding whether it survives into a releasable feature.
2. A structured coaching insight flow inspired by GymCoach and the coaching-agent projects, using the athlete's own training data and requiring approval before plan changes.
3. A validated, template-based plan-generation workflow inspired by Endurance Coach, if AI plan creation is added to the product.
4. More explicit nutrition-to-training coordination inspired by AI Fitness Planner, built on Jesselicious's existing nutrition and meal-plan capabilities.

The tables below distinguish implemented features from planned or configuration-dependent ones. The recommendations are product ideas, not a claim that source code should be copied.

## Product Apps

| Project | Product type | User-facing feature inventory | Evidence and maturity notes |
|---|---|---|---|
| **AI Fitness** | Basic web fitness app | Registration and login; fitness dashboard; BMI calculator; personalized workout and diet suggestions; progress logging and visualisation; chatbot for weight loss, muscle gain, stamina, and rest. | README plus Flask routes and HTML/JS pages. Small, straightforward web app; backend has alternative Node and Python implementations. |
| **GymGenie** | Browser-based AI exercise tutor | Webcam-based pose tracking processed in the browser; rep counting and deterministic form checks for squats, push-ups, curls, shoulder presses, and lunges; spoken feedback; multi-tier AI coaching with local fallback cues; 3D pose avatar; workout/rest lifecycle; workout history and analytics; profile/authentication. | README and `FEATURES.md` describe implemented modules. The product deliberately does not upload camera video or raw pose landmarks. |
| **GymMane** | Offline-first Android gym log; web/self-hosted and Wear OS surfaces | Body-map workout selection; set logging with warm-up/drop/failure/rest-pause/cluster sets, RPE/RIR, supersets, and rest timer; routines, rotations, progression and deloads; 500+ exercises and custom media; equipment-aware exercise selection; journal; records, strength curves, activity and muscle maps, photos, body measurements; calculators, widgets, NFC shortcut; nutrition and meal prep; imports from several trackers; CSV/ZIP backup; Health Connect and Strava FIT export; optional self-hosting and read-only MCP access. | README and codebase index. Nutrition and Wear OS are identified as beta; self-host and integrations require setup. Jesselicious is already based on this project, so most of this is shared product lineage rather than a new port target. |
| **Royal Fitness** | Gym operations and member fitness management | Member, membership, package, staff, billing/payment, lead/CRM, expenses, attendance, and scheduling modules; member portal; workout and diet planning; AI-assisted workout changes and health-oriented modules; nutrition, wearable/health dashboards, voice/vision surfaces; WhatsApp, Google Business, Firebase/Supabase, and automation integrations. | README explicitly says modules are present but integrations/features may require provider setup and testing. AI medical/diagnostic claims are not treated as validated capabilities or recommended features. |
| **AI Fitness Planner** | AI meal and workout planner | Profile-based calorie and macro targets; coordinated agents for profile, meal, workout, plan coordination, and summary; workout plans based on equipment and experience; meal plans using USDA food data; semantic/hybrid food search and dietary filters; workout/rest-day variations and meal timing; Docker deployment with Streamlit UI and FastAPI. | README and indexed API/workflow modules. Strong idea source for plan coordination and real-data-backed food search; AI outputs still need review and validation in any adaptation. |
| **GymCoach** | Self-hosted workout tracker with optional AI coach | Fast offline-first set logger; free sessions and programs; exercise/equipment catalog; progression, readiness, deload and return-to-training adjustments; strength and muscle-volume analytics; cardio sessions; FIT/TCX/GPX and Apple Health/Strava imports; program templates and AI generation; weekly debrief and grounded chat; user-selected hosted or local model; data export, PWA, MCP connector, self-hosting, and user-owned storage. | README and indexed app modules. Some provider combinations are documented as stub-tested rather than live-tested. Coach is optional; the tracker works without an AI key. |
| **Jesselicious core** | Offline-first mobile training app with optional self-hosted web/server and Wear OS surfaces | Body-map training; detailed set/session logging; routines and weekly plans; progression and deloads; exercise library and custom media; progress records, maps, measurements, photos, reminders, calculators and widgets; nutrition beta with foods, recipes, water, supplements and meal plans; imports/exports; Health Connect and Strava FIT export; local-first privacy; self-hosting and wearable support. Trainer marketplace, trainer-trainee features, AI coaching, and cloud sync are described as planned/optional. | README plus indexed feature paths including nutrition, recovery, imports, FIT, reminders, and server link services. Current versus planned features are separated in README; this is the target product. |
| **Jesselicious Food Scanner** | Companion Android barcode scanner | Barcode scan; product lookup against Open Food Facts; nutrition-entry creation; manual product entry; share/import into Jesselicious or GymMane; scan history; settings and language choices; app update/download flow. | README and indexed Android implementation/tests. Product data depends on database availability and should be checked against packaging. |
| **Endurance Coach** | AI-assisted endurance plan authoring CLI and web viewer | Event-specific run/triathlon plans; manual athlete data or Strava activity sync; schema-validated compact YAML plan format; reusable workout templates; expansion to detailed workouts; browser calendar to edit, move, and complete sessions; HR/power/pace zones; local browser data; ICS, FIT, ZWO, and ERG/MRC exports. | README and indexed CLI, schema, template, expander, Strava, and viewer modules. The useful product lesson is constrained, validated plan composition, not unbounded AI-generated plan structures. |

## Supporting Coaching and Developer Projects

| Project | Project type | Feature inventory | Relevance to Jesselicious |
|---|---|---|---|
| **AI Gym Coach** | Local coaching-agent skill | Local-only athlete profiles and logs; evidence-informed strength and nutrition coaching; training periodisation and volume landmarks; meal prep and grocery lists; biomarker context; movement screening; pain-regression guidance; supplement evidence tiers; persistent plans and dated session notes. | Coaching workflow and persistent-data patterns. Medical and biomarker features require careful safety boundaries and are not an app feature recommendation as-is. |
| **Gym AI Trainer** | Hevy-connected coaching agent | Hevy API or CSV access; athlete profile and monthly goals; exercise trends and plateau/regression analysis; progressive-overload, deload, recovery/rest, and goal-adjustment suggestions; local user data and conversation history. | Useful model for data-grounded, goal-aware coaching. Jesselicious already supports several tracker imports and progression mechanics, so focus on the coaching interpretation layer. |
| **Personal Trainer Skill** | Cross-agent trainer/nutritionist system | Persistent profile, exercise preferences, lift log, active programme, and nutrition files; onboarding; RPE-based progression; meal planning and macro targets; evidence references and confidence levels; append-only session history. | Good concepts for explainable coaching, persistence, athlete preferences, and evidence provenance. Most user data surfaces would need native Jesselicious UX rather than agent workspace files. |
| **Strength Training Coach** | Strength-coaching skill and backup inspector | Routine and weekly training review; exercise substitutions based on equipment/preferences; GymMane/OpenGym backup inspection; separation of recorded facts from inference; safety-oriented, read-only backup analysis. | Useful review/reporting patterns and conservative data interpretation. Jesselicious should retain its own import contracts and never mutate user backups during inspection. |
| **Thesis RAG Engine** | Research knowledge-base CLI | Document extraction and chunking; local vector/keyword retrieval; metadata filters; ISBN and bibliography handling; evaluation scripts. | Not a fitness app. A possible future pattern for searching vetted coaching references, but only with curated sources and transparent citations. |
| **Thesis Verifier** | Research quality-audit CLI | Claim, attribution, schema, link, and document-hygiene checks; structured findings and reports. | Not a fitness app. The transferable idea is automated quality checks for generated plans or evidence references, not its thesis-specific rules. |

## Ideas Worth Implementing in Jesselicious

| Priority | Idea and source lesson | Jesselicious status | Recommended route | Why it is interesting / first slice |
|---|---|---|---|---|
| **1 - Prototype** | **On-device exercise-form cues** (GymGenie) | Not listed among current Jesselicious features; camera-based coaching would be a new capability. | **Rebuild the idea as a removable, dev-gated experiment**, beginning with one exercise and founder-led gym evaluation. Do not copy detector code by default. | GymGenie demonstrates a browser proof of concept, not a production-validated native feature. Jesselicious can evaluate it immediately while keeping connected-model and retention paths explicitly opt-in. |
| **2 - High** | **Training-data-grounded coaching debrief** (GymCoach, Gym AI Trainer, coaching skills) | AI coaching is planned; Jesselicious already has training history, goals/progression, recovery, and nutrition data to ground it. | **Build natively** around a compact, explicit context payload and a provider interface. Keep generated changes as suggestions until the athlete approves them. | A weekly summary could explain one or two signals, cite the sessions that caused them, and offer editable next steps. Make AI optional, disclose exactly what data is sent, and support local/self-hosted or user-supplied providers where feasible. |
| **3 - High** | **Constrained plan generation** (Endurance Coach) | Routines and weekly plans exist; AI coaching is planned, but the README does not describe an AI programme-generation workflow. | **Rebuild the pattern** using Jesselicious plan models, templates, validation, and preview. | A finite set of reusable workout blocks plus validation is safer and easier to edit than accepting arbitrary generated structures. First slice: generate a draft routine from goal, schedule, equipment, and experience; validate it; preview every workout; require explicit save. |
| **4 - Medium** | **Nutrition adjusted to training/rest days** (AI Fitness Planner) | Nutrition and meal plans are already present in beta; workout context is also available. | **Extend existing nutrition**, rather than porting a separate planner or food database. | Offer optional training-day/rest-day targets and meal timing around a scheduled session, with dietary filters and transparent assumptions. Start with a planning view; avoid presenting estimates as clinical advice. |
| **5 - Medium** | **A single prioritized home insight** (GymCoach) | Progress, recovery, reminders, and workout history already exist; the exact ranking of today's most useful insight is not established by the README. | **Adapt the product pattern** using Jesselicious-owned rules and data. | A compact insight could surface a due recovery action, a meaningful progress record, or an approaching routine session. Begin with deterministic rules and links to the underlying data; no AI call is needed. |
| **6 - Research** | **Evidence/reference retrieval for coach answers** (AI Gym Coach, Personal Trainer Skill, Thesis RAG Engine) | No evidence-citation library is described in the current product README. | **Build a small curated source layer**, not a general RAG system initially. | For coaching claims, show source, date, and confidence. Start with a hand-reviewed reference catalog and deterministic links; consider retrieval only if the catalog grows enough to justify it. |

## On-Device Form Coaching Investigation

### Current conclusion

**Build an internal prototype, not a public production feature.** Across the adjacent projects, GymGenie is the only credible pose-coaching reference, but it is a Next.js/browser implementation whose unit tests establish mathematical and lifecycle behavior rather than native-device, accessibility, or coaching accuracy. Royal Fitness has a camera-analysis surface, but it uploads captured JPEG frames to Gemini and uses simulated motion/rep metrics; it is unsuitable as an on-device reference but may illustrate an explicit connected-provider mode. The remaining adjacent fitness projects provide coaching text, exercise analysis, or ordinary camera capture rather than real-time pose coaching.

The leading one-exercise candidate is a **dumbbell biceps curl**, because its deterministic checks require fewer full-body landmarks and camera placement is simpler than a squat, lunge, push-up, or overhead press. The founder/operator can run the exercise scenarios, record what was expected versus observed, tune the thresholds, and decide whether to retain the prototype.

### What the adjacent projects establish

| Project | Relevant evidence | Assessment |
|---|---|---|
| **GymGenie** | Client-side MediaPipe Pose Landmarker; five deterministic angle detectors; camera cleanup and fallback handling; GPU-to-CPU fallback; mocked detector, camera, and lifecycle tests; local voice cues with an optional server AI tier. | Strongest exercise-rule and lifecycle reference. The checked-in project is MIT-licensed and its `@mediapipe/tasks-vision` package is Apache-2.0. Its browser implementation does not establish native Jesselicious performance or exercise-cue accuracy. Jesselicious now has a stronger integration reference: Google's first-party Flutter package described below. |
| **Royal Fitness** | Captures a camera frame, sends the JPEG to Gemini every four seconds, displays short form feedback, and renders synthetic rep/velocity/symmetry values. | Not an on-device or offline pattern. The simulated metrics could be mistaken for measured performance, and no repository license was found for the code. Do not use it as a source or product model. |
| **Jesselicious and GymMane** | Existing camera permission is used for photos/barcode-related flows, but no pose runtime, inference lifecycle, or form model is present. | Native camera scaffolding is available; the pose stack would still be a new dependency and architecture. |
| **Other adjacent projects** | Coaching skills discuss movement review, regressions, and safety boundaries, but do not provide camera-to-pose inference. | Useful for cue wording and conservative safety rules, not as technical evidence for real-time form coaching. |

### Feasibility and release requirements

1. **Use a documented, pinned model/runtime pair.**
   - Google's current official Flutter package is `mediapipe_vision` 0.6.0, published by verified publisher `google.dev`, under Apache-2.0. Its models are listed through the package and bundled at build time with pinned hashes.
   - The official Pose Landmarker model cards identify the Lite, Full, and Heavy bundles as Apache-2.0. The Lite bundle is 5.78 MB and its current published SHA-256 is `59929e1d1ee95287735ddd833b19cf4ac46d29bc7afddbbf6753c459690d574a`.
   - The linked AISoltani repository is no longer needed as the licensing source. Its MIT license covers its own code; the first-party Google Flutter package and LiteRT model card provide the direct package/model provenance and license evidence.
   - Record the exact pinned package/runtime/model versions and notices in `CREDITS.md` before release. The Apache-2.0 package/model terms are materially clearer than the earlier GymGenie-model provenance gap; this is not a legal opinion.

2. **The current Flutter integration changes the device floor.**
   - Google's current Flutter setup requires Flutter 3.44 or newer. The official Pose Landmarker supports an asynchronous `LIVE_STREAM` mode that accepts frames, drops stale work while busy, and returns results through a stream.
   - The Android requirement is API 28 / Android 9 or newer. Jesselicious currently sets `minSdk = 24` (Android 7), so the decision is either to raise the app-wide Android minimum to 9, implement an isolated module/install path that preserves older devices, or choose a different runtime. This is a compatibility choice, not a licensing blocker.
   - iOS 15, the current Jesselicious floor, satisfies the official setup's iOS requirement.
   - The Flutter command is not available in this session environment, so the actual installed Flutter version still needs verification before dependency installation.

3. **Connected behavior is acceptable when it is explicit and opt-in.**
   - Google states that MediaPipe processes image/video input on-device and does not send that input to Google servers.
   - The current Flutter package supports build-time model bundling: `bundle_models` downloads and SHA-256-verifies the model during development/CI, so bundled inference needs no model download at runtime. Run-time model downloads are opt-in and disabled by default.
   - Google's Flutter MediaPipe privacy guide says native runtimes send usage metrics to Google—task/running mode, latency, input counts, platform/version, and app ID/version—with no image, audio, or text payload. It says these uploads cannot be turned off through the package. Task close may wait for the upload or a timeout.
   - This resolves the earlier CDN question for native Flutter: a bundled model/runtime does not need the browser's jsDelivr WASM path. It does not make all runtime network behavior zero.
   - Jesselicious's policy is: the core app remains usable when connected features are not enabled; optional features may use the network or connected AI after explicit, feature-specific consent. A form-coaching screen must disclose which provider/mode is active, whether frames or metrics leave the device, whether data is retained, and how to disable it.
   - For the first local-pose prototype, disclose MediaPipe usage metrics separately from “camera frames stay on-device.” Blocking the metrics endpoint is possible at platform/network policy level, but the package documentation warns that close can wait for a timeout, so this must be tested rather than silently assumed.

4. **The model output is not itself an exercise judgment.**
   - The current task estimates 33 three-dimensional body landmarks, with normalized image coordinates, world coordinates relative to hip center, visibility, and presence probabilities. Detection, pose-presence, and tracking confidence options each default to 0.5.
   - MediaPipe's published figures describe pose-landmark performance and reference-device throughput, not exercise-specific rep or technique correctness.
   - GymGenie's parity tests compare TypeScript rules against Python fixtures. They do not compare output with expert-labelled athlete video, diverse body types, clothing, cameras, lighting, assistive devices, or constrained gym environments.
   - Rules such as “rep complete below/above an angle threshold” can be geometrically deterministic yet still generate unsafe or misleading advice from occlusion, a poor camera angle, mirroring, individual mobility differences, or unstable landmarks.

5. **Accessibility is part of the experiment design.**
   - GymGenie has ordinary keyboard/focus support and optional voice, but the live coaching panel does not provide a clear equivalent screen-reader live update, and most information is visual or audio.
   - The first private prototype can be tested visually and by the operator, but it must still have a visible active state, a plainly labelled stop action, and manual set logging. Before opening it to users, the same actionable state must be available to TalkBack/VoiceOver, with independent visual/text/audio/haptic channels, no color-only status, text scaling, and reduced-motion support.

6. **The safety floor governs what the app asserts or changes, not whether the trainer may test it.**
   - **No diagnosis or medical claims:** the feature may describe observable geometry (“elbow moved away from torso”) and advise stopping for pain, but it must not claim an injury, dysfunction, or treatment need. The qualified operator can compare those observations with their own assessment without the UI replacing that assessment.
   - **No forced range:** a cue may say “the configured threshold was reached/not reached,” but it must not pressure the athlete to increase depth, extension, or symmetry beyond a comfortable, self-selected range. Thresholds are experiment settings, not universal standards.
   - **No automatic accepted rep or plan change:** the prototype may display and record a *candidate* rep in an evaluation panel, but only confirmation may add it to a set. It must never alter weight, targets, range, progression, or the routine.
   - **No confident feedback under uncertainty:** missing pose, low visibility/confidence, occlusion, wrong camera angle, or multiple people must produce “uncertain/not detected” and disable corrective cues. The operator can inspect raw metrics in a dev-only panel for debugging.
   - **Scenario testing is encouraged:** the trainer can deliberately test fast/slow reps, partial range, elbow drift, torso swing, camera angle, occlusion, no-camera, and permission failure. The observations become the accuracy study for the internal prototype.
   - Frames and pose history remain transient by default. Opting into labelled research capture requires separate disclosure and deletion controls.

### Internal prototype versus release gates

An internal, single-operator prototype can begin before all public-release gates are complete. A widening user cohort should wait for the relevant release gate.

| Gate | Required evidence | Current result |
|---|---|---|
| **License/provenance** | Pin the official package/runtime/model, retain Apache-2.0 notices, record the model SHA-256, and update CREDITS. Required before public release. | **Substantially resolved:** official Flutter package and Lite model both identify Apache-2.0. The implementation still needs exact pinned versions/notices. |
| **Platform compatibility** | Verify Flutter 3.44+ and decide API 28 versus the current API 24 Android floor; set iOS privacy manifest required-reason declarations for the packaged libraries. | **Open:** current package requirements can be met by changing/branching the device floor, but that is a product compatibility decision. |
| **Processing disclosure/privacy** | Clearly identify local, BYOK, developer-model, or other connected mode; disclose native MediaPipe usage metrics, consent before frames/metrics, visible active state, no silent frame upload; separate opt-in for capture. | **Required for first private prototype:** model/input payloads can stay local while disclosed metadata/metrics use the network. |
| **Native performance** | One suitable device is sufficient for the founder spike. Record startup, first-result latency, inference time, dropped frames, battery/heat, GPU/CPU fallback, and task-close latency. | **Open:** exercise accuracy and performance are learned by running the prototype. |
| **Accuracy and uncertainty** | Founder-led labelled gym scenarios, expected/observed results, false-cue examples, confidence thresholds, and failure cases. Broaden participants only if useful after the operator evaluation. | **Authorized:** the internal operator is the initial evaluator. |
| **Safety floor** | Observable/not-diagnostic cues, stop language, no automatic plan/load changes, confirmed-only rep logging, and suppression on low confidence. | **Required in the first build:** dev metrics may be visible, but uncertain results remain clearly labelled. |
| **Accessibility** | Visible state, stop, and manual use in the private prototype; TalkBack/VoiceOver, scaling, contrast, and equivalent channels before widening release. | **Partially required now; full gate before user beta.** |
| **Experiment consent and control** | Just-in-time explanation, explicit opt-in, active indicator, stop, permission denial, reset/deletion, and visible experimental limitations. | **Required for first private prototype.** |

### Proposed first experiment

- Scope the implementation to biceps curls.
- Add `mediapipe_vision` as the primary native spike candidate, bundle the Lite pose model, and use `LIVE_STREAM`. Do not enable run-time model downloads for the baseline.
- Resolve the Flutter 3.44 and Android API 28 requirement before the dependency is committed. iOS 15 already meets the documented Flutter package floor.
- Offer an explicitly selected local/on-device mode and an opt-in connected/BYOK mode. The GGUF developer feature may simulate the latter for the two developers.
- Store no frames or landmarks by default; optional labelled capture is a separate research consent.
- Keep normal manual logging available. Candidate rep counts are evaluation output until the athlete confirms them.
- Use deterministic geometry and confidence/visibility thresholds first. Add model-assisted wording only as a separate optional path.
- Start with a dev flag on one device. The qualified operator evaluates real gym scenarios and decides whether to iterate or remove the feature.
- Remove, hide, or replace the prototype when it fails the operator's standards; do not wait for a broad release process to discover that result.

### External reference points

- [MediaPipe Pose Landmarker](https://developers.google.com/edge/mediapipe/solutions/vision/pose_landmarker)
- [MediaPipe Tasks Flutter setup](https://developers.google.com/edge/mediapipe/solutions/setup_flutter)
- [MediaPipe Flutter package (`mediapipe_vision`)](https://pub.dev/packages/mediapipe_vision)
- [Google Flutter MediaPipe privacy and licenses](https://github.com/google/flutter-mediapipe/blob/main/doc/privacy_and_licenses.md)
- [Official Pose Landmarker Lite model and SHA-256](https://huggingface.co/litert-community/MediaPipe-PoseLandmarker-Lite)
- [MediaPipe API Terms of Service and Privacy](https://developers.google.com/edge/mediapipe/legal/tos)
- [MediaPipe Apache-2.0 repository license](https://github.com/google-ai-edge/mediapipe/blob/master/LICENSE)
- [BlazePose GHUM 3D model card](https://storage.googleapis.com/mediapipe-assets/Model%20Card%20BlazePose%20GHUM%203D.pdf)

## What Not to Treat as a Gap

- **Routine building, detailed set logging, progression, deloads, exercise libraries, nutrition, and tracker imports** are already central Jesselicious capabilities.
- **Food barcode capture** already has a companion scanner project; improvement should focus on the handoff and product-data quality rather than duplicating the scanner.
- **Optional connected features do not remove the offline-capable core.** Users who do not opt in can continue using the app without connected AI, form coaching, or cloud features. Enabled paths must disclose their network and data behavior.
- GymMane is Jesselicious's upstream lineage, so many apparent “port ideas” are shared capabilities or existing foundations, not independent feature discoveries.

## Method and Caveats

- This inventory covers the user-visible feature surfaces of all 15 indexed workspace projects, not every function, screen, test, or configuration option.
- Evidence came from project READMEs, GymGenie's detailed `FEATURES.md`, CBM architecture/feature searches, and targeted source paths. Where a README described plans, beta modules, or provider-dependent integrations, the report preserves that qualification.
- A project being indexed does not prove every documented feature works in a production setup. In particular, Royal Fitness documents modules and integrations that may need configuration/testing; GymGenie and GymCoach document some provider/fallback boundaries; skill repositories describe agent workflows rather than standalone app screens.
- “Not listed” is not equivalent to “does not exist.” Recommendations call out likely opportunities based on documented surfaces and should be checked against the owning Jesselicious code path before implementation.
- Before porting source code, review the exact source license, Jesselicious's GPL-3.0 license and additional term, attribution requirements, and any third-party assets. The default recommendation here is to learn from the product idea and implement it in Jesselicious's own architecture.
- The form-coaching investigation is a feasibility and safety analysis, not medical advice, legal advice, or evidence that pose estimates are clinically accurate.

## Evidence Index

| Project | Primary evidence |
|---|---|
| AI Fitness | `AI-Fitness/README.md`; `Ai fitness web app/app.py`; `Ai fitness web app/public/` |
| GymGenie | `GymGenie/README.md`; `GymGenie/FEATURES.md`; `app/`, `components/`, `features/`, `services/` |
| GymGenie form-coaching research | `GymGenie/features/exercise/pose-vision-controller.ts`; `GymGenie/features/exercise/camera-controller.ts`; `GymGenie/config/exercises.ts`; `GymGenie/services/exercise/detectors/`; `GymGenie/tests/unit/detectors-parity.test.ts`; `GymGenie/tests/unit/mediapipe-vision.test.ts`; `GymGenie/LICENSE` |
| GymMane | `GymMane/README.md`; `GymMane/lib/screens/`; `GymMane/lib/services/`; `GymMane/MCP.md` |
| Royal Fitness | `Royal-Fitness-/README.md`; `Royal-Fitness-/lib/aiWorkout.ts`; `Royal-Fitness-/lib/aiDoctor.ts`; `Royal-Fitness-/utils/components/member/` |
| Royal Fitness camera form analysis | `Royal-Fitness-/lib/gemini.ts`; `Royal-Fitness-/utils/components/member/NeuralRepAnalyst.tsx`; `Royal-Fitness-/package.json` (no repository license found in the local project root) |
| AISoltani MediaPipe demo license | `https://github.com/AISoltani/MediaPipe_Pose_Face_Hand_Detection/blob/main/LICENSE` (MIT for the demo repository; not a grant for all MediaPipe packages/models) |
| AI Fitness Planner | `ai-fitness-planner/README.md`; `fast_api/app/api/agents.py`; `fast_api/app/api/langgraph_agents.py`; `fast_api/app/api/nutrition_search.py` |
| GymCoach | `gymcoach/README.md`; `lib/coach.ts`; `lib/program-generation.ts`; `lib/import/`; `components/session/` |
| Jesselicious core | `jesselicious-core/README.md`; `lib/screens/`; `lib/services/`; `docs/server-architecture.md` |
| Food Scanner | `jesselicious-food-scanner/README.md`; `app/src/main/java/de/gymmane/scanner/` |
| Endurance Coach | `endurance-coach-skill/README.md`; `src/schema/`; `src/templates/`; `src/expander/`; `src/viewer/` |
| AI Gym Coach | `ai-gym-coach/README.md`; skill references and templates |
| Gym AI Trainer | `gym-ai-trainer/README.md`; `.opencode/skills/hevy-api/`; `.opencode/skills/hevy-export/` |
| Personal Trainer Skill | `personal-trainer-skill/README.md`; `personal-trainer/references/`; `personal-trainer/assets/` |
| Strength Training Coach | `strength-training-coach/README.md`; `skills/strength-training-coach/`; `tests/` |
| Thesis RAG Engine | `thesis-rag-engine/src/thesis_engine/`; `thesis-rag-engine/evals/` |
| Thesis Verifier | `thesis-verifier/src/thesis_verifier/`; `thesis-verifier/tests/` |