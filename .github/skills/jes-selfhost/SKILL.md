---
name: jes-selfhost
description: 'Visualize or explain Jesselicious self-hosted deployment and operations using CBM source evidence and Archify. Use for Docker Compose, server setup, Proxmox, NAS, Unraid, or deployment troubleshooting.'
argument-hint: '[deployment target, service, or operational question]'
user-invocable: true
disable-model-invocation: true
---

# Explain Jesselicious Self-Hosting

Create a source-grounded deployment view or runbook for Jesselicious self-hosting. Default to the `jesselicious-core` root in the active workspace and the deployment target named by the user.

## Procedure

1. Check the core project's CBM index with `list_projects` and `index_status`. Use `search_graph` and `get_architecture` to locate services, entry points, configuration, and deployment relationships.
2. Narrow source inspection to relevant Compose, Dockerfile, server, installer, and target-specific files such as Proxmox, NAS, or Unraid assets. Treat checked-in configuration as evidence, not proof of the user's live deployment state.
3. Use Archify `architecture` for services, network/data boundaries, and deployment components; use `workflow` for installation, upgrade, backup, or recovery steps; use an Explainer when the user requests a one-page guide.
4. Distinguish required from optional components, configuration from secret values, and documented behavior from assumptions. Never expose secret contents in a diagram or explainer.
5. Follow the installed Archify skill's authoring and `finalize` requirements. Save under the core repo's `.archify/` directory unless the user names another output location, and link the validated result with any operational limitations.