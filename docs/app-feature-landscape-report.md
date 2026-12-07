# App Feature Landscape and Jesselicious Opportunities

**Prepared:** 2026-12-06
**Scope:** 15 indexed projects in the local Projects registry: 9 user-facing apps/products and 6 supporting coaching or developer tools. Jesselicious core is included as the comparison target.

## Executive Summary

Jesselicious already has a broad offline-first training log: routines and weekly plans, exercise progression, deloads, nutrition, exercise and food libraries, imports/exports, Health Connect, Strava FIT export, wearables, self-hosting, and a separate barcode scanner. Most tracker features seen elsewhere are therefore not clear gaps.

The most useful additions to investigate are:

1. An opt-in, privacy-preserving exercise-form coaching prototype inspired by GymGenie.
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
| **1 - Explore** | **On-device exercise-form cues** (GymGenie) | Not listed among current Jesselicious features; camera-based coaching would be a new capability. | **Rebuild the idea**, initially as an opt-in experimental module. Do not copy detector code by default. | Could make exercise media interactive and provide real-time cues without sending video to a server. Start with one or two exercises and deterministic angle-based feedback; test camera placement, accessibility, device performance, and false-positive handling before expanding. |
| **2 - High** | **Training-data-grounded coaching debrief** (GymCoach, Gym AI Trainer, coaching skills) | AI coaching is planned; Jesselicious already has training history, goals/progression, recovery, and nutrition data to ground it. | **Build natively** around a compact, explicit context payload and a provider interface. Keep generated changes as suggestions until the athlete approves them. | A weekly summary could explain one or two signals, cite the sessions that caused them, and offer editable next steps. Make AI optional, disclose exactly what data is sent, and support local/self-hosted or user-supplied providers where feasible. |
| **3 - High** | **Constrained plan generation** (Endurance Coach) | Routines and weekly plans exist; AI coaching is planned, but the README does not describe an AI programme-generation workflow. | **Rebuild the pattern** using Jesselicious plan models, templates, validation, and preview. | A finite set of reusable workout blocks plus validation is safer and easier to edit than accepting arbitrary generated structures. First slice: generate a draft routine from goal, schedule, equipment, and experience; validate it; preview every workout; require explicit save. |
| **4 - Medium** | **Nutrition adjusted to training/rest days** (AI Fitness Planner) | Nutrition and meal plans are already present in beta; workout context is also available. | **Extend existing nutrition**, rather than porting a separate planner or food database. | Offer optional training-day/rest-day targets and meal timing around a scheduled session, with dietary filters and transparent assumptions. Start with a planning view; avoid presenting estimates as clinical advice. |
| **5 - Medium** | **A single prioritized home insight** (GymCoach) | Progress, recovery, reminders, and workout history already exist; the exact ranking of today's most useful insight is not established by the README. | **Adapt the product pattern** using Jesselicious-owned rules and data. | A compact insight could surface a due recovery action, a meaningful progress record, or an approaching routine session. Begin with deterministic rules and links to the underlying data; no AI call is needed. |
| **6 - Research** | **Evidence/reference retrieval for coach answers** (AI Gym Coach, Personal Trainer Skill, Thesis RAG Engine) | No evidence-citation library is described in the current product README. | **Build a small curated source layer**, not a general RAG system initially. | For coaching claims, show source, date, and confidence. Start with a hand-reviewed reference catalog and deterministic links; consider retrieval only if the catalog grows enough to justify it. |

## What Not to Treat as a Gap

- **Routine building, detailed set logging, progression, deloads, exercise libraries, nutrition, and tracker imports** are already central Jesselicious capabilities.
- **Food barcode capture** already has a companion scanner project; improvement should focus on the handoff and product-data quality rather than duplicating the scanner.
- **Self-hosting and offline-first privacy** are established product principles. Cloud-dependent examples should remain optional and must not silently change those defaults.
- GymMane is Jesselicious's upstream lineage, so many apparent “port ideas” are shared capabilities or existing foundations, not independent feature discoveries.

## Method and Caveats

- This inventory covers the user-visible feature surfaces of all 15 indexed workspace projects, not every function, screen, test, or configuration option.
- Evidence came from project READMEs, GymGenie's detailed `FEATURES.md`, CBM architecture/feature searches, and targeted source paths. Where a README described plans, beta modules, or provider-dependent integrations, the report preserves that qualification.
- A project being indexed does not prove every documented feature works in a production setup. In particular, Royal Fitness documents modules and integrations that may need configuration/testing; GymGenie and GymCoach document some provider/fallback boundaries; skill repositories describe agent workflows rather than standalone app screens.
- “Not listed” is not equivalent to “does not exist.” Recommendations call out likely opportunities based on documented surfaces and should be checked against the owning Jesselicious code path before implementation.
- Before porting source code, review the exact source license, Jesselicious's GPL-3.0 license and additional term, attribution requirements, and any third-party assets. The default recommendation here is to learn from the product idea and implement it in Jesselicious's own architecture.

## Evidence Index

| Project | Primary evidence |
|---|---|
| AI Fitness | `AI-Fitness/README.md`; `Ai fitness web app/app.py`; `Ai fitness web app/public/` |
| GymGenie | `GymGenie/README.md`; `GymGenie/FEATURES.md`; `app/`, `components/`, `features/`, `services/` |
| GymMane | `GymMane/README.md`; `GymMane/lib/screens/`; `GymMane/lib/services/`; `GymMane/MCP.md` |
| Royal Fitness | `Royal-Fitness-/README.md`; `Royal-Fitness-/lib/aiWorkout.ts`; `Royal-Fitness-/lib/aiDoctor.ts`; `Royal-Fitness-/utils/components/member/` |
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