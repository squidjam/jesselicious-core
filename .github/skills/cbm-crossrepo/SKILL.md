---
name: cbm-crossrepo
description: 'Trace code relationships or compare architecture across multiple repositories indexed by codebase-memory-mcp. Use for cross-repo, cross-service, or shared-contract questions.'
argument-hint: '<cross-repository question>'
user-invocable: true
disable-model-invocation: false
---

# Query Across Repositories

Answer cross-repository questions using the codebase-memory project registry and graph tools. Known workspace roots include `/home/rebecca/Projects/jesselicious-core`, `/home/rebecca/Projects/jesselicious-food-scanner`, and `/home/rebecca/Projects/GymMane`.

## Procedure

1. Call `list_projects` and map the requested repositories to their registered project names by root path. Do not assume a project identifier before checking the registry.
2. Check `index_status` for each required project. If a requested repository is a known workspace root but is not indexed, call `index_repository` for that exact root in `full` mode, then confirm readiness. If the requested root is outside the workspace or cannot be resolved, ask which repository to include rather than indexing an assumed path.
3. For service-to-service or call-flow questions, use `trace_path` with `mode=cross_service` and the relevant function or service. For structural comparison, use `compare_graphs` with the registered base and target project names. Use `search_graph` to locate symbols or contracts when needed.
4. Keep evidence attributed to its repository and path. Do not claim a cross-repo dependency unless the graph returns a relationship; distinguish missing graph edges from evidence that no dependency exists.
5. If a project is missing or has coverage gaps, report which repo needs indexing or narrower source inspection. Do not make source changes unless the user separately requested implementation.