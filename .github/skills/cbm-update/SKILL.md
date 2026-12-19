---
name: cbm-update
description: 'Refresh the codebase-memory-mcp index for jesselicious-core. Use when asked to update, refresh, or reindex this repository, especially via /cbm-update.'
argument-hint: 'No arguments required'
user-invocable: true
disable-model-invocation: true
---

# Update Codebase Memory

Refresh the codebase-memory-mcp index for the `jesselicious-core` root in the active workspace.

## Procedure

1. Call the `index_repository` MCP tool with `repo_path` set to the current-machine `jesselicious-core` root and `mode` set to `full`. Do not ask for confirmation or additional parameters.
2. Wait for the operation to finish. Resolve the project with `list_projects` and, if indexing is still running, call `index_status` for that project until the status is ready or failed.
3. Report the final status and node/edge totals. Mention any partial parses or skipped files reported by the tool. Do not claim success if the MCP call failed.

If the `codebaseMemory` MCP tools are unavailable, explain that the server needs to be connected or restarted; do not silently substitute another indexer.