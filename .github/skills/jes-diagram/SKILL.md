---
name: jes-diagram
description: 'Create a source-grounded Archify diagram or one-page explainer for Jesselicious. Use when explicitly asked to visualize architecture, workflows, sequences, data, schemas, states, deployments, or a code-backed comparison.'
argument-hint: '<what to visualize, optional repo or output preference>'
user-invocable: true
disable-model-invocation: true
---

# Visualize Jesselicious with Archify

Create a validated Archify artifact for the requested Jesselicious subject. This is the general entry point; use `/jes-architecture`, `/jes-flow`, `/gymmane-delta`, `/jes-port-map`, or `/jes-selfhost` for their focused workflows.

## Procedure

1. Resolve the requested repository: `jesselicious-core` (`/home/rebecca/Projects/jesselicious-core`), `jesselicious-food-scanner` (`/home/rebecca/Projects/jesselicious-food-scanner`), or `GymMane` (`/home/rebecca/Projects/GymMane`). If the subject spans projects, use all relevant indexes.
2. Before reading source, use `list_projects` and `index_status` to resolve and check the relevant codebase-memory indexes. Query the graph for the requested symbols and flow; inspect only graph-identified files needed to verify behavior.
3. Use the installed global Archify skill at `/home/rebecca/.agents/skills/archify/SKILL.md` as the authoring authority. Select a native diagram type or Explainer from the user's request; do not generate a generic diagram when the user requested analysis only.
4. Preserve source evidence, Jesselicious-specific design and terminology, and clearly label assumptions or illustrative values. Never copy GymMane presentation or branding into Jesselicious diagrams unless explicitly requested.
5. Save the artifact under `.archify/<type>-<slug>-<timestamp>/` in the selected project's working directory unless the user names another location. Follow Archify's required authoring references, schemas, `finalize`, and repair process.
6. Link the final HTML (or requested export) and state any coverage or automated/perceptual review limitation. Do not claim visual inspection unless it was performed.