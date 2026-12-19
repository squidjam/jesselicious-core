---
name: cbm-gymmane-sync
description: 'Compare Jesselicious with its Gymmane upstream to find new upstream features and plan safe, compatible adaptations. Use for upstream feature tracking, porting, and maintaining behavioral compatibility without overwriting Jesselicious UX or branding.'
argument-hint: '[feature, upstream changes, or "scan for new features"]'
user-invocable: true
disable-model-invocation: false
---

# Track Gymmane Features in Jesselicious

Use codebase-memory-mcp to compare Gymmane upstream behavior with Jesselicious and identify features that may be adapted. Preserve Jesselicious-specific architecture, branding, visual design, localization, and user experience. Treat this as compatibility and feature discovery, not a promise of zero defects.

Resolve the `GymMane` checkout from the active workspace (Git remote `https://github.com/InlitX/GymMane.git`). Respect the local filesystem's path case rules.

## Procedure

1. Call `list_projects` and resolve the Jesselicious target project(s) and GymMane source by canonical root path and repository metadata. Use the workspace `GymMane` checkout as the default source root and confirm its upstream remote when needed. If several Jesselicious projects are relevant, include each requested target separately.
2. If GymMane is not registered, use its known local checkout and proceed to the index-readiness step; do not ask the user to repeat its path. If that path is unavailable, inspect repository metadata such as Git remotes and attribution docs. Ask only if the checkout cannot be resolved. Do not invent a GymMane project ID or treat the missing index as an empty source.
3. Check `index_status` and coverage for Gymmane and each Jesselicious target. If a known local repo is unindexed, explain which repo needs indexing and ask before indexing unless the user explicitly requested an upstream scan or feature comparison. After indexing, confirm readiness.
4. For a requested feature or upstream change, query Gymmane for behavior, entry points, contracts, dependencies, and tests; query Jesselicious for equivalent behavior and customizations. For a general scan, compare feature areas surfaced by `get_architecture`, then search and trace promising source-only or divergent capabilities. Do not claim an exhaustive release diff unless both indexes represent the relevant revisions.
5. Classify each finding as already compatible, already adapted with Jesselicious changes, missing in Jesselicious, intentionally divergent, or uncertain. Cite source and target paths/symbols separately; verify important findings in source and tests.
6. Before proposing a port, map dependencies and run impact/coverage checks on the Jesselicious target. Preserve its existing visual design system and flows: port capability and behavior, not Gymmane screens, styling, branding, or assumptions. Identify contract changes, migration/state risks, conflicts with Jesselicious-specific behavior, and focused regression tests.
7. By default, return an upstream-to-target compatibility report and prioritized implementation plan without editing files. If the user explicitly asks to implement selected features, work one feature at a time, keep the target's UX intact, inspect only graph-identified files, and run focused tests plus visual checks where UI behavior changes. Report unresolved risks rather than claiming conflict-free results.