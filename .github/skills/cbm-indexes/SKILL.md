---
name: cbm-indexes
description: 'Inventory codebase-memory-mcp indexes for repositories in this workspace. Use to check which repos are indexed, index readiness and timestamps, and identify workspace repos that still need indexing.'
argument-hint: '[optional repository name or path]'
user-invocable: true
disable-model-invocation: false
---

# Check Workspace Indexes

Report which workspace repositories have codebase-memory indexes and whether each index is ready. Resolve workspace roots from the active workspace, including `jesselicious-core`, `jesselicious-food-scanner`, and `GymMane`.

## Procedure

1. Call `list_projects` and map each registered project to its root path. Do not infer identity from a project name alone.
2. For every registered project matching the requested repository or, when no filter is supplied, every known workspace root, call `index_status` and report readiness, indexed timestamp, and node/edge totals when available.
3. List known workspace roots absent from `list_projects` as **not indexed**. Do not start indexing as part of this inventory command.
4. If the user supplied a repository filter, still state whether other known workspace roots were omitted from the check.
5. Recommend the exact repository path to pass to `index_repository` for any missing index. Do not claim that missing graph results mean the code is absent.