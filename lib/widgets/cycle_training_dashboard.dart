import 'package:flutter/material.dart';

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
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final option in options)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 6),
                              child: ChoiceChip(
                                key: ValueKey('cycle-training-exercise-${option.id}'),
                                label: Text(option.name),
                                selected: exerciseId == option.id,
                                onSelected: (_) => setState(() => _selectedExerciseId = option.id),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final phase in PeriodPhase.values)
                      _phaseRow(
                        context,
                        phase,
                        observations.where((item) => item.phase == phase).toList(),
                        useReps,
                      ),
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
  ) {
    final gc = context.gc;
    final average = observations.isEmpty
        ? null
        : observations.fold<double>(0, (sum, item) => sum + (useReps ? item.reps : item.load)) /
              observations.length;
    final value = average == null
        ? t.periodInsightsNoPhaseData
        : useReps
        ? t.voiceReps(average.round())
        : fit.weightLabel(average);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              t.periodInsightsPhaseHeader(_phaseLabel(phase)),
              style: AppTheme.f(11.5, weight: FontWeight.w600, color: gc.text),
            ),
          ),
          Text(
            value,
            style: AppTheme.f(11.5, weight: FontWeight.w700, color: gc.text),
          ),
          const SizedBox(width: 8),
          if (observations.isNotEmpty)
            Text(t.periodInsightsCount(observations.length), style: AppTheme.f(10, color: gc.textTertiary)),
        ],
      ),
    );
  }

  Widget _cycleRow(BuildContext context, CycleTrainingWindow window) {
    final gc = context.gc;
    final range = window.nextStart == null
        ? MaterialLocalizations.of(context).formatShortDate(window.start)
        : '${MaterialLocalizations.of(context).formatShortDate(window.start)}–${MaterialLocalizations.of(context).formatShortDate(window.nextStart!)}';
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              range,
              style: AppTheme.f(11.5, weight: FontWeight.w600, color: gc.text),
            ),
          ),
          Text(
            '${window.trainingDays} · ${t.setCount(window.workingSets)}',
            style: AppTheme.f(11, color: gc.textSecondary),
          ),
          const SizedBox(width: 8),
          Text(
            t.periodDays(window.cycleDays),
            style: AppTheme.f(10.5, color: window.inProgress ? gc.teal : gc.textTertiary),
          ),
        ],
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
