import '../models/mood.dart';
import '../models/period.dart';
import '../models/workout.dart';

enum PeriodComparisonWindow { days7, days30, days90, months6 }

enum PeriodDailyRatingMetric { energy, sleep, pain, mood, stress, productChanges, productFullness }

enum PeriodDailyTrainingMetric { trainingDays, workingSets, minutes, liftLoad, liftReps }

class PeriodDailyLiftObservation {
  const PeriodDailyLiftObservation({required this.load, required this.reps, required this.rpe});

  final double load;
  final int reps;
  final double? rpe;
}

extension PeriodComparisonWindowRange on PeriodComparisonWindow {
  DateTime startDate(DateTime endDate) {
    final end = _dateOnly(endDate);
    return switch (this) {
      PeriodComparisonWindow.days7 => DateTime(end.year, end.month, end.day - 6),
      PeriodComparisonWindow.days30 => DateTime(end.year, end.month, end.day - 29),
      PeriodComparisonWindow.days90 => DateTime(end.year, end.month, end.day - 89),
      PeriodComparisonWindow.months6 => _subtractMonths(end, 6),
    };
  }
}

class PeriodDailyComparisonPoint {
  const PeriodDailyComparisonPoint({
    required this.date,
    required this.energy,
    required this.sleep,
    required this.pain,
    required this.mood,
    required this.stress,
    required this.productChanges,
    required this.averageProductFullness,
    required this.workoutSessions,
    required this.workingSets,
    required this.workoutMinutes,
    required this.liftObservations,
    required this.estimatedPhase,
    required this.hasRecordedBleeding,
  });

  final DateTime date;
  final int? energy;
  final int? sleep;
  final int? pain;
  final int? mood;
  final int? stress;
  final int? productChanges;
  final double? averageProductFullness;
  final int workoutSessions;
  final int workingSets;
  final double workoutMinutes;
  final Map<String, PeriodDailyLiftObservation> liftObservations;
  final PeriodPhase? estimatedPhase;
  final bool hasRecordedBleeding;

  double? rating(PeriodDailyRatingMetric metric) => switch (metric) {
    PeriodDailyRatingMetric.energy => energy?.toDouble(),
    PeriodDailyRatingMetric.sleep => sleep?.toDouble(),
    PeriodDailyRatingMetric.pain => pain?.toDouble(),
    PeriodDailyRatingMetric.mood => mood?.toDouble(),
    PeriodDailyRatingMetric.stress => stress?.toDouble(),
    PeriodDailyRatingMetric.productChanges => productChanges?.toDouble(),
    PeriodDailyRatingMetric.productFullness => averageProductFullness,
  };

  double? trainingValue(PeriodDailyTrainingMetric metric, {String? exerciseId}) => switch (metric) {
    PeriodDailyTrainingMetric.trainingDays => workoutSessions > 0 ? 1 : 0,
    PeriodDailyTrainingMetric.workingSets => workingSets.toDouble(),
    PeriodDailyTrainingMetric.minutes => workoutMinutes,
    PeriodDailyTrainingMetric.liftLoad => exerciseId == null ? null : liftObservations[exerciseId]?.load,
    PeriodDailyTrainingMetric.liftReps =>
      exerciseId == null ? null : liftObservations[exerciseId]?.reps.toDouble(),
  };
}

class PeriodDailyComparison {
  const PeriodDailyComparison({
    required this.startDate,
    required this.endDate,
    required this.points,
    required this.exerciseOptions,
  });

  final DateTime startDate;
  final DateTime endDate;
  final List<PeriodDailyComparisonPoint> points;
  final List<({String id, String name})> exerciseOptions;

  int get ratingObservations => points
      .where(
        (point) =>
            point.energy != null ||
            point.sleep != null ||
            point.pain != null ||
            point.mood != null ||
            point.stress != null ||
            point.productChanges != null ||
            point.averageProductFullness != null,
      )
      .length;

  static PeriodDailyComparison calculate({
    required Iterable<PeriodDayLog> logs,
    required Iterable<LoggedSession> sessions,
    Iterable<MoodEntry> moods = const [],
    required PeriodPhase? Function(DateTime date) phaseOn,
    required bool Function(DateTime date) isPeriodDay,
    required DateTime today,
    required PeriodComparisonWindow window,
  }) {
    final endDate = _dateOnly(today);
    final startDate = window.startDate(endDate);
    final ratingsByDate = <DateTime, _DailyRatings>{};
    for (final log in logs) {
      if (log.source != PeriodDayLogSource.local) continue;
      final date = _dateOnly(log.date);
      if (date.isBefore(startDate) || date.isAfter(endDate)) continue;
      final ratings = ratingsByDate.putIfAbsent(date, _DailyRatings.new)
        ..energy ??= _rating(log.energy, 1, 5)
        ..sleep ??= _rating(log.sleep, 1, 5)
        ..pain ??= _rating(log.painLevel, 0, 10);
      if (log.productEvents.isNotEmpty) {
        ratings.productChanges ??= 0;
        for (final event in log.productEvents) {
          if (event.action != PeriodProductAction.changed) continue;
          ratings.productChanges = ratings.productChanges! + 1;
          final fullness = event.fullnessPercent;
          if (fullness != null && fullness >= 0 && fullness <= 100) {
            ratings.productFullnessSum += fullness;
            ratings.productFullnessCount++;
          }
        }
      }
    }
    for (final mood in moods) {
      final date = _dateOnly(mood.date);
      if (date.isBefore(startDate) || date.isAfter(endDate)) continue;
      ratingsByDate.putIfAbsent(date, _DailyRatings.new)
        ..mood ??= _rating(mood.mood, 1, 5)
        ..stress ??= _rating(mood.stress, 1, 5);
    }

    final trainingByDate = <DateTime, _DailyTraining>{};
    final exerciseNames = <String, String>{};
    for (final session in sessions) {
      final date = _dateOnly(session.day);
      if (date.isBefore(startDate) || date.isAfter(endDate)) continue;
      final training = trainingByDate.putIfAbsent(date, _DailyTraining.new);
      training
        ..sessions += 1
        ..workingSets += session.setCount
        ..durationSeconds += session.durationSec;
      for (final exercise in session.exercises) {
        final workingSets = exercise.sets
            .where((set) => set.counts && set.reps > 0 && set.weight.isFinite && set.weight >= 0)
            .toList();
        if (workingSets.isEmpty) continue;
        exerciseNames.putIfAbsent(exercise.id, () => exercise.name);
        final bestSet = workingSets.reduce((best, candidate) {
          if (candidate.weight > best.weight) return candidate;
          if (candidate.weight == best.weight && candidate.reps > best.reps) return candidate;
          return best;
        });
        final existing = training.liftObservations[exercise.id];
        if (existing == null ||
            bestSet.weight > existing.load ||
            bestSet.weight == existing.load && bestSet.reps > existing.reps) {
          training.liftObservations[exercise.id] = PeriodDailyLiftObservation(
            load: bestSet.weight,
            reps: bestSet.reps,
            rpe: bestSet.rpe,
          );
        }
      }
    }

    final dayCount = _calendarDaysBetween(startDate, endDate) + 1;
    final points = List<PeriodDailyComparisonPoint>.generate(dayCount, (index) {
      final date = DateTime(startDate.year, startDate.month, startDate.day + index);
      final training = trainingByDate[date];
      final ratings = ratingsByDate[date];
      return PeriodDailyComparisonPoint(
        date: date,
        energy: ratings?.energy,
        sleep: ratings?.sleep,
        pain: ratings?.pain,
        mood: ratings?.mood,
        stress: ratings?.stress,
        productChanges: ratings?.productChanges,
        averageProductFullness: ratings == null || ratings.productFullnessCount == 0
            ? null
            : ratings.productFullnessSum / ratings.productFullnessCount,
        workoutSessions: training?.sessions ?? 0,
        workingSets: training?.workingSets ?? 0,
        workoutMinutes: (training?.durationSeconds ?? 0) / 60,
        liftObservations: Map.unmodifiable(
          training?.liftObservations ?? const <String, PeriodDailyLiftObservation>{},
        ),
        estimatedPhase: phaseOn(date),
        hasRecordedBleeding: isPeriodDay(date),
      );
    });
    final exerciseOptions = [for (final entry in exerciseNames.entries) (id: entry.key, name: entry.value)]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return PeriodDailyComparison(
      startDate: startDate,
      endDate: endDate,
      points: List.unmodifiable(points),
      exerciseOptions: List.unmodifiable(exerciseOptions),
    );
  }
}

class _DailyRatings {
  int? energy;
  int? sleep;
  int? pain;
  int? mood;
  int? stress;
  int? productChanges;
  int productFullnessSum = 0;
  int productFullnessCount = 0;
}

class _DailyTraining {
  int sessions = 0;
  int workingSets = 0;
  int durationSeconds = 0;
  final Map<String, PeriodDailyLiftObservation> liftObservations = {};
}

int? _rating(int? value, int minimum, int maximum) =>
    value != null && value >= minimum && value <= maximum ? value : null;

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

int _calendarDaysBetween(DateTime start, DateTime end) => DateTime.utc(
  end.year,
  end.month,
  end.day,
).difference(DateTime.utc(start.year, start.month, start.day)).inDays;

DateTime _subtractMonths(DateTime date, int months) {
  final firstOfMonth = DateTime(date.year, date.month - months, 1);
  final lastDay = DateTime(firstOfMonth.year, firstOfMonth.month + 1, 0).day;
  return DateTime(firstOfMonth.year, firstOfMonth.month, date.day.clamp(1, lastDay));
}
