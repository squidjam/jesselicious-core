enum JournalMoodDimension { mood, energy, stress, sleep, pain }

class JournalPerformanceDay {
  const JournalPerformanceDay({
    required this.date,
    required this.sets,
    required this.volumeKg,
    this.mood,
    this.energy,
    this.stress,
    this.sleep,
    this.pain,
    required this.periodDay,
  });

  final DateTime date;
  final int sets;
  final double volumeKg;
  final int? mood;
  final int? energy;
  final int? stress;
  final int? sleep;
  final int? pain;
  final bool periodDay;
}

class JournalInsightsRequest {
  JournalInsightsRequest({
    required this.through,
    this.windowDays = 90,
    required Iterable<JournalPerformanceDay> days,
  }) : days = List.unmodifiable(days);

  final DateTime through;
  final int windowDays;
  final List<JournalPerformanceDay> days;
}

class JournalDailyAverage {
  const JournalDailyAverage({required this.days, required this.volumeKg, required this.sets});

  final int days;
  final double volumeKg;
  final double sets;
}

class JournalMoodComparison {
  const JournalMoodComparison({required this.dimension, required this.lower, required this.higher});

  final JournalMoodDimension dimension;
  final JournalDailyAverage lower;
  final JournalDailyAverage higher;
}

class JournalPeriodSummary {
  const JournalPeriodSummary({required this.days, required this.volumeKg, required this.sets});

  final int days;
  final double volumeKg;
  final double sets;
}

class JournalPerformanceInsights {
  JournalPerformanceInsights({required Iterable<JournalMoodComparison> moodComparisons, required this.periodSummary})
      : moodComparisons = List.unmodifiable(moodComparisons);

  final List<JournalMoodComparison> moodComparisons;
  final JournalPeriodSummary? periodSummary;
}

abstract interface class JournalInsightsPort {
  JournalPerformanceInsights analyze(JournalInsightsRequest request);
}
