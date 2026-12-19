---
name: cbm-adr
description: 'Explore, read, and maintain architecture decision records using codebase-memory-mcp. Use when documenting or reviewing a technical decision or architecture rationale.'
argument-hint: '<decision or ADR question>'
user-invocable: true
disable-model-invocation: false
---

# Manage Architecture Decisions

Use architecture context and the project's ADR tools to inspect or record decisions. Resolve the default project from the active jesselicious-core workspace root using `list_projects`.

## Procedure

1. Call `get_architecture` for the relevant aspect or path to gather current structural context. Do not invent rationale that is not supported by the code or user-provided decision.
2. Call `manage_adr` with `mode=outline` to see the existing document structure. Use `mode=get` to read relevant sections before proposing changes.
3. For a requested update, prefer `mode=set_sections` and change only the named sections. Use `mode=update` only when the user explicitly wants the entire document replaced.
4. If the decision, tradeoffs, or consequences are unclear, draft a concise proposal and ask for confirmation before writing it. For read-only questions, do not modify the ADR.
5. After a successful write, report the sections changed and summarize the recorded decision. If the MCP tool is unavailable, state that `manage_adr` must be enabled in the MCP server config and reconnected.