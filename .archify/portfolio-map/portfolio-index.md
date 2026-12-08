# Projects Map for Jesselicious Port Discovery

Scope: 13 Git repositories found under `/home/rebecca/Projects`. All 13 have ready full-mode CBM indexes. This is discovery only; no application code was ported or changed.

## Repository Maps

| Repository | CBM nodes / edges | Archify map | Distinguishing capability |
|---|---:|---|---|
| `AI-Fitness` | 110 / 234 | [Code Analysis Atlas](../../../AI-Fitness/.archify/code-analysis/analysis/repo.analysis.html) | Small Flask + HTML/JS workout, diet and chat prototype; Atlas analyzed 3 JS files and reports 1 Python file as another language. |
| `ai-fitness-planner` | 380 / 1,157 | [Code Analysis Atlas](../../../ai-fitness-planner/.archify/code-analysis/analysis/repo.analysis.html) | Streamlit client and FastAPI planning API, with agent orchestration and Mongo/vector nutrition search. |
| `ai-gym-coach` | 132 / 206 | [Skill workflow tree](../../../ai-gym-coach/.archify/tree-gym-coach-skill/gym-coach-skill.html) | Documentation-only coach skill: verification-first, privacy-first workflows and modular references. Code Analysis found no source files to map. |
| `endurance-coach-skill` | 8,295 / 42,646 | [Code Analysis Atlas](../../../endurance-coach-skill/.archify/code-analysis/analysis/repo.analysis.html) | TypeScript CLI and web viewer, compact workout templates, plan expander, SQLite, Strava and export modules. |
| `gym-ai-trainer` | 357 / 590 | [Code Analysis Atlas](../../../gym-ai-trainer/.archify/code-analysis/analysis/repo.analysis.html) | OpenCode coach skills and plugins, including Hevy API, routine operations and progress analysis. |
| `gymcoach` | 8,741 / 33,378 | [Code Analysis Atlas](../../../gymcoach/.archify/code-analysis/analysis/repo.analysis.html) | Full-stack Next.js training tracker with sessions, programs, LLM/provider integration and extensive automation/test tooling. |
| `GymGenie` | 1,454 / 4,211 | [Code Analysis Atlas](../../../GymGenie/.archify/code-analysis/analysis/repo.analysis.html) | Full-stack workout app with session/history flows, analytics, coaching endpoints and exercise/pose visualization components. |
| `GymMane` | 15,211 / 73,543 | [App, server and MCP architecture](../../../GymMane/.archify/architecture-gymmane/gymmane.html) | Direct upstream: Flutter app, optional self-hosted web server and separate read-only MCP backup/state reader. |
| `jesselicious-core` | 15,716 / 71,139 | [App and persistence architecture](../architecture-jesselicious-core/jesselicious-core.html) | Target Flutter app, shared fit state, local persistence, web server link, self-hosted server and wearable/platform services. |
| `jesselicious-food-scanner` | 629 / 2,831 | [Barcode-to-GymMane architecture](../../../jesselicious-food-scanner/.archify/architecture-food-scanner/food-scanner.html) | Android/Kotlin barcode scan, Open Food Facts lookup, SQLite cache, manual entry and GymMane share payload. |
| `personal-trainer-skill` | 119 / 177 | [Coach workflow tree](../../../personal-trainer-skill/.archify/tree-personal-trainer/personal-trainer.html) | Documentation-only training/nutrition coach with persistent athlete data, evidence references and onboarding. |
| `Royal-Fitness-` | 2,097 / 4,701 | [Code Analysis Atlas](../../../Royal-Fitness-/.archify/code-analysis/analysis/repo.analysis.html) | Large TypeScript fitness platform with Gemini/health workflows, Firebase/context, automation and messaging integrations. Review privacy, clinical and external-service constraints before considering any adaptation. |
| `strength-training-coach` | 199 / 407 | [Code Analysis Atlas](../../../strength-training-coach/.archify/code-analysis/analysis/repo.analysis.html) · [Skill and inspector tree](../../../strength-training-coach/.archify/tree-strength-coach/strength-training-coach.html) | Training-coach skill plus a read-only Python inspector for GymMane/OpenGym ZIP/JSON backups and synthetic tests. |

## Early Port Candidates

These are investigation leads, not approved choices:

| Priority to investigate | Source | Candidate behavior | Likely Jesselicious destination |
|---|---|---|---|
| Direct and bounded | `jesselicious-food-scanner` | Barcode lookup, nutrition normalization, local product cache and share/import contract. | Core food library/nutrition entry flow; first compare the existing food model and decide whether scanner remains a companion or becomes an app feature. |
| Direct and bounded | `strength-training-coach` | Read-only GymMane/OpenGym backup inspection with explicit missing-data handling and fixtures. | Backup import/preview, validation and migration tests; compare with existing core import/backup logic before reuse. |
| Compatibility baseline | `GymMane` | Upstream changes to shared Flutter behavior, models, state, server and MCP data access. | Jesselicious core, preserving its branding, UX, localization and existing extensions. Use upstream-delta and contract checks before each proposal. |
| Medium, potentially high value | `endurance-coach-skill` | Template DSL, plan expansion, export formats and Strava-linked workflows. | Training-plan/templates or export subsystem; map sport/model assumptions and target-platform constraints first. |
| Medium, larger integration | `gymcoach` | Program/session domain, LLM provider abstraction, integrations and mature test/automation patterns. | Adapt selected domain or provider patterns to Dart/server; do not port its web UI or database wholesale. |
| Exploratory UI/feature | `GymGenie` | Exercise visualization, pose preview, workout/session analytics. | A narrowly scoped exercise-preview or feedback feature; assess assets, licensing, runtime cost and user value first. |
| Research-only until reviewed | `ai-fitness-planner`, `Royal-Fitness-` | Agentic plan generation, nutrition search, health analysis and automation patterns. | Only isolated, safety-reviewed capabilities; verify external APIs, privacy/data flow, model assumptions and clinical boundaries before planning a port. |
| Workflow inspiration | `ai-gym-coach`, `personal-trainer-skill`, `gym-ai-trainer` | Verification-first coaching, privacy rules, evidence references, Hevy workflows and progressive disclosure. | Product behavior, optional coaching prompts or documentation; these repos are skills/docs, not drop-in app modules. |
| Low priority without a specific feature | `AI-Fitness` | Small workout/diet/chat prototype. | Revisit only if a specific, independently useful flow is found; current indexed code surface is small. |

## Suggested Next Pass

1. Select the first capability to investigate, likely scanner import, backup inspection, or a specific GymMane delta.
2. Run the corresponding CBM feature matrix, contract comparison and dependency map across source and target.
3. Produce an approved port plan with target extension points and focused tests; keep the app untouched until a feature is explicitly selected for implementation.

## Coverage Notes

- CBM reports all 13 projects as `ready`; parse-partial counts are: AI-Fitness 4, GymGenie 1, GymMane 5, Royal Fitness 1, endurance-coach-skill 7, gymcoach 17, Jesselicious core 5, food scanner 1, and 0 for the other four. CBM marks these files as indexed best-effort, but specific constructs may be missing.
- The eight `.docx` files under Jesselicious `assets/docs/context/` are excluded from CBM because `/assets/docs/context/` is in `.gitignore`, even though the path is not in `.cbmignore`. They were not converted or read for this code-repository map. Converting them in place would not make the gitignored subtree queryable; decide separately whether to relocate converted Markdown or change indexing policy.
- Archify Code Analysis produced useful Atlas maps for the source-heavy projects. It analyzed a selected language adapter per repo; see each report's coverage panel for files excluded, other languages, and findings. The three native Architecture diagrams and three Trees passed schema, delivery and provenance checks. Automated browser-check was skipped for those artifacts because no native Chrome/Chromium executable is installed; the Jesselicious core diagram was opened and visually inspected in the integrated browser after a title repair.
- The Jesselicious core tree is dirty from existing local work. Its architecture diagram pins the committed `HEAD` and cites tracked source only; untracked context and skill files were not used as source evidence.