# 0001 — Period data consent and local control

- **Status:** Accepted
- **Date:** 2027-01-02
- **Owners:** Product and engineering

## Context

Period history is sensitive personal data. A previously enabled setting could
not be treated as meaningful consent, and local data controls needed a clear
scope so they would not silently alter Health Connect records or permissions.

## Decision

Period tracking requires explicit, persisted consent. Legacy records are not
automatically treated as consent. Withdrawing consent or disabling tracking
clears authorization state and prevents future Health Connect sharing.

Users can export and delete locally recorded period history and product
profiles. Deletion does not claim to remove imported Health Connect records or
manage Health Connect permissions; those remain under the external provider's
control.

## Alternatives considered

- Preserve the prior enabled state as implicit consent. Rejected because the
  old behavior did not provide a durable consent record.
- Delete every period record regardless of source. Rejected because Health
  Connect imports are owned and managed separately.
- Keep export and deletion outside the product. Rejected because local data
  control is part of a trustworthy period-tracking experience.

## Consequences

- Users who already had period tracking enabled must explicitly consent again.
- Disabling tracking leaves authorization off until a fresh opt-in.
- Exports are local-only JSON snapshots and exclude workout history.
- A dedicated localization and UX copy pass remains deferred until the
  localization skill is available.

## Validation

- `test/period_privacy_foundation_test.dart`
- `test/period_privacy_warning_test.dart`
- `test/period_calendar_test.dart`

## Implementation

- `lib/state/period_state.dart`
- `lib/state/fit_state.dart`
- `lib/services/period_history_export.dart`
- `lib/screens/onboarding_screen.dart`
- `lib/screens/settings_screen.dart`
