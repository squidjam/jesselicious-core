import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/mood.dart';
import 'package:jesselicious/models/period.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/period_daily_comparison.dart';

void main() {
  test('comparison windows contain aligned daily points and both endpoints', () {
    final today = DateTime(2026, 12, 31);
    for (final (window, expectedDays) in [
      (PeriodComparisonWindow.days7, 7),
      (PeriodComparisonWindow.days30, 30),
      (PeriodComparisonWindow.days90, 90),
    ]) {
      final result = PeriodDailyComparison.calculate(
        logs: const [],
        sessions: const [],
        phaseOn: (_) => null,
        isPeriodDay: (_) => false,
        today: today,
        window: window,
      );
      expect(result.points, hasLength(expectedDays));
      expect(result.points.first.date, result.startDate);
      expect(result.points.last.date, result.endDate);
    }
    final sixMonths = PeriodDailyComparison.calculate(
      logs: const [],
      sessions: const [],
      phaseOn: (_) => null,
      isPeriodDay: (_) => false,
      today: today,
      window: PeriodComparisonWindow.months6,
    );
    expect(sixMonths.startDate, DateTime(2026, 6, 30));
    expect(sixMonths.points.length, greaterThan(180));
  });

  test('daily values stay distinct from missing and align with training', () {
    final today = DateTime(2026, 3, 31);
    final result = PeriodDailyComparison.calculate(
      logs: [
        PeriodDayLog(
          id: 'local',
          date: today,
          energy: 5,
          sleep: 2,
          painLevel: 0,
          productEvents: [
            PeriodProductEvent(
              id: 'first-change',
              at: today,
              product: PeriodProduct.pad,
              action: PeriodProductAction.changed,
              fullnessPercent: 80,
            ),
            PeriodProductEvent(
              id: 'second-change',
              at: today,
              product: PeriodProduct.pad,
              action: PeriodProductAction.changed,
              fullnessPercent: 100,
            ),
            PeriodProductEvent(
              id: 'check',
              at: today,
              product: PeriodProduct.pad,
              action: PeriodProductAction.checked,
            ),
          ],
        ),
        PeriodDayLog(id: 'imported', date: today, energy: 1, source: PeriodDayLogSource.healthConnect),
      ],
      moods: [MoodEntry(id: 'mood', date: today, mood: 4, stress: 2)],
      sessions: [
        LoggedSession(DateTime(2026, 3, 31, 9), 3600, [
          LoggedExercise('squat', 'Squat', 'legs', [
            LoggedSet(5, 60),
            LoggedSet(8, 60, rpe: 7),
            LoggedSet(1, 100, kind: SetKind.warmup),
          ]),
        ]),
      ],
      phaseOn: (_) => PeriodPhase.menstrual,
      isPeriodDay: (date) => date.day == 31,
      today: today,
      window: PeriodComparisonWindow.days7,
    );

    final point = result.points.last;
    expect(point.energy, 5);
    expect(point.sleep, 2);
    expect(point.pain, 0);
    expect(point.mood, 4);
    expect(point.stress, 2);
    expect(point.productChanges, 2);
    expect(point.averageProductFullness, 90);
    expect(point.rating(PeriodDailyRatingMetric.productChanges), 2);
    expect(point.rating(PeriodDailyRatingMetric.productFullness), 90);
    expect(point.workoutSessions, 1);
    expect(point.workingSets, 2);
    expect(point.workoutMinutes, 60);
    expect(point.trainingValue(PeriodDailyTrainingMetric.liftLoad, exerciseId: 'squat'), 60);
    expect(point.trainingValue(PeriodDailyTrainingMetric.liftReps, exerciseId: 'squat'), 8);
    expect(point.estimatedPhase, PeriodPhase.menstrual);
    expect(point.hasRecordedBleeding, isTrue);
    expect(result.points[result.points.length - 2].energy, isNull);
    expect(result.points[result.points.length - 2].workoutSessions, 0);
  });
}
