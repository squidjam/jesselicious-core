---
name: cbm-discover
description: 'Discover repositories in the current VS Code workspace, compare them with codebase-memory-mcp projects, and offer to index missing repositories. Use to find other workspace repos available for cross-repo queries or port planning.'
argument-hint: '[optional repo name, path, or "index all"]'
user-invocable: true
disable-model-invocation: false
---

# Discover Workspace Repositories

Find Git repositories in the current VS Code workspace, identify which already have codebase-memory indexes, and offer to index the missing ones. Discovery is read-only; do not start indexing until the user selects repositories or explicitly asks to index all.

Known workspace repository: `GymMane` (upstream `https://github.com/InlitX/GymMane.git`). Resolve its path from the active workspace and enumerate the workspace rather than assuming this list is complete.

## Procedure

1. Enumerate the current VS Code workspace folders from the active workspace context. Do not rely on a previously seen workspace list or hard-coded repository names.
2. Treat each workspace folder as a candidate repository root. Also look for nested Git roots within those folders, using a bounded search (up to three directory levels). Skip `.git` contents, dependency directories, build outputs, caches, generated files, and vendored trees. Confirm each candidate's canonical Git root; do not report ordinary subdirectories as repositories.
3. Call `list_projects` and match each discovered canonical root against registered project `root_path` values. For matches, call `index_status` and record readiness, indexed timestamp, and node/edge totals when available.
4. Present a compact inventory grouped into **Indexed and ready**, **Registered but not ready**, **Not indexed**, and **Needs clarification**. Include repository name and canonical path. Do not imply that a missing index means the repository has no relevant code.
5. Offer to index the missing repositories. If the user already explicitly requested a subset or "index all", that is authorization to proceed; otherwise ask which repos to index and wait.
6. For each authorized repository, call `index_repository` with its exact canonical root and `mode=full`. After each index operation, verify with `index_status` and report final status, node/edge totals, and any partial parses or exclusions.
7. If the MCP server is unavailable, explain that it must be connected or restarted. If workspace roots cannot be enumerated from the active context, ask the user to identify the workspace folders rather than scanning unrelated filesystem locations.