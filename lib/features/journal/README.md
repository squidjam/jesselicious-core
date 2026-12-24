# Journal host adapter

This directory is the app-owned boundary for translating existing note, workout, mood, and period records to
the data-only types in `jesselicious_contracts`. `journal_insights_adapter.dart` performs the date grouping and
record adaptation; `packages/jesselicious_journal_insights` contains only the pure comparisons. Mood and period
inputs stay gated by their existing opt-ins; journal text, source records, screens, serialization, routes, and
localization remain in the host.
