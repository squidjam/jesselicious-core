---
name: cbm-dependency-map
description: 'Map internal, external, and platform dependencies of a feature across codebase-memory-mcp indexes. Use before porting functionality to identify integration points and adaptation risks.'
argument-hint: '<repo and feature or symbol>'
user-invocable: true
disable-model-invocation: false
---

# Map Feature Dependencies

Trace what a feature relies on so a port plan accounts for target architecture, libraries, services, and platform constraints.

## Procedure

1. Resolve the project with `list_projects` and confirm readiness with `index_status`. If the project is not indexed, ask before indexing it.
2. Locate the feature entry point with `search_graph` or `search_code`, then use `trace_path` outbound to follow dependencies and inbound to find callers. Use bounded depth and expand only where needed.
3. Use `get_architecture`, `get_file_outline`, and `get_code_snippet` to classify dependencies as internal modules, external packages, APIs/services, storage, platform APIs, build/configuration, or tests.
4. Verify package and platform dependencies against the relevant manifest/config and source files; graph edges alone may miss dynamic or reflection-based dependencies.
5. Report a dependency map with evidence, direct versus transitive classification, runtime/build role, portability to the target, likely replacements/adapters, and risks. Distinguish confirmed dependencies from candidates and note index coverage limits.