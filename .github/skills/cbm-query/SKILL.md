---
name: cbm-query
description: 'Start code questions and coding tasks by querying the codebase-memory-mcp index before exploring source files. Use for architecture, implementation, debugging, review, tests, and questions about how code works; invoke as /cbm-query followed by the question.'
argument-hint: '<question or coding task>'
user-invocable: true
disable-model-invocation: false
---

# Query Codebase Memory First

Use the indexed code graph as the first step for code-related questions and tasks in this workspace. Resolve `jesselicious-core` from the active workspace and match its canonical root with `list_projects`; project identifiers can differ between machines.

The repository MCP configuration runs `codebase-memory-mcp` from `PATH`. Install it and make it available to VS Code on each machine; indexes are resolved per machine.

## Procedure

1. Before searching or reading repository source files, call `list_projects`, then call `index_status` for the project matching the active `jesselicious-core` root to confirm that its index is ready and note its `indexed_at` time.
2. If the index is missing or not ready, call `index_repository` for that current-machine root in `full` mode, then resolve the registered project and confirm readiness with `index_status`.
3. If the user's question depends on recent edits or explicitly asks about the latest source state, refresh with `index_repository` before querying. Do not reindex for every ordinary question; the user can also request `/cbm-update` directly.
4. Query the graph before any source browsing. Choose the most direct MCP tool:
   - `get_architecture` for system structure, packages, entry points, or an architectural overview.
   - `search_graph` for concepts, symbols, relationships, and semantic searches.
   - `trace_path` for callers, dependencies, call paths, or data flow.
   - `search_code`, `get_file_outline`, or `get_code_snippet` to locate and inspect specific indexed code.
   - `query_graph` when an explicit graph relationship query is needed.
5. Use graph results to identify the smallest relevant files, symbols, and tests. Only then inspect source files to verify details the graph cannot establish or to make a requested change. Avoid broad repository searches when the graph already identifies the relevant area.
6. For implementation tasks, use the graph to orient the change, then make the smallest suitable code change and run a focused validation.
7. Report the relevant paths and symbols, and mention the index timestamp or coverage limitations when they affect confidence. If the MCP server is unavailable, say that it must be connected or restarted before proceeding; do not silently skip the graph-first step.

For questions about another repository, use `list_projects` to find its registered index. If it is not indexed, explain that before exploring its source.