import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/period.dart';
import 'package:jesselicious/services/period_product_timer.dart';
import 'package:jesselicious/services/tracking_reminder.dart';

void main() {
  final start = DateTime(2026, 4, 1, 8);

  PeriodProductEvent event(
    String id,
    DateTime at,
    PeriodProductAction action, {
    int? fullness,
    String? profileId = 'cup-profile',
    int? capacity = 30,
  }) => PeriodProductEvent(
    id: id,
    at: at,
    product: PeriodProduct.cup,
    action: action,
    profileId: profileId,
    profileName: profileId == null ? null : 'Daily cup',
    capacityMl: capacity,
    fullnessPercent: fullness,
  );

  PeriodDayLog log(List<PeriodProductEvent> events, {DateTime? date}) =>
      PeriodDayLog(id: 'day-${date ?? start}', date: date ?? start, productEvents: events);

  test('inspection readings refine an estimate without restarting the run', () {
    final estimate = PeriodProductTimer.estimate(
      logs: [
        log([
          event('change', start, PeriodProductAction.changed),
          event('check-1', start.add(const Duration(hours: 1)), PeriodProductAction.checked, fullness: 30),
          event('check-2', start.add(const Duration(hours: 2)), PeriodProductAction.checked, fullness: 50),
        ]),
      ],
      now: start.add(const Duration(hours: 2)),
    );

    expect(estimate.status, PeriodProductTimerStatus.active);
    expect(estimate.source, PeriodProductTimerSource.measured);
    expect(estimate.startedAt, start);
    expect(estimate.fullnessPercent, 50);
    expect(estimate.ratePercentPerHour, 25);
    expect(estimate.dueAt, start.add(const Duration(hours: 3, minutes: 12)));
  });

  test('insufficient readings use only a configured manual fallback', () {
    final events = [event('change', start, PeriodProductAction.changed)];
    final noFallback = PeriodProductTimer.estimate(logs: [log(events)], now: start);
    final fallback = PeriodProductTimer.estimate(
      logs: [log(events)],
      now: start,
      fallbackIntervalMinutes: 180,
    );

    expect(noFallback.status, PeriodProductTimerStatus.active);
    expect(noFallback.dueAt, isNull);
    expect(noFallback.source, isNull);
    expect(fallback.source, PeriodProductTimerSource.fallback);
    expect(fallback.dueAt, start.add(const Duration(hours: 3)));
  });

  test('change starts a new interval and stop ends the active estimate', () {
    final changedAt = start.add(const Duration(hours: 2));
    final active = PeriodProductTimer.estimate(
      logs: [
        log([
          event('first-change', start, PeriodProductAction.changed),
          event('check', start.add(const Duration(hours: 1)), PeriodProductAction.checked, fullness: 40),
          event('second-change', changedAt, PeriodProductAction.changed, fullness: 75),
        ]),
      ],
      now: changedAt,
      fallbackIntervalMinutes: 180,
    );
    final stopped = PeriodProductTimer.estimate(
      logs: [
        log([
          event('change', start, PeriodProductAction.changed),
          event('stop', start.add(const Duration(minutes: 5)), PeriodProductAction.stopped),
        ]),
      ],
      now: start.add(const Duration(minutes: 10)),
      fallbackIntervalMinutes: 180,
    );

    expect(active.startedAt, changedAt);
    expect(active.dueAt, isNotNull);
    expect(stopped.status, PeriodProductTimerStatus.stopped);
    expect(stopped.dueAt, isNull);
  });

  test('future and zero-duration readings do not train the estimate', () {
    final future = start.add(const Duration(hours: 3));
    final estimate = PeriodProductTimer.estimate(
      logs: [
        log([
          event('change', start, PeriodProductAction.changed),
          event('same-time', start, PeriodProductAction.checked, fullness: 70),
          event('future', future, PeriodProductAction.checked, fullness: 90),
        ]),
      ],
      now: start.add(const Duration(hours: 1)),
      fallbackIntervalMinutes: 120,
    );

    expect(estimate.source, PeriodProductTimerSource.fallback);
    expect(estimate.dueAt, start.add(const Duration(hours: 2)));
  });

  test('same-time start check does not replace the advancing baseline', () {
    final estimate = PeriodProductTimer.estimate(
      logs: [
        log([
          event('change', start, PeriodProductAction.changed),
          event('same-time', start, PeriodProductAction.checked, fullness: 70),
          event('hour-one', start.add(const Duration(hours: 1)), PeriodProductAction.checked, fullness: 30),
          event('hour-two', start.add(const Duration(hours: 2)), PeriodProductAction.checked, fullness: 50),
        ]),
      ],
      now: start.add(const Duration(hours: 2)),
    );

    expect(estimate.source, PeriodProductTimerSource.measured);
  });

  test('modeled prediction is capped to a conservative projection horizon', () {
    final estimate = PeriodProductTimer.estimate(
      logs: [
        log([
          event('change', start, PeriodProductAction.changed),
          event('check-1', start.add(const Duration(hours: 1)), PeriodProductAction.checked, fullness: 1),
          event('check-2', start.add(const Duration(hours: 2)), PeriodProductAction.checked, fullness: 2),
        ]),
      ],
      now: start.add(const Duration(hours: 2)),
    );

    expect(estimate.source, PeriodProductTimerSource.measured);
    expect(estimate.dueAt, start.add(PeriodProductTimer.maximumProjection));
  });

  test('reminder plan is bounded to one lead and one overdue notification', () {
    final now = start;
    final dueAt = now.add(const Duration(hours: 2));
    final both = planPeriodProductReminders(dueAt: dueAt, now: now, leadMinutes: 30);
    final overdueOnly = planPeriodProductReminders(
      dueAt: now.add(const Duration(minutes: 10)),
      now: now,
      leadMinutes: 30,
    );
    final elapsed = planPeriodProductReminders(
      dueAt: now.subtract(const Duration(hours: 2)),
      now: now,
      leadMinutes: 30,
    );

    expect(both, hasLength(2));
    expect(both.first.kind, PeriodProductReminderKind.lead);
    expect(both.first.at, dueAt.subtract(const Duration(minutes: 30)));
    expect(both.last.kind, PeriodProductReminderKind.overdue);
    expect(both.last.at, dueAt.add(const Duration(hours: 1)));
    expect(overdueOnly, hasLength(1));
    expect(overdueOnly.single.kind, PeriodProductReminderKind.overdue);
    expect(elapsed, isEmpty);
    expect(planPeriodProductReminders(dueAt: null, now: now, leadMinutes: 30), isEmpty);
  });

  test('product reminder identifiers stay separate from existing tracking reminders', () {
    expect(TrackingReminder.productCheckLeadId, isNot(1120));
    expect(TrackingReminder.productCheckLeadId, isNot(1121));
    expect(TrackingReminder.productCheckOverdueId, isNot(1120));
    expect(TrackingReminder.productCheckOverdueId, isNot(1121));
    expect(TrackingReminder.productCheckLeadId, isNot(TrackingReminder.productCheckOverdueId));
  });
}
