---
name: cbm-impact
description: 'Analyze code-change impact, affected callers, dependencies, and likely tests with codebase-memory-mcp. Use before or after a code change when asking what could break or what to test.'
argument-hint: '<changed files, symbols, or planned change>'
user-invocable: true
disable-model-invocation: false
---

# Analyze Change Impact

Use the indexed graph to map a proposed or existing code change to affected code and tests. Resolve the default project from the active jesselicious-core workspace root using `list_projects`.

## Procedure

1. Check `index_status` for the target project. If the index is missing or not ready, refresh with `index_repository` in `full` mode and confirm readiness.
2. If the user names files or symbols that have already changed, call `detect_changes` with `scope=impact` and `scope=tests`. Summarize the changed seeds before interpreting results; do not attribute unrelated pre-existing working-tree changes to the user's request.
3. If the change is only proposed, use `search_graph` to locate the relevant symbols, then `trace_path` in both directions to identify callers and dependencies. Find likely tests through graph search; do not treat an unmodified working tree as evidence that no impact exists.
4. Report the affected symbols/files, likely test targets, and uncertainty or coverage gaps. Separate direct graph evidence from inferred impact.
5. Do not edit code or run tests unless the user also asked for implementation or validation. For implementation, inspect only the graph-identified files and tests, then run focused checks.