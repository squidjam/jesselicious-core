---
name: cbm-pattern-hunt
description: 'Search all codebase-memory-mcp project indexes for examples of a capability, design pattern, or implementation technique. Use to find existing workspace implementations that can inform a new feature or port.'
argument-hint: '<capability, pattern, or behavior to find>'
user-invocable: true
disable-model-invocation: false
---

# Find Existing Implementations

Search registered repository indexes for concrete examples of a requested capability or pattern, then compare the evidence to help inform new work.

## Procedure

1. Call `list_projects` and enumerate every registered project. If the user limits the search to particular repositories, resolve them by root path and search only those projects.
2. Call `index_status` for each selected project. Search only ready indexes. If a desired workspace repository is not indexed, report it as unavailable and its root path; do not silently index it or treat it as a negative search result.
3. Search each ready index independently with `search_graph` and, where useful, `search_code` using the requested capability plus likely synonyms and domain terms. Keep results grouped by repository.
4. For promising matches, use `get_file_outline`, `get_code_snippet`, and `trace_path` to inspect implementation shape, callers, and tests. Do not equate name similarity with behavioral equivalence.
5. Summarize the strongest examples with repository, paths, symbols, what each demonstrates, and notable differences. Separate direct evidence from inferred adaptation ideas and state which repositories were not searchable due to missing indexes or coverage gaps.