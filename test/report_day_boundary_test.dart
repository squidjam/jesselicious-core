import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/day_clock.dart' show dayCutoffHour;
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  setUp(() {
    dayCutoffHour = 0;
    fit.sessions.clear();
  });

  tearDown(() {
    dayCutoffHour = 0;
    fit.sessions.clear();
  });

  test('report record baselines use logical session days', () {
    dayCutoffHour = 2;
    fit.sessions.addAll([
      _bench(DateTime(2026, 12, 29, 18, 30), 80),
      _bench(DateTime(2026, 12, 30, 1, 30), 100),
      _bench(DateTime(2026, 12, 30, 13, 30), 95),
    ]);

    final report = fit.rangeReport(DateTime(2026, 12, 30, 12), DateTime(2026, 12, 30, 12));

    expect(report.records, isEmpty);
  });

  test('previous-period totals use logical session days', () {
    dayCutoffHour = 2;
    fit.sessions.add(_bench(DateTime(2026, 12, 30, 1, 30), 100));

    final report = fit.rangeReport(DateTime(2026, 12, 30, 12), DateTime(2026, 12, 30, 12));

    expect(report.prev?.sessions, 1);
  });

  test('workout report sections include sessions from their logical day', () {
    dayCutoffHour = 2;
    fit.sessions.add(_bench(DateTime(2026, 12, 30, 1, 30), 100));
    final day = DateTime(2026, 12, 29);
    final range = RangeReport(
      from: day,
      to: day,
      sessions: 0,
      sets: 0,
      volume: 0,
      minutes: 0,
      activeDays: 0,
      lifts: [],
      records: [],
      muscles: [],
    );

    expect(fit.reportCsvSections(range), {ReportSection.workouts});
  });
}

LoggedSession _bench(DateTime finished, double weight) => LoggedSession(finished, 1800, [
  LoggedExercise('EIeI8Vf', 'Barbell Bench Press', 'chest', [LoggedSet(1, weight)]),
]);