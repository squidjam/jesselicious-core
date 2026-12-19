---
name: cbm-coverage
description: 'Check which files or scopes are represented in the codebase-memory-mcp index and identify coverage gaps before relying on graph results.'
argument-hint: '<paths or project area>'
user-invocable: true
disable-model-invocation: false
---

# Check Index Coverage

Use `check_index_coverage` to determine whether the graph can support a requested codebase query. Resolve the default project from the active jesselicious-core workspace root using `list_projects`.

## Procedure

1. Check `index_status` and note the index timestamp and any reported parse or exclusion limitations.
2. Call `check_index_coverage` for the user-provided `paths` or `scopes`. If neither is specified, check the project scope with full diagnostics.
3. Explain which requested areas are covered, missing, or uncertain. Do not interpret absence from the graph as proof that code or a relationship does not exist.
4. If a gap blocks the requested work, use the relevant source files narrowly to fill that gap. Recommend `/cbm-update` when a refresh is the appropriate fix; do not reindex automatically just to produce a coverage report.
5. Include the exact paths or scopes that need attention and any parse limitations that affect confidence.