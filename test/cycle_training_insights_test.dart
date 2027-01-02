import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/period.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/cycle_training_insights.dart';

void main() {
  test('uses the top working set and keeps observations separated by phase', () {
    final insights = CycleTrainingInsights.calculate(
      periodEntries: [PeriodEntry(id: 'cycle', startDate: DateTime(2026, 1, 1))],
      sessions: [
        LoggedSession(DateTime(2026, 1, 1, 17), 1800, [
          LoggedExercise('bench', 'Bench Press', 'chest', [
            LoggedSet(10, 100, kind: SetKind.warmup),
            LoggedSet(8, 40, rpe: 7),
            LoggedSet(5, 50, rpe: 8),
          ]),
        ]),
        LoggedSession(DateTime(2026, 1, 2, 17), 1800, [
          LoggedExercise('bench', 'Bench Press', 'chest', [LoggedSet(7, 45, rpe: 7.5)]),
        ]),
      ],
      phaseOn: (date) => date.day.isEven ? PeriodPhase.luteal : PeriodPhase.follicular,
      now: DateTime(2026, 1, 3),
    );

    final bench = insights.observationsFor('bench');
    expect(bench, hasLength(2));
    expect(bench.first.phase, PeriodPhase.follicular);
    expect(bench.first.load, 50);
    expect(bench.first.reps, 5);
    expect(bench.first.rpe, 8);
    expect(bench.last.phase, PeriodPhase.luteal);
    expect(insights.exerciseOptions.single.id, 'bench');
  });

  test('cycle history uses calendar days and marks the latest interval partial', () {
    LoggedSession session(DateTime date) => LoggedSession(date, 1800, [
      LoggedExercise('bench', 'Bench Press', 'chest', [LoggedSet(8, 30)]),
    ]);
    final insights = CycleTrainingInsights.calculate(
      periodEntries: [
        PeriodEntry(id: 'one', startDate: DateTime(2026, 1, 1)),
        PeriodEntry(id: 'duplicate', startDate: DateTime(2026, 1, 1)),
        PeriodEntry(id: 'two', startDate: DateTime(2026, 1, 29)),
        PeriodEntry(id: 'three', startDate: DateTime(2026, 2, 26)),
      ],
      sessions: [
        session(DateTime(2026, 1, 1)),
        session(DateTime(2026, 1, 15)),
        session(DateTime(2026, 1, 29)),
        session(DateTime(2026, 2, 26)),
        session(DateTime(2026, 3, 2)),
        session(DateTime(2026, 3, 4)),
      ],
      phaseOn: (_) => PeriodPhase.follicular,
      now: DateTime(2026, 3, 3),
    );

    expect(insights.cycleWindows, hasLength(3));
    expect(insights.cycleWindows[0].cycleDays, 28);
    expect(insights.cycleWindows[0].sessionCount, 2);
    expect(insights.cycleWindows[0].trainingDays, 2);
    expect(insights.cycleWindows[0].workingSets, 2);
    expect(insights.cycleWindows[1].inProgress, isFalse);
    expect(insights.cycleWindows[2].inProgress, isTrue);
    expect(insights.cycleWindows[2].cycleDays, 6);
    expect(insights.cycleWindows[2].sessionCount, 2);
  });
}
