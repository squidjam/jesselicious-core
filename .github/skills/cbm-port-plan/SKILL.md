---
name: cbm-port-plan
description: 'Plan how to port or adapt a feature from one indexed workspace repository into another using codebase-memory-mcp. Use for feature ports, reimplementation inspired by another project, and cross-repo implementation planning.'
argument-hint: '<source repo and feature -> target repo>'
user-invocable: true
disable-model-invocation: false
---

# Plan a Cross-Repository Port

Produce an evidence-backed plan for adapting a feature from a source repository to a target repository. Known workspace roots are `/home/rebecca/Projects/jesselicious-core`, `/home/rebecca/Projects/jesselicious-food-scanner`, and `/home/rebecca/Projects/GymMane`.

## Procedure

1. Identify the source repository, feature, and target repository from the request. If source or target is ambiguous, ask a concise clarification before indexing or comparing.
2. Call `list_projects` and resolve project IDs by root path. For a known workspace root that is not indexed, call `index_repository` for that exact root in `full` mode and confirm readiness with `index_status`. Do not index an external or ambiguous path without explicit direction.
3. Query the source index for the feature's entry points, components, data flow, dependencies, and tests using `search_graph`, `search_code`, `trace_path`, `get_file_outline`, or `get_code_snippet` as appropriate.
4. Query the target index for its nearest equivalent capability, architecture extension points, conventions, dependencies, and tests. Use `compare_graphs` only as supporting structural context; it does not establish feature equivalence by itself.
5. Verify the most relevant source and target files when the graph identifies them. Separate source facts, target facts, and inferences; note index timestamps and coverage limitations when they matter.
6. Deliver a port plan with: source behavior to preserve, target integration points, behavior or contract differences to adapt, phased implementation steps, focused tests, and risks/open questions. Do not copy source code or modify files unless the user separately asks for implementation.