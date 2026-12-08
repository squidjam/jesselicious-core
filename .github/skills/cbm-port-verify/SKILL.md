---
name: cbm-port-verify
description: 'Verify a feature port against its source behavior and approved plan using codebase-memory-mcp. Use after adapting functionality across repositories to find omissions, regressions, contract mismatches, and test gaps.'
argument-hint: '<source repo, target repo, and feature or port plan>'
user-invocable: true
disable-model-invocation: false
---

# Verify a Feature Port

Check whether a target implementation preserves the intended source behavior while respecting target-specific design and architecture. Verification reduces risk but cannot guarantee absence of defects.

## Procedure

1. Resolve source and target projects with `list_projects`; check `index_status` and coverage for both. If either is unindexed or materially stale, request or perform an explicitly authorized refresh before drawing conclusions.
2. Identify the approved feature scope and acceptance criteria. If no plan exists, use `cbm-port-plan` to establish the expected behavior before evaluating completeness.
3. Query source behavior and target implementation independently using `search_graph`, `search_code`, `trace_path`, and `get_file_outline`. Compare inputs, outputs, state transitions, error handling, persistence, lifecycle, localization, and platform-specific behavior as relevant.
4. Use `detect_changes` on the target to map affected callers and tests. Inspect the relevant source, target, and test files to verify graph-derived claims.
5. Run focused existing tests and static checks relevant to the port when available. Do not alter source code during verification unless separately asked to fix findings.
6. Report a checklist of preserved, missing, changed, and uncertain behaviors; contract or integration risks; test commands and results; and actionable follow-up items. Attribute every finding to the source or target repository and path.