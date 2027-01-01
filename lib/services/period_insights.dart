import '../models/period.dart';
import '../models/workout.dart';

typedef PeriodPhaseLookup = PeriodPhase? Function(DateTime date);
typedef PeriodCycleDayLookup = int? Function(DateTime date);

class PeriodMetricSummary {
  const PeriodMetricSummary({required this.average, required this.observations});

  final double average;
  final int observations;
}

class PeriodCycleComparison {
  const PeriodCycleComparison({
    required this.startDate,
    required this.loggedDays,
    required this.pain,
    required this.flowDays,
  });

  final DateTime startDate;
  final int loggedDays;
  final PeriodMetricSummary? pain;
  final Map<PeriodFlow, int> flowDays;

  int get flowObservationCount => flowDays.values.fold<int>(0, (total, count) => total + count);

  bool get hasLowSample =>
      (loggedDays > 0 && loggedDays < PeriodInsights.minimumSampleCount) ||
      (pain != null && pain!.observations < PeriodInsights.minimumSampleCount) ||
      (flowObservationCount > 0 && flowObservationCount < PeriodInsights.minimumSampleCount);
}

class PeriodProductInsight {
  const PeriodProductInsight({
    required this.profileId,
    required this.profileName,
    required this.product,
    required this.eventCount,
    required this.eventCounts,
    required this.fullnessAtChanges,
    required this.changesWithoutFullness,
  });

  final String? profileId;
  final String? profileName;
  final PeriodProduct product;
  final int eventCount;
  final Map<PeriodProductAction, int> eventCounts;
  final Map<int, int> fullnessAtChanges;
  final int changesWithoutFullness;

  int get fullnessObservationCount => fullnessAtChanges.values.fold<int>(0, (total, count) => total + count);

  bool get hasLowSample =>
      (eventCount > 0 && eventCount < PeriodInsights.minimumSampleCount) ||
      (fullnessObservationCount > 0 && fullnessObservationCount < PeriodInsights.minimumSampleCount);
}

class PeriodPhaseInsight {
  const PeriodPhaseInsight({
    required this.phase,
    required this.dailyLoggedDays,
    required this.dailyEnergy,
    required this.dailySleep,
    required this.dailyPain,
    required this.symptomDays,
    required this.flowDays,
    required this.clotDays,
    required this.productInsights,
    required this.workoutSessions,
    required this.workoutEnergy,
    required this.workoutSleep,
    required this.averageWorkoutMinutes,
  });

  final PeriodPhase phase;
  final int dailyLoggedDays;
  final PeriodMetricSummary? dailyEnergy;
  final PeriodMetricSummary? dailySleep;
  final PeriodMetricSummary? dailyPain;
  final Map<String, int> symptomDays;
  final Map<PeriodFlow, int> flowDays;
  final Map<PeriodClotLevel, int> clotDays;
  final Map<String, PeriodProductInsight> productInsights;
  final int workoutSessions;
  final PeriodMetricSummary? workoutEnergy;
  final PeriodMetricSummary? workoutSleep;
  final PeriodMetricSummary? averageWorkoutMinutes;

  bool get hasData =>
      dailyLoggedDays > 0 ||
      dailyPain != null ||
      symptomDays.isNotEmpty ||
      flowDays.isNotEmpty ||
      clotDays.isNotEmpty ||
      productInsights.isNotEmpty ||
      workoutSessions > 0;

  bool get hasLowFlowClotSample =>
      flowDays.values.any((count) => count < PeriodInsights.minimumSampleCount) ||
      clotDays.values.any((count) => count < PeriodInsights.minimumSampleCount);

  bool get hasLowSample {
    if (dailyLoggedDays > 0 && dailyLoggedDays < PeriodInsights.minimumSampleCount) return true;
    if (workoutSessions > 0 && workoutSessions < PeriodInsights.minimumSampleCount) return true;
    return [dailyEnergy, dailySleep, dailyPain, workoutEnergy, workoutSleep, averageWorkoutMinutes]
            .whereType<PeriodMetricSummary>()
            .any((metric) => metric.observations < PeriodInsights.minimumSampleCount) ||
        symptomDays.values.any((count) => count < PeriodInsights.minimumSampleCount) ||
        productInsights.values.any((product) => product.hasLowSample) ||
        hasLowFlowClotSample;
  }
}

class PeriodCycleDayInsight {
  const PeriodCycleDayInsight({
    required this.cycleDay,
    required this.dailyLoggedDays,
    required this.dailyEnergy,
    required this.dailySleep,
    required this.dailyPain,
    required this.symptomDays,
    required this.flowDays,
    required this.clotDays,
    required this.productInsights,
    required this.workoutSessions,
    required this.workoutEnergy,
    required this.workoutSleep,
    required this.averageWorkoutMinutes,
  });

  final int cycleDay;
  final int dailyLoggedDays;
  final PeriodMetricSummary? dailyEnergy;
  final PeriodMetricSummary? dailySleep;
  final PeriodMetricSummary? dailyPain;
  final Map<String, int> symptomDays;
  final Map<PeriodFlow, int> flowDays;
  final Map<PeriodClotLevel, int> clotDays;
  final Map<String, PeriodProductInsight> productInsights;
  final int workoutSessions;
  final PeriodMetricSummary? workoutEnergy;
  final PeriodMetricSummary? workoutSleep;
  final PeriodMetricSummary? averageWorkoutMinutes;

  bool get hasData =>
      dailyLoggedDays > 0 ||
      dailyPain != null ||
      symptomDays.isNotEmpty ||
      flowDays.isNotEmpty ||
      clotDays.isNotEmpty ||
      productInsights.isNotEmpty ||
      workoutSessions > 0;

  bool get hasLowSample =>
      (dailyLoggedDays > 0 && dailyLoggedDays < PeriodInsights.minimumSampleCount) ||
      (workoutSessions > 0 && workoutSessions < PeriodInsights.minimumSampleCount) ||
      [dailyEnergy, dailySleep, dailyPain, workoutEnergy, workoutSleep, averageWorkoutMinutes]
          .whereType<PeriodMetricSummary>()
          .any((metric) => metric.observations < PeriodInsights.minimumSampleCount) ||
      symptomDays.values.any((count) => count < PeriodInsights.minimumSampleCount) ||
      hasLowFlowClotSample ||
      productInsights.values.any((product) => product.hasLowSample);

  bool get hasLowFlowClotSample =>
      flowDays.values.any((count) => count < PeriodInsights.minimumSampleCount) ||
      clotDays.values.any((count) => count < PeriodInsights.minimumSampleCount);
}

class PeriodInsights {
  PeriodInsights._({
    required this.phases,
    required this.cycleDays,
    required this.unassignedDailyDays,
    required this.unassignedWorkoutSessions,
    required this.unassignedCycleDayDailyDays,
    required this.unassignedCycleDayWorkoutSessions,
    required this.unassignedProductEvents,
    required this.unassignedCycleDayProductEvents,
    required this.cycleComparisons,
    required this.trainingReadiness,
  });

  static const minimumSampleCount = 3;

  final Map<PeriodPhase, PeriodPhaseInsight> phases;
  final Map<int, PeriodCycleDayInsight> cycleDays;
  final int unassignedDailyDays;
  final int unassignedWorkoutSessions;
  final int unassignedCycleDayDailyDays;
  final int unassignedCycleDayWorkoutSessions;
  final int unassignedProductEvents;
  final int unassignedCycleDayProductEvents;
  final List<PeriodCycleComparison> cycleComparisons;
  final PeriodMetricSummary? trainingReadiness;

  bool get hasAssignedData => phases.values.any((phase) => phase.hasData);
  bool get hasCycleDayData => cycleDays.values.any((day) => day.hasData);

  static PeriodInsights calculate({
    required Iterable<PeriodDayLog> logs,
    required Iterable<LoggedSession> sessions,
    required PeriodPhaseLookup phaseOn,
    PeriodCycleDayLookup? cycleDayOn,
    Iterable<PeriodEntry> periods = const [],
  }) {
    final accumulators = {for (final phase in PeriodPhase.values) phase: _PhaseAccumulator(phase)};
    final cycleDayAccumulators = <int, _CycleDayAccumulator>{};
    final seenProductEventIds = <String>{};
    final trainingReadinessByDate = <DateTime, int>{};
    final dailyByDate =
        <
          DateTime,
          ({
            int? energy,
            int? sleep,
            int? pain,
            Set<String> symptoms,
            PeriodFlow? flow,
            PeriodClotLevel? clot,
          })
        >{};
    var unassignedProductEvents = 0;
    var unassignedCycleDayProductEvents = 0;

    for (final log in logs) {
      if (log.source != PeriodDayLogSource.local) continue;
      for (final event in log.productEvents) {
        if (event.id.isNotEmpty && !seenProductEventIds.add(event.id)) continue;
        final eventDate = _dateOnly(event.at);
        final phase = phaseOn(eventDate);
        if (phase == null) {
          unassignedProductEvents++;
        } else {
          accumulators[phase]!.addProductEvent(event);
        }

        final cycleDay = cycleDayOn?.call(eventDate);
        if (cycleDay == null || cycleDay < 1) {
          unassignedCycleDayProductEvents++;
        } else {
          cycleDayAccumulators
              .putIfAbsent(cycleDay, () => _CycleDayAccumulator(cycleDay))
              .addProductEvent(event);
        }
      }

      final trainingReadiness = _rating(log.trainingReadiness);
      if (trainingReadiness != null) {
        trainingReadinessByDate.putIfAbsent(_dateOnly(log.date), () => trainingReadiness);
      }

      final energy = _rating(log.energy);
      final sleep = _rating(log.sleep);
      final pain = _pain(log.painLevel);
      final symptoms = log.symptoms.where((symptom) => symptom.trim().isNotEmpty).toSet();
      if (energy == null &&
          sleep == null &&
          pain == null &&
          symptoms.isEmpty &&
          log.flow == null &&
          log.clotLevel == null) {
        continue;
      }
      final date = _dateOnly(log.date);
      final existing = dailyByDate[date];
      dailyByDate[date] = (
        energy: existing?.energy ?? energy,
        sleep: existing?.sleep ?? sleep,
        pain: existing?.pain ?? pain,
        symptoms: {...?existing?.symptoms, ...symptoms},
        flow: existing?.flow ?? log.flow,
        clot: existing?.clot ?? log.clotLevel,
      );
    }

    final trainingReadiness = _MetricAccumulator();
    for (final rating in trainingReadinessByDate.values) {
      trainingReadiness.add(rating.toDouble());
    }

    var unassignedDailyDays = 0;
    var unassignedCycleDayDailyDays = 0;
    for (final entry in dailyByDate.entries) {
      final phase = phaseOn(entry.key);
      if (phase == null) {
        unassignedDailyDays++;
      } else {
        final accumulator = accumulators[phase]!;
        accumulator.dailyDates.add(entry.key);
        if (entry.value.energy case final energy?) accumulator.dailyEnergy.add(energy.toDouble());
        if (entry.value.sleep case final sleep?) accumulator.dailySleep.add(sleep.toDouble());
        if (entry.value.pain case final pain?) accumulator.dailyPain.add(pain.toDouble());
        accumulator.addSymptoms(entry.value.symptoms);
        accumulator.addFlowAndClots(entry.value.flow, entry.value.clot);
      }

      final cycleDay = cycleDayOn?.call(entry.key);
      if (cycleDay == null || cycleDay < 1) {
        unassignedCycleDayDailyDays++;
      } else {
        final accumulator = cycleDayAccumulators.putIfAbsent(cycleDay, () => _CycleDayAccumulator(cycleDay));
        accumulator.dailyDates.add(entry.key);
        if (entry.value.energy case final energy?) accumulator.dailyEnergy.add(energy.toDouble());
        if (entry.value.sleep case final sleep?) accumulator.dailySleep.add(sleep.toDouble());
        if (entry.value.pain case final pain?) accumulator.dailyPain.add(pain.toDouble());
        accumulator.addSymptoms(entry.value.symptoms);
        accumulator.addFlowAndClots(entry.value.flow, entry.value.clot);
      }
    }

    var unassignedWorkoutSessions = 0;
    var unassignedCycleDayWorkoutSessions = 0;
    for (final session in sessions) {
      final date = _dateOnly(session.day);
      final phase = phaseOn(date);
      if (phase == null) {
        unassignedWorkoutSessions++;
      } else {
        accumulators[phase]!.addWorkout(session);
      }

      final cycleDay = cycleDayOn?.call(date);
      if (cycleDay == null || cycleDay < 1) {
        unassignedCycleDayWorkoutSessions++;
      } else {
        cycleDayAccumulators.putIfAbsent(cycleDay, () => _CycleDayAccumulator(cycleDay)).addWorkout(session);
      }
    }

    final cycleStarts = periods.map((entry) => _dateOnly(entry.startDate)).toSet().toList()
      ..sort((a, b) => a.compareTo(b));
    final cycleComparisons = <PeriodCycleComparison>[];
    for (var index = 0; index + 1 < cycleStarts.length; index++) {
      final start = cycleStarts[index];
      final end = cycleStarts[index + 1];
      final accumulator = _CycleComparisonAccumulator(start);
      for (final entry in dailyByDate.entries) {
        if (entry.key.isBefore(start) || !entry.key.isBefore(end)) continue;
        final pain = entry.value.pain;
        final flow = entry.value.flow;
        if (pain == null && flow == null) continue;
        accumulator.add(pain, flow);
      }
      cycleComparisons.add(accumulator.toComparison());
    }

    return PeriodInsights._(
      phases: Map.unmodifiable({
        for (final entry in accumulators.entries) entry.key: entry.value.toInsight(),
      }),
      cycleDays: Map.unmodifiable({
        for (final entry in cycleDayAccumulators.entries) entry.key: entry.value.toInsight(),
      }),
      unassignedDailyDays: unassignedDailyDays,
      unassignedWorkoutSessions: unassignedWorkoutSessions,
      unassignedCycleDayDailyDays: unassignedCycleDayDailyDays,
      unassignedCycleDayWorkoutSessions: unassignedCycleDayWorkoutSessions,
      unassignedProductEvents: unassignedProductEvents,
      unassignedCycleDayProductEvents: unassignedCycleDayProductEvents,
      cycleComparisons: List.unmodifiable(cycleComparisons),
      trainingReadiness: trainingReadiness.summary,
    );
  }
}

class _PhaseAccumulator extends _InsightAccumulator {
  _PhaseAccumulator(this.phase);
  final PeriodPhase phase;

  PeriodPhaseInsight toInsight() => PeriodPhaseInsight(
    phase: phase,
    dailyLoggedDays: dailyDates.length,
    dailyEnergy: dailyEnergy.summary,
    dailySleep: dailySleep.summary,
    dailyPain: dailyPain.summary,
    symptomDays: Map.unmodifiable(symptomDays),
    flowDays: Map.unmodifiable(flowDays),
    clotDays: Map.unmodifiable(clotDays),
    productInsights: productSummaries,
    workoutSessions: workoutSessions,
    workoutEnergy: workoutEnergy.summary,
    workoutSleep: workoutSleep.summary,
    averageWorkoutMinutes: workoutMinutes.summary,
  );
}

class _CycleDayAccumulator extends _InsightAccumulator {
  _CycleDayAccumulator(this.cycleDay);
  final int cycleDay;

  PeriodCycleDayInsight toInsight() => PeriodCycleDayInsight(
    cycleDay: cycleDay,
    dailyLoggedDays: dailyDates.length,
    dailyEnergy: dailyEnergy.summary,
    dailySleep: dailySleep.summary,
    dailyPain: dailyPain.summary,
    symptomDays: Map.unmodifiable(symptomDays),
    flowDays: Map.unmodifiable(flowDays),
    clotDays: Map.unmodifiable(clotDays),
    productInsights: productSummaries,
    workoutSessions: workoutSessions,
    workoutEnergy: workoutEnergy.summary,
    workoutSleep: workoutSleep.summary,
    averageWorkoutMinutes: workoutMinutes.summary,
  );
}

class _InsightAccumulator {
  final Set<DateTime> dailyDates = {};
  final _MetricAccumulator dailyEnergy = _MetricAccumulator();
  final _MetricAccumulator dailySleep = _MetricAccumulator();
  final _MetricAccumulator dailyPain = _MetricAccumulator();
  final Map<String, int> symptomDays = {};
  final Map<PeriodFlow, int> flowDays = {};
  final Map<PeriodClotLevel, int> clotDays = {};
  final Map<String, _ProductAccumulator> productAccumulators = {};
  final _MetricAccumulator workoutEnergy = _MetricAccumulator();
  final _MetricAccumulator workoutSleep = _MetricAccumulator();
  final _MetricAccumulator workoutMinutes = _MetricAccumulator();
  int workoutSessions = 0;

  Map<String, PeriodProductInsight> get productSummaries =>
      Map.unmodifiable({for (final entry in productAccumulators.entries) entry.key: entry.value.toInsight()});

  void addProductEvent(PeriodProductEvent event) {
    final profileId = event.profileId?.trim();
    final profileName = event.profileName?.trim();
    final key = profileId != null && profileId.isNotEmpty
        ? profileId
        : '${event.product.name}:${profileName ?? ''}';
    productAccumulators
        .putIfAbsent(
          key,
          () => _ProductAccumulator(
            profileId: profileId?.isNotEmpty == true ? profileId : null,
            profileName: profileName?.isNotEmpty == true ? profileName : null,
            product: event.product,
          ),
        )
        .add(event);
  }

  void addWorkout(LoggedSession session) {
    workoutSessions++;
    if (_rating(session.energy) case final energy?) workoutEnergy.add(energy.toDouble());
    if (_rating(session.sleep) case final sleep?) workoutSleep.add(sleep.toDouble());
    if (session.durationSec > 0) workoutMinutes.add(session.durationSec / 60);
  }

  void addSymptoms(Iterable<String> symptoms) {
    for (final symptom in symptoms) {
      symptomDays.update(symptom, (count) => count + 1, ifAbsent: () => 1);
    }
  }

  void addFlowAndClots(PeriodFlow? flow, PeriodClotLevel? clot) {
    if (flow != null) flowDays.update(flow, (count) => count + 1, ifAbsent: () => 1);
    if (clot != null) clotDays.update(clot, (count) => count + 1, ifAbsent: () => 1);
  }
}

class _CycleComparisonAccumulator {
  _CycleComparisonAccumulator(this.startDate);

  final DateTime startDate;
  final _MetricAccumulator pain = _MetricAccumulator();
  final Map<PeriodFlow, int> flowDays = {};
  int loggedDays = 0;

  void add(int? painLevel, PeriodFlow? flow) {
    loggedDays++;
    if (painLevel != null) pain.add(painLevel.toDouble());
    if (flow != null) flowDays.update(flow, (count) => count + 1, ifAbsent: () => 1);
  }

  PeriodCycleComparison toComparison() => PeriodCycleComparison(
    startDate: startDate,
    loggedDays: loggedDays,
    pain: pain.summary,
    flowDays: Map.unmodifiable(flowDays),
  );
}

class _ProductAccumulator {
  _ProductAccumulator({required this.profileId, required this.profileName, required this.product});

  final String? profileId;
  final String? profileName;
  final PeriodProduct product;
  final Map<PeriodProductAction, int> eventCounts = {};
  final Map<int, int> fullnessAtChanges = {};
  int eventCount = 0;
  int changesWithoutFullness = 0;

  void add(PeriodProductEvent event) {
    eventCount++;
    eventCounts.update(event.action, (count) => count + 1, ifAbsent: () => 1);
    if (event.action != PeriodProductAction.changed) return;
    final fullness = event.fullnessPercent;
    if (fullness == null || fullness < 0 || fullness > 100) {
      changesWithoutFullness++;
      return;
    }
    fullnessAtChanges.update(fullness, (count) => count + 1, ifAbsent: () => 1);
  }

  PeriodProductInsight toInsight() => PeriodProductInsight(
    profileId: profileId,
    profileName: profileName,
    product: product,
    eventCount: eventCount,
    eventCounts: Map.unmodifiable(eventCounts),
    fullnessAtChanges: Map.unmodifiable(fullnessAtChanges),
    changesWithoutFullness: changesWithoutFullness,
  );
}

class _MetricAccumulator {
  double sum = 0;
  int count = 0;

  void add(double value) {
    sum += value;
    count++;
  }

  PeriodMetricSummary? get summary =>
      count == 0 ? null : PeriodMetricSummary(average: sum / count, observations: count);
}

int? _rating(int? value) => value != null && value >= 1 && value <= 5 ? value : null;

int? _pain(int? value) => value != null && value >= 0 && value <= 10 ? value : null;

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
