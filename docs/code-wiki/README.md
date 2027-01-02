# Jesselicious Code Wiki

This directory is the durable record of product and engineering decisions. It
complements source code and tests: code defines behavior, tests verify it, and
this wiki explains why the behavior exists.

## Start here

- [Decision index](decisions/index.md)
- [Decision template](decisions/template.md)

## What belongs here

- Privacy, consent, and data-ownership choices.
- Product behavior and UX tradeoffs.
- Architecture boundaries and data contracts.
- Adoption or rejection of an upstream capability.
- Consequences that future changes must preserve.

Do not repeat implementation details that are already clear from source code.
Link to the relevant files and tests instead.

## Current engineering boundaries

- `lib/main.dart` is the Flutter entry point.
- Shared application state lives under `lib/state`; period authorization and
  persistence belong in `period_state.dart`.
- Pure calculations and serialization belong under `lib/services`.
- Presentation belongs in screens and reusable widgets.
- Tests are the executable contract for behavior.

## Adding or changing a decision

Copy `decisions/template.md`, use the next sequential identifier, and add the
record to the decision index. Update an existing decision when the rationale
changes. If a decision is obsolete, mark it `Superseded` and link to its
replacement instead of deleting it.
