# 0004 — Focused period localization and accessibility

- **Status:** Accepted
- **Date:** 2027-01-02
- **Owners:** Product and engineering

## Context

The new privacy and Health insight surfaces needed to work with the project's
shipped locales, RTL direction, assistive technology, and enlarged text.
Project-wide localization and accessibility remediation remains a broader
program and would mix unrelated work into this change.

## Decision

Apply a focused i18n and accessibility pass to the period privacy controls and
cycle/training Health views:

- Route every new user-facing period label through ARB-backed localization.
- Keep the five new focused messages present in all shipped locale catalogs.
- Use logical/directional geometry and allow locale direction to control the UI.
- Reflow insight chips and rows instead of shrinking or truncating labels.
- Give controls and chart summaries localized semantic labels, toggle state,
  and authored traversal order.
- Use shape/height as well as color for cycle markers and text for an
  in-progress cycle.
- Pin only the custom chart painter to LTR coordinates while the surrounding
  chart chrome follows the locale.

## Alternatives considered

- Run a project-wide audit in the same change. Deferred because it would
  combine unrelated remediation and prevent a focused, reviewable period
  rollout.
- Keep raw English strings and abbreviated chart labels. Rejected because the
  new UI would bypass the localization contract.
- Rely on visual-only chart colors. Rejected because state would be unavailable
  to assistive technology and low-vision users.

## Consequences

- The focused period surfaces support all 22 shipped locale catalogs and
  reflow at 200% text scale.
- Existing sensitive privacy disclosures are preserved rather than
  auto-translated without legal and native-language review.
- The repository's global ARB and RTL gates still contain unrelated baseline
  failures that need a separate app-wide remediation plan.

## Validation

- `test/period_insights_a11y_test.dart`
- `test/period_privacy_warning_test.dart`
- Focused ARB key parity across all 22 locale files
- Android debug APK build

## Implementation

- `lib/widgets/cycle_training_dashboard.dart`
- `lib/widgets/period_daily_comparison_card.dart`
- `lib/screens/onboarding_screen.dart`
- `lib/screens/settings_screen.dart`
- `lib/l10n/app_en.arb` and shipped locale ARBs
