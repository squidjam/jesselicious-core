---
name: cbm-graph
description: 'Open codebase-memory-mcp’s interactive indexed-code graph in the browser for a selected Jesselicious, GymMane, or food-scanner repository. Use when the user asks to browse or explore the CBM visualization.'
argument-hint: '[repository name or path]'
user-invocable: true
disable-model-invocation: true
---

# Open the CBM Graph Browser

Open the existing codebase-memory graph UI. This browses the indexed graph; it does not generate an Archify artifact or modify source code.

## Procedure

1. Resolve the requested repository with `list_projects`. Known roots are `/home/rebecca/Projects/jesselicious-core`, `/home/rebecca/Projects/jesselicious-food-scanner`, and `/home/rebecca/Projects/GymMane`. If no repo was specified, use the active project when unambiguous; otherwise ask which graph to open.
2. Call `index_status` for the selected project. If it is not ready, report that first and offer the appropriate indexing workflow rather than opening an empty or stale graph as if it were current.
3. Read the current `ui_enabled` and `ui_port` values from `codebase-memory-mcp config list`. The known default port is `9749`; construct the URL from the reported value, normally `http://127.0.0.1:9749`.
4. If the MCP server is connected and its graph UI is available, open that URL with the browser tool and direct the user to the selected project's graph in the UI. Do not assume the UI supports a project query parameter; use its own project selector if present.
5. If the UI is disabled, tell the user and ask before changing persistent config. If it is enabled but unreachable, ask the user to restart the `codebaseMemory` MCP server in VS Code, then retry. Do not launch a competing server or silently change the port/config.