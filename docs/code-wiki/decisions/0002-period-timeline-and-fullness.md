# 0002 — Retain the current period timeline and fullness UI

- **Status:** Accepted
- **Date:** 2027-01-02
- **Owners:** Product

## Context

The advanced period candidate included a separate timeline presentation and a
fullness selector with a mini-scale. Both were compared with the integrated
main behavior for customer value, clarity, and visual coherence.

## Decision

Keep the existing integrated period timeline. Keep the existing product
illustration and fullness scale. Do not port the candidate timeline, selector,
or mini-scale.

## Alternatives considered

- Port the candidate timeline. Rejected because it duplicated existing
  behavior and introduced attribution concerns without improving the
  customer flow.
- Replace the current fullness control with the selector and mini-scale.
  Rejected because the current illustration and scale communicate the choice
  more clearly.

## Consequences

- The established period UX and product branding remain intact.
- Future timeline or fullness changes require a demonstrated improvement for
  customers, not feature parity alone.

## Validation

- Existing period calendar behavior remains covered by
  `test/period_calendar_test.dart`.
- Current timeline and visual behavior remained unchanged.

## Implementation

- Existing period screen and widget implementation on the main integration
  branch.
