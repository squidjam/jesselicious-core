---
name: cbm-contracts
description: 'Compare APIs, schemas, models, and integration contracts across codebase-memory-mcp project indexes. Use when porting or implementing functionality inspired by another repository in the workspace.'
argument-hint: '<source repo and feature, target repo, or contract question>'
user-invocable: true
disable-model-invocation: false
---

# Compare Cross-Repository Contracts

Use indexed repositories to compare the source behavior or contract with the target implementation. Workspace roots include `/home/rebecca/Projects/jesselicious-core`, `/home/rebecca/Projects/jesselicious-food-scanner`, and `/home/rebecca/Projects/GymMane`.

## Procedure

1. Call `list_projects` and resolve source and target projects by root path. If the user has not identified which repo is the source and which is the target, ask before comparing.
2. Check `index_status` for both projects. If a requested repository is a known workspace root but is not indexed, call `index_repository` for that exact root in `full` mode, then confirm readiness. Do not index paths outside the workspace without explicit direction.
3. Query each project independently with `search_graph` and `search_code` for the relevant feature, API, schema, model, or integration point. Use `trace_path` with `mode=cross_service` for service flows and `compare_graphs` only for structural differences; similar names alone do not prove compatible behavior.
4. Verify the graph findings in the smallest relevant source and test files from both repositories. Compare inputs, outputs, field names and types, defaults, error behavior, lifecycle assumptions, and existing tests where relevant.
5. Return a source-to-target comparison: reusable behavior, contract mismatches, target-side extension points, and a proposed implementation/test plan. Keep source and target evidence separate, state uncertainty, and do not modify code unless implementation was requested.