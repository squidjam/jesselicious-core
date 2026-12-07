---
name: jes-flow
description: 'Visualize a Jesselicious user journey or code-backed process with Archify. Use for feature workflows, request sequences, data movement, async behavior, and state transitions.'
argument-hint: '<journey, feature, or flow>'
user-invocable: true
disable-model-invocation: true
---

# Visualize a Jesselicious Flow

Trace the requested process from entry point through relevant components and produce the clearest Archify view. Default to `jesselicious-core`; use scanner or GymMane indexes when named or required by the flow.

## Procedure

1. Resolve the project and check its CBM index with `list_projects` and `index_status`.
2. Use `search_graph` and `trace_path` to identify the real actors, calls, data transformations, branches, async boundaries, and terminal states. Inspect only the relevant source and tests after the graph narrows the area.
3. Choose `workflow` for user/process steps and decision gates, `sequence` for interactions and calls, `dataflow` for data movement, or `lifecycle` for state transitions. Use another Archify type only when the request calls for it.
4. Preserve the actual ordering, conditions, errors, retries, and returns. Do not invent steps or smooth over behavior that differs between platforms or repositories.
5. Use the installed Archify skill's schemas, repository-authoring guide, and `finalize` workflow. Save under the selected repo's `.archify/` directory; link the validated artifact and disclose uncovered branches or source evidence gaps.