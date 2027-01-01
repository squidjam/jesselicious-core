import 'package:jesselicious_contracts/journal_insights.dart';
import 'package:jesselicious_journal_insights/journal_insights.dart';

import '../../models/mood.dart';
import '../../models/note.dart';
import '../../models/period.dart';
import '../../models/workout.dart';

class JournalDayContext {
  const JournalDayContext({
    required this.date,
    required this.notes,
    required this.workouts,
    required this.sets,
    required this.durationSec,
    required this.volumeKg,
    required this.mood,
    required this.periodDay,
    required this.lastPeriodStart,
    required this.cycleDay,
  });

  final DateTime date;
  final List<GymNote> notes;
  final int workouts;
  final int sets;
  final int durationSec;
  final double volumeKg;
  final MoodEntry? mood;
  final bool periodDay;
  final DateTime? lastPeriodStart;
  final int? cycleDay;
}

class JournalInsightsAdapter {
  const JournalInsightsAdapter({JournalInsightsPort insights = const JournalInsightsAnalyzer()}) : _insights = insights;

  final JournalInsightsPort _insights;

  JournalDayContext dayContext({
    required DateTime date,
    required Iterable<GymNote> notes,
    required Iterable<LoggedSession> sessions,
    required MoodEntry? mood,
    required bool moodEnabled,
    required Iterable<PeriodEntry> periodEntries,
    required bool periodEnabled,
    required int? averageCycleLength,
  }) {
    final day = _dayKey(date);
    final daySessions = sessions.where((session) => _dayKey(session.day) == day);
    final metrics = _JournalTrainingMetrics();
    for (final session in daySessions) {
      metrics.add(session);
    }
    DateTime? lastPeriodStart;
    for (final entry in periodEntries) {
      if (!_dayKey(entry.startDate).isAfter(day)) lastPeriodStart = entry.startDate;
    }

    return JournalDayContext(
      date: day,
      notes: List.unmodifiable(notes.where((note) => _dayKey(note.date) == day)),
      workouts: metrics.workouts,
      sets: metrics.sets,
      durationSec: metrics.durationSec,
      volumeKg: metrics.volumeKg,
      mood: moodEnabled ? mood : null,
      periodDay: periodEnabled && _isPeriodDay(day, periodEntries),
      lastPeriodStart: periodEnabled && lastPeriodStart != null ? _dayKey(lastPeriodStart) : null,
      cycleDay: periodEnabled ? _cycleDay(day, periodEntries, averageCycleLength) : null,
    );
  }

  JournalPerformanceInsights performanceInsights({
    required DateTime through,
    int windowDays = 90,
    required Iterable<LoggedSession> sessions,
    required Iterable<MoodEntry> moodEntries,
    required bool moodEnabled,
    required Iterable<PeriodEntry> periodEntries,
    required bool periodEnabled,
  }) {
    final end = _dayKey(through);
    final span = windowDays.clamp(1, 3650).toInt();
    final start = end.subtract(Duration(days: span - 1));
    final byDay = <DateTime, _JournalTrainingMetrics>{};
    for (final session in sessions) {
      final day = _dayKey(session.day);
      if (day.isBefore(start) || day.isAfter(end)) continue;
      (byDay[day] ??= _JournalTrainingMetrics()).add(session);
    }

    final moodsByDay = <DateTime, MoodEntry>{};
    if (moodEnabled) {
      for (final entry in moodEntries) {
        final day = _dayKey(entry.date);
        if (!day.isBefore(start) && !day.isAfter(end) && byDay.containsKey(day)) moodsByDay[day] = entry;
      }
    }

    return _insights.analyze(JournalInsightsRequest(
      through: end,
      windowDays: span,
      days: [
        for (final entry in byDay.entries)
          JournalPerformanceDay(
            date: entry.key,
            sets: entry.value.sets,
            volumeKg: entry.value.volumeKg,
            mood: moodEnabled ? moodsByDay[entry.key]?.mood : null,
            energy: moodEnabled ? moodsByDay[entry.key]?.energy : null,
            stress: moodEnabled ? moodsByDay[entry.key]?.stress : null,
            sleep: moodEnabled ? moodsByDay[entry.key]?.sleep : null,
            pain: moodEnabled ? moodsByDay[entry.key]?.pain : null,
            periodDay: periodEnabled && _isPeriodDay(entry.key, periodEntries),
          ),
      ],
    ));
  }

  bool _isPeriodDay(DateTime date, Iterable<PeriodEntry> periodEntries) {
    final day = _dayKey(date);
    final today = _dayKey(DateTime.now());
    return periodEntries.any((entry) {
      final start = _dayKey(entry.startDate);
      if (day.isBefore(start)) return false;
      final end = entry.endDate;
      return end != null ? !day.isAfter(_dayKey(end)) : !day.isAfter(today);
    });
  }

  int? _cycleDay(DateTime date, Iterable<PeriodEntry> periodEntries, int? averageCycleLength) {
    final day = _dayKey(date);
    final entries = [...periodEntries]..sort((a, b) => a.startDate.compareTo(b.startDate));
    final index = entries.lastIndexWhere((entry) => !_dayKey(entry.startDate).isAfter(day));
    if (index < 0) return null;
    final current = entries[index];
    final nextStart = index + 1 < entries.length ? _dayKey(entries[index + 1].startDate) : null;
    final length = nextStart == null
        ? current.cycleLength ?? averageCycleLength
        : nextStart.difference(_dayKey(current.startDate)).inDays;
    final elapsed = day.difference(_dayKey(current.startDate)).inDays;
    if (length == null || length <= 0 || elapsed < 0 || elapsed >= length) return null;
    return elapsed + 1;
  }

  DateTime _dayKey(DateTime date) => DateTime(date.year, date.month, date.day);
}

class _JournalTrainingMetrics {
  int workouts = 0;
  int sets = 0;
  int durationSec = 0;
  double volumeKg = 0;

  void add(LoggedSession session) {
    workouts++;
    sets += session.setCount;
    if (session.durationSec > 0) durationSec += session.durationSec;
    for (final exercise in session.exercises) {
      if (exercise.on != null) {
        volumeKg += exercise.volume;
      } else {
        final copy = LoggedExercise(
          exercise.id,
          exercise.name,
          exercise.primary,
          exercise.sets,
          incline: exercise.incline,
          kcal: exercise.kcal,
        )..on = session.date;
        volumeKg += copy.volume;
      }
    }
  }
}
