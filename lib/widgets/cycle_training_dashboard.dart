import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../l10n/l10n.dart';
import '../models/period.dart';
import '../services/cycle_training_insights.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'ui_kit.dart';

class CycleTrainingDashboard extends StatefulWidget {
  const CycleTrainingDashboard({super.key, required this.insights});

  final CycleTrainingInsights insights;

  @override
  State<CycleTrainingDashboard> createState() => _CycleTrainingDashboardState();
}

class _CycleTrainingDashboardState extends State<CycleTrainingDashboard> {
  String? _selectedExerciseId;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final options = widget.insights.exerciseOptions;
    final exerciseId = options.any((option) => option.id == _selectedExerciseId)
        ? _selectedExerciseId!
        : options.firstOrNull?.id;
    final observations = exerciseId == null
        ? const <CycleLiftObservation>[]
        : widget.insights.observationsFor(exerciseId);
    final useReps = observations.isNotEmpty && observations.every((item) => item.load <= 0);
    final phaseObservations = {
      for (final phase in PeriodPhase.values)
        phase: observations.where((item) => item.phase == phase).toList(),
    };
    final phaseAverages = phaseObservations.values
        .map((items) => _phaseAverage(items, useReps))
        .whereType<double>()
        .toList();
    final phaseScale = phaseAverages.isEmpty ? 1.0 : phaseAverages.reduce((a, b) => a > b ? a : b);
    return Column(
      key: const ValueKey('cycle-training-dashboard'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t.periodInsightsWorkoutTitle,
          style: AppTheme.f(15, weight: FontWeight.w700, color: gc.text),
        ),
        const SizedBox(height: 4),
        Text(t.periodInsightsDisclaimer, style: AppTheme.f(11, color: gc.textSecondary, height: 1.4)),
        const SizedBox(height: 12),
        SoftCard(
          radius: 18,
          padding: const EdgeInsets.all(16),
          child: options.isEmpty
              ? Text(t.periodInsightsNoPhaseData, style: AppTheme.f(12, color: gc.textSecondary))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final (index, option) in options.indexed)
                          Semantics(
                            sortKey: OrdinalSortKey(index.toDouble()),
                            child: ChoiceChip(
                              key: ValueKey('cycle-training-exercise-${option.id}'),
                              label: Text(option.name),
                              selected: exerciseId == option.id,
                              onSelected: (_) => setState(() => _selectedExerciseId = option.id),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final phase in PeriodPhase.values)
                      _phaseRow(context, phase, phaseObservations[phase]!, useReps, phaseScale),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        SoftCard(
          radius: 18,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t.trainingDays,
                style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text),
              ),
              const SizedBox(height: 8),
              if (widget.insights.cycleWindows.isEmpty)
                Text(t.periodInsightsNoPhaseData, style: AppTheme.f(12, color: gc.textSecondary))
              else
                for (final window in widget.insights.cycleWindows) _cycleRow(context, window),
              const SizedBox(height: 8),
              Text(t.periodInsightsDisclaimer, style: AppTheme.f(10.5, color: gc.textTertiary, height: 1.35)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _phaseRow(
    BuildContext context,
    PeriodPhase phase,
    List<CycleLiftObservation> observations,
    bool useReps,
    double scale,
  ) {
    final gc = context.gc;
    final average = _phaseAverage(observations, useReps);
    final value = average == null
        ? t.periodInsightsNoPhaseData
        : useReps
        ? t.voiceReps(average.round())
        : fit.weightLabel(average);
    final phaseName = _phaseLabel(phase);
    return Semantics(
      label: average == null
          ? t.periodInsightsPhasePointEmpty(phaseName)
          : t.periodInsightsPhasePoint(phaseName, value, observations.length),
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      t.periodInsightsPhaseHeader(phaseName),
                      style: AppTheme.f(11.5, weight: FontWeight.w600, color: gc.text),
                    ),
                  ),
                  if (observations.isNotEmpty)
                    Text(
                      t.periodInsightsCount(observations.length),
                      style: AppTheme.f(10, color: gc.textSecondary),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              LinearProgressIndicator(
                key: ValueKey('cycle-training-phase-bar-${phase.name}'),
                value: average == null ? 0 : (average / scale).clamp(0, 1).toDouble(),
                minHeight: 8,
                borderRadius: BorderRadius.circular(5),
                backgroundColor: gc.bgRaised2,
                color: average == null ? gc.bgRaised2 : gc.lavender,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Spacer(),
                  Flexible(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: AppTheme.f(11.5, weight: FontWeight.w700, color: gc.text),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  double? _phaseAverage(List<CycleLiftObservation> observations, bool useReps) {
    if (observations.isEmpty) return null;
    return observations.fold<double>(0, (sum, item) => sum + (useReps ? item.reps : item.load)) /
        observations.length;
  }

  Widget _cycleRow(BuildContext context, CycleTrainingWindow window) {
    final gc = context.gc;
    final material = MaterialLocalizations.of(context);
    final range = window.nextStart == null
        ? material.formatShortDate(window.start)
        : '${material.formatShortDate(window.start)}–${material.formatShortDate(window.nextStart!)}';
    return Semantics(
      container: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              range,
              style: AppTheme.f(11.5, weight: FontWeight.w600, color: gc.text),
            ),
            const SizedBox(height: 3),
            Wrap(
              spacing: 10,
              runSpacing: 3,
              children: [
                Text(t.dayCount(window.trainingDays), style: AppTheme.f(11, color: gc.textSecondary)),
                Text(t.setCount(window.workingSets), style: AppTheme.f(11, color: gc.textSecondary)),
                Text(t.periodDays(window.cycleDays), style: AppTheme.f(10.5, color: gc.textSecondary)),
                if (window.inProgress)
                  Text(
                    t.periodCycleInProgress,
                    style: AppTheme.f(10.5, weight: FontWeight.w600, color: gc.teal),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _phaseLabel(PeriodPhase phase) => switch (phase) {
    PeriodPhase.menstrual => t.periodPhaseMenstrual,
    PeriodPhase.follicular => t.periodPhaseFollicular,
    PeriodPhase.ovulatory => t.periodPhaseOvulatory,
    PeriodPhase.luteal => t.periodPhaseLuteal,
  };
}
