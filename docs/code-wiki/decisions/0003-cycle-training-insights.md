# 0003 — Add cycle-aware training and daily comparisons

- **Status:** Accepted
- **Date:** 2027-01-02
- **Owners:** Product and engineering

## Context

Customers can record period days and workouts separately, but the product did
not expose a focused comparison of shared dates. The desired view needed to
preserve missing observations, separate session data from daily self-ratings,
and avoid implying that cycle phase causes performance outcomes.

## Decision

Add two Health views:

- A cycle-training dashboard that compares each selected lift's best working
  set by estimated phase and summarizes training days and working sets for
  recent cycle windows.
- A daily comparison for 7D, 30D, 90D, and 6M that aligns daily energy, sleep,
  pain, workout sessions, working sets, and duration with estimated cycle
  context.

Missing values remain gaps. A non-zero or zero training value is never
substituted for an absent daily rating. The views use neutral, non-causal copy
and appear only when period tracking is enabled and a period has been
recorded.

## Alternatives considered

- Port the candidate aggregate dashboard. Rejected because it mixed
  calculations and presentation, depended on incomplete APIs, and made
  broader claims than the available data supports.
- Fill missing days with zero. Rejected because it would misrepresent absent
  observations as real values.
- Show the views for all Health users. Rejected because the analysis depends
  on recorded period and consent-gated state.

## Consequences

- Calculations are reusable services independent of Flutter presentation.
- Health gains useful cycle/training context without replacing the existing
  period flow.
- The daily explorer aligns mood, wellbeing, and selected training metrics on
  one normalized overlay so users can inspect temporal associations without
  mixing units or implying causation. Exercise load and reps are available
  when that lift has observations in the selected window.
- Progress is exercise-led: it shows one selected lift by phase plus a
  cycle-to-cycle training trend. Health remains period-led: it shows daily
  mood, symptoms, phase context, and optional training overlays.
- Correlation controls use the app's established segmented time-range pattern
  plus compact selectors; the chart replaces the former chip wall. Health
  keeps its existing entry points rather than adding a new navigation action.
- The aligned daily comparison uses the same smooth line, dotted grid, endpoint,
  and area treatment as Progress through the shared ComparisonTrendChart.
- The correlation card exposes a "Why this signal?" evidence sheet with matched-day
  data, reviewed external sources, evidence strength, limitations, and a clinical
  discussion cue. It summarizes associations and never diagnoses or prescribes.
- Cycle-level training history is shown as a trend chart for training days and
  working sets, not as a repetitive date/value list.
- The main-app phase progress-bar treatment is preserved in the new lift
  dashboard, while the existing Progress-screen cycle chart remains unchanged.
- Completed-cycle comparisons visualize pain and flow distributions rather
  than relying on numeric text and count chips alone; exact values remain
  available as labels for precision and accessibility.
- Symptom frequency and phase/cycle-day flow or clot distributions use
  proportional charts, with the exact category counts retained as supporting
  labels.
- Phase assignments remain estimates and must not be described as medical
  conclusions.
- User-facing strings stay in localization resources; the dedicated
  localization pass remains deferred.

## Validation

- `test/cycle_training_insights_test.dart`
- `test/period_daily_comparison_test.dart`
- `test/health_test.dart`
- The Android debug APK builds successfully.

## Implementation

- `lib/services/cycle_training_insights.dart`
- `lib/services/period_daily_comparison.dart`
- `lib/widgets/cycle_training_dashboard.dart`
- `lib/widgets/period_daily_comparison_card.dart`
- `lib/widgets/health_cards.dart`
