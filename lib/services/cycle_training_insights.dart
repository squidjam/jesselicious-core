import '../models/period.dart';
import '../models/workout.dart';

typedef CycleTrainingPhaseLookup = PeriodPhase? Function(DateTime date);

class CycleLiftObservation {
  const CycleLiftObservation({
    required this.date,
    required this.phase,
    required this.load,
    required this.reps,
    required this.rpe,
  });

  final DateTime date;
  final PeriodPhase phase;
  final double load;
  final int reps;
  final double? rpe;
}

class CycleTrainingWindow {
  const CycleTrainingWindow({
    required this.start,
    required this.nextStart,
    required this.inProgress,
    required this.cycleDays,
    required this.sessionCount,
    required this.trainingDays,
    required this.workingSets,
  });

  final DateTime start;
  final DateTime? nextStart;
  final bool inProgress;
  final int cycleDays;
  final int sessionCount;
  final int trainingDays;
  final int workingSets;
}

class CycleTrainingInsights {
  const CycleTrainingInsights._({
    required this.exerciseOptions,
    required this.liftObservations,
    required this.cycleWindows,
  });

  static const cycleWindowLimit = 6;

  final List<({String id, String name})> exerciseOptions;
  final Map<String, List<CycleLiftObservation>> liftObservations;
  final List<CycleTrainingWindow> cycleWindows;

  List<CycleLiftObservation> observationsFor(String exerciseId) => liftObservations[exerciseId] ?? const [];

  static CycleTrainingInsights calculate({
    required Iterable<PeriodEntry> periodEntries,
    required Iterable<LoggedSession> sessions,
    required CycleTrainingPhaseLookup phaseOn,
    DateTime? now,
  }) {
    final today = _dateOnly(now ?? DateTime.now());
    final orderedSessions = [...sessions]..sort((a, b) => a.day.compareTo(b.day));
    final exerciseNames = <String, String>{};
    final liftObservations = <String, List<CycleLiftObservation>>{};

    for (final session in orderedSessions) {
      final day = _dateOnly(session.day);
      final phase = phaseOn(day);
      if (phase == null) continue;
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
        liftObservations
            .putIfAbsent(exercise.id, () => [])
            .add(
              CycleLiftObservation(
                date: day,
                phase: phase,
                load: bestSet.weight,
                reps: bestSet.reps,
                rpe: bestSet.rpe,
              ),
            );
      }
    }

    final starts = <DateTime>{
      for (final entry in periodEntries)
        if (!_dateOnly(entry.startDate).isAfter(today)) _dateOnly(entry.startDate),
    }.toList()..sort();
    final windows = <CycleTrainingWindow>[];
    for (var index = 0; index < starts.length; index++) {
      final start = starts[index];
      final nextStart = index + 1 < starts.length ? starts[index + 1] : null;
      final inProgress = nextStart == null;
      final cycleDays = nextStart == null
          ? _calendarDaysBetween(start, today) + 1
          : _calendarDaysBetween(start, nextStart);
      final intervalSessions = orderedSessions.where((session) {
        final day = _dateOnly(session.day);
        return !day.isBefore(start) && (nextStart == null ? !day.isAfter(today) : day.isBefore(nextStart));
      }).toList();
      final trainingDays = {for (final session in intervalSessions) _dateOnly(session.day)};
      final workingSets = intervalSessions.fold<int>(
        0,
        (total, session) =>
            total +
            session.exercises.fold<int>(
              0,
              (sets, exercise) => sets + exercise.sets.where((set) => set.counts && set.reps > 0).length,
            ),
      );
      windows.add(
        CycleTrainingWindow(
          start: start,
          nextStart: nextStart,
          inProgress: inProgress,
          cycleDays: cycleDays,
          sessionCount: intervalSessions.length,
          trainingDays: trainingDays.length,
          workingSets: workingSets,
        ),
      );
    }

    final recentWindows = windows.length > cycleWindowLimit
        ? windows.sublist(windows.length - cycleWindowLimit)
        : windows;
    final options = [for (final entry in exerciseNames.entries) (id: entry.key, name: entry.value)]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return CycleTrainingInsights._(
      exerciseOptions: List.unmodifiable(options),
      liftObservations: Map.unmodifiable({
        for (final entry in liftObservations.entries)
          entry.key: List<CycleLiftObservation>.unmodifiable(entry.value),
      }),
      cycleWindows: List.unmodifiable(recentWindows),
    );
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

int _calendarDaysBetween(DateTime start, DateTime end) => DateTime.utc(
  end.year,
  end.month,
  end.day,
).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
