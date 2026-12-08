---
name: jes-architecture
description: 'Create an evidence-backed Archify architecture map or Code Analysis report for Jesselicious. Use to understand packages, entry points, native integrations, service boundaries, dependencies, cycles, or refactoring hotspots.'
argument-hint: '[area, repository, or architecture question]'
user-invocable: true
disable-model-invocation: true
---

# Map Jesselicious Architecture

Explain how a Jesselicious project is structured, with a visual artifact when requested by this command. Default to `jesselicious-core`; include the food-scanner or GymMane index only when the question spans them.

## Procedure

1. Resolve the repo and verify its CBM index with `list_projects` and `index_status`.
2. Use `get_architecture` for packages and entry points, then query `search_graph`, `trace_path`, and `get_file_outline` for the relevant structure. Core areas include `l10n`, `screens`, `widgets`, `services`, `app`, `models`, `state`, `wear`, `sync`, and `server`; confirm current evidence instead of assuming every area is involved.
3. Choose the output: use an Archify `architecture` diagram for components, responsibilities, boundaries, and connections; use Archify Code Analysis for coupling, cycles, layer violations, large files, complexity hotspots, or refactoring orientation. Do not mix measured health claims into an illustrative architecture diagram.
4. For a real codebase diagram, follow the global Archify skill and its repository-authoring references. Verify claims against graph-identified source, label scope/omissions, and preserve Jesselicious architecture and naming.
5. Save the artifact in the selected repo's `.archify/` directory, run the prescribed Archify checks, and report only findings supported by evidence. Do not assert runtime failure from static analysis alone.