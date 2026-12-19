---
name: cbm-pr-review
description: 'Review a branch or pull request using codebase-memory-mcp to assess changed code, affected callers, and missing tests. Use for code review and regression-risk analysis.'
argument-hint: '<PR, branch, or changed files>'
user-invocable: true
disable-model-invocation: false
---

# Review Code Changes

Review the requested changes with graph context first, then verify concrete findings against the diff and source. Resolve the default project from the active jesselicious-core workspace root using `list_projects`.

## Procedure

1. Check `index_status` for the target project. If the index is missing or not ready, refresh it with `index_repository` in `full` mode and confirm readiness.
2. Call `detect_changes` with `scope=impact` and `scope=tests` to find affected symbols and likely test targets. If the user names a PR or branch, use its changed files as the review boundary; do not expand the review to unrelated working-tree changes.
3. Inspect the actual diff and only the graph-identified source and test files needed to verify likely issues.
4. Report actionable findings first, ordered by severity, with file paths and concise evidence. Focus on bugs, regressions, behavioral risks, and missing tests; do not report speculative concerns as confirmed findings.
5. If there are no findings, say so and note any limits such as stale index data, partial parses, or unrun tests. Do not modify code during a review unless separately asked.