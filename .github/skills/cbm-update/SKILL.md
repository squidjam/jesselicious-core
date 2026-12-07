---
name: cbm-update
description: 'Refresh the codebase-memory-mcp index for jesselicious-core. Use when asked to update, refresh, or reindex this repository, especially via /cbm-update.'
argument-hint: 'No arguments required'
user-invocable: true
disable-model-invocation: true
---

# Update Codebase Memory

Refresh the codebase-memory-mcp index for `/home/rebecca/Projects/jesselicious-core`.

## Procedure

1. Call the `index_repository` MCP tool with `repo_path` set to `/home/rebecca/Projects/jesselicious-core` and `mode` set to `full`. Do not ask for confirmation or additional parameters.
2. Wait for the operation to finish. If it reports that indexing is still running, call `index_status` for project `home-rebecca-Projects-jesselicious-core` until the status is ready or failed.
3. Report the final status and node/edge totals. Mention any partial parses or skipped files reported by the tool. Do not claim success if the MCP call failed.

If the `codebaseMemory` MCP tools are unavailable, explain that the server needs to be connected or restarted; do not silently substitute another indexer.