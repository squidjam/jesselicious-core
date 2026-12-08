---
name: gymmane-delta
description: 'Compare indexed GymMane and Jesselicious features and visualize upstream-to-target differences with Archify. Use to scan for new GymMane capabilities or assess a particular upstream change while preserving Jesselicious behavior and design.'
argument-hint: '[feature, upstream change, or "scan new features"]'
user-invocable: true
disable-model-invocation: true
---

# Compare GymMane and Jesselicious

Find upstream capabilities that may be useful to Jesselicious, distinguishing new, already adapted, intentionally divergent, and uncertain behavior. This is a comparison and planning workflow, not an automatic code sync.

## Procedure

1. Resolve GymMane at `/home/rebecca/Projects/GymMane` and Jesselicious targets at `/home/rebecca/Projects/jesselicious-core` and, when relevant, `/home/rebecca/Projects/jesselicious-food-scanner`. Confirm project IDs by root path with `list_projects` and verify readiness with `index_status`.
2. If either required index is missing or not ready, report which one blocks the comparison. For an explicit scan request, index the known local repo in full mode and confirm readiness; otherwise ask before indexing. Never interpret missing graph results as proof that a feature is absent.
3. For a focused feature, query both projects independently with `search_graph`, `search_code`, and `trace_path`. For a broad scan, compare architecture/package areas first, then investigate likely source-only capabilities. Use `compare_graphs` only as structural evidence, not proof of feature equivalence.
4. Verify candidate deltas in relevant implementation and test files. Classify them as already compatible, adapted with Jesselicious changes, new candidate, intentionally divergent, or uncertain. Keep evidence attributed to each repo and note index timestamp/coverage limits.
5. Present a compact feature matrix and an Archify comparison artifact: use a source/target `tree` or `architecture` diagram for component differences, or an Explainer when a table plus tradeoffs is clearer. Preserve Jesselicious-specific UI, branding, localization, and workflows; port capability, not upstream presentation.
6. By default, produce the comparison and prioritized port recommendations only. If implementation is explicitly requested, handle selected features one at a time, run target impact checks and focused tests, and report unresolved compatibility risks; never promise a conflict-free result.