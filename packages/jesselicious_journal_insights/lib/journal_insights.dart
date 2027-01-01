import 'package:jesselicious_contracts/journal_insights.dart';

class JournalInsightsAnalyzer implements JournalInsightsPort {
  const JournalInsightsAnalyzer();

  @override
  JournalPerformanceInsights analyze(JournalInsightsRequest request) {
    final end = _dayKey(request.through);
    final span = request.windowDays.clamp(1, 3650).toInt();
    final start = end.subtract(Duration(days: span - 1));
    final byDay = <DateTime, JournalPerformanceDay>{};
    for (final entry in request.days) {
      final date = _dayKey(entry.date);
      if (date.isBefore(start) || date.isAfter(end)) continue;
      byDay[date] = JournalPerformanceDay(
        date: date,
        sets: entry.sets,
        volumeKg: entry.volumeKg,
        mood: entry.mood,
        energy: entry.energy,
        stress: entry.stress,
        sleep: entry.sleep,
        pain: entry.pain,
        periodDay: entry.periodDay,
      );
    }

    final moodComparisons = <JournalMoodComparison>[];
    for (final dimension in JournalMoodDimension.values) {
      final lower = <JournalPerformanceDay>[];
      final higher = <JournalPerformanceDay>[];
      for (final day in byDay.values) {
        final value = _moodValue(day, dimension);
        if (value == null) continue;
        if (value <= 2) lower.add(day);
        if (value >= 4) higher.add(day);
      }
      if (lower.length < 3 || higher.length < 3) continue;
      moodComparisons.add(JournalMoodComparison(
        dimension: dimension,
        lower: _average(lower),
        higher: _average(higher),
      ));
    }

    JournalPeriodSummary? periodSummary;
    final periodDays = byDay.values.where((day) => day.periodDay).toList();
    if (periodDays.length >= 3) {
      final average = _average(periodDays);
      periodSummary = JournalPeriodSummary(days: average.days, volumeKg: average.volumeKg, sets: average.sets);
    }

    return JournalPerformanceInsights(moodComparisons: moodComparisons, periodSummary: periodSummary);
  }

  JournalDailyAverage _average(List<JournalPerformanceDay> days) => JournalDailyAverage(
        days: days.length,
        volumeKg: days.fold(0.0, (sum, day) => sum + day.volumeKg) / days.length,
        sets: days.fold(0.0, (sum, day) => sum + day.sets) / days.length,
      );

  int? _moodValue(JournalPerformanceDay day, JournalMoodDimension dimension) => switch (dimension) {
        JournalMoodDimension.mood => day.mood,
        JournalMoodDimension.energy => day.energy,
        JournalMoodDimension.stress => day.stress,
        JournalMoodDimension.sleep => day.sleep,
        JournalMoodDimension.pain => day.pain,
      };

  DateTime _dayKey(DateTime date) => DateTime(date.year, date.month, date.day);
}
