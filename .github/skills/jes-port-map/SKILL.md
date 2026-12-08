---
name: jes-port-map
description: 'Plan and visualize how to adapt a feature from GymMane or another indexed repo into Jesselicious. Use for source-to-target mapping, dependency-aware port plans, and test planning without editing code.'
argument-hint: '<source feature -> Jesselicious target>'
user-invocable: true
disable-model-invocation: true
---

# Map a Jesselicious Feature Port

Combine CBM evidence with an Archify diagram to make a source-to-target adaptation plan. Default source is GymMane and default target is Jesselicious core unless the request specifies otherwise.

## Procedure

1. Resolve source and target projects by root path using `list_projects`; check `index_status` for both. Ask if either side is ambiguous. Index a known workspace repo only when explicitly requested or after offering and receiving permission.
2. In the source index, locate the feature's entry point, behavior, dependencies, contracts, and tests using `search_graph`, `search_code`, and `trace_path`. In the target, find the nearest equivalent behavior and extension points.
3. Use `detect_changes` and `check_index_coverage` on the Jesselicious target to identify impacted areas, tests, and graph gaps. Inspect only the source and target files needed to verify the plan.
4. Create an Archify source-to-target `architecture`, `dataflow`, or `workflow` diagram, choosing by what is being ported. Show source behavior, target extension points, adapters or contract differences, and test boundaries. Do not depict unverified dependencies as facts.
5. Include phased implementation steps, dependencies, state/data migration concerns, compatibility risks, and focused regression tests. Preserve Jesselicious visual design and existing behavior; do not copy source UI wholesale.
6. Save and validate the artifact using the installed Archify skill. Do not edit application code unless the user separately asks for implementation.