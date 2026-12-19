---
name: cbm-onboard
description: 'Build a concise map of an unfamiliar project area using codebase-memory-mcp. Use to understand packages, entry points, data flow, dependencies, and relevant tests before making changes.'
argument-hint: '<subsystem, package, or feature area>'
user-invocable: true
disable-model-invocation: false
---

# Explore a Code Area

Use the indexed graph to orient the user in an unfamiliar project area before broad source browsing. Resolve the default project from the active jesselicious-core workspace root using `list_projects`.

## Procedure

1. Check `index_status` and confirm the project index is ready. If unavailable, explain that the index must be connected or refreshed before continuing.
2. For a named area, call `get_architecture` scoped to its path and use `search_graph` to locate the main concepts, symbols, and relationships. For a general overview, request architecture aspects covering packages, entry points, and system structure.
3. Use `trace_path` to map the primary flow through the area and `search_code` or `get_file_outline` to identify relevant implementation and test files.
4. Present a compact map: purpose, entry points, important components, key data/control flow, dependencies, and likely tests. Link claims to paths and symbols returned by the tools.
5. Distinguish graph evidence from inference. Inspect source only where needed to verify behavior or answer a detail the graph cannot resolve; avoid enumerating unrelated files.