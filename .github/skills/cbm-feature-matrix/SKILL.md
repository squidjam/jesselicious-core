---
name: cbm-feature-matrix
description: 'Compare feature coverage across codebase-memory-mcp project indexes. Use to build a source-versus-target matrix showing implemented, missing, partial, or divergent behavior before porting.'
argument-hint: '<projects and feature area, or all features>'
user-invocable: true
disable-model-invocation: false
---

# Compare Feature Coverage

Build an evidence-backed feature matrix across selected indexed repositories. Do not claim the matrix is exhaustive when index coverage is incomplete.

## Procedure

1. Call `list_projects` and resolve each requested project by canonical root path. If source and target are not clear from the request, ask which projects to compare.
2. Check `index_status` for each selected project. If a known workspace project is not indexed, ask whether to index it; do not silently omit it or infer that it has no features.
3. Use `get_architecture` to identify relevant packages and entry points, then query each project independently with `search_graph` and `search_code` for the requested area. Use `trace_path` where behavior crosses components.
4. Group comparable behaviors into feature rows. Mark each repo `implemented`, `partial`, `missing`, `divergent`, or `uncertain`, and cite the relevant paths/symbols and tests. A missing graph result alone is not proof of missing functionality; verify important gaps with focused source inspection.
5. Summarize shared behavior, source-only capabilities, target-only customizations, compatibility differences, and coverage limits. Keep recommendations separate from observed evidence.