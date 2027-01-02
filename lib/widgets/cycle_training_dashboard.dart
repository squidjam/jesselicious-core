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
                _CycleTrainingHistoryChart(windows: widget.insights.cycleWindows),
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

  String _phaseLabel(PeriodPhase phase) => switch (phase) {
    PeriodPhase.menstrual => t.periodPhaseMenstrual,
    PeriodPhase.follicular => t.periodPhaseFollicular,
    PeriodPhase.ovulatory => t.periodPhaseOvulatory,
    PeriodPhase.luteal => t.periodPhaseLuteal,
  };
}

class _CycleTrainingHistoryChart extends StatelessWidget {
  const _CycleTrainingHistoryChart({required this.windows});

  final List<CycleTrainingWindow> windows;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final material = MaterialLocalizations.of(context);
    final latest = windows.last;
    return Column(
      key: const ValueKey('cycle-training-history-chart'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 142,
          child: CustomPaint(
            painter: _CycleTrainingHistoryPainter(
              windows: windows,
              days: gc.teal,
              sets: gc.lavender,
              grid: gc.border,
              point: gc.text,
            ),
            child: Row(
              children: [
                for (final window in windows)
                  Expanded(
                    child: Tooltip(
                      message:
                          '${material.formatShortDate(window.start)}: '
                          '${t.dayCount(window.trainingDays)} · '
                          '${t.setCount(window.workingSets)}',
                      excludeFromSemantics: true,
                      child: Semantics(
                        label:
                            '${material.formatShortDate(window.start)}: '
                            '${t.dayCount(window.trainingDays)}, '
                            '${t.setCount(window.workingSets)}',
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            for (final window in windows)
              Expanded(
                child: Text(
                  material.formatShortDate(window.start),
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: AppTheme.f(8.5, color: gc.textTertiary),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [_legend(gc.teal, t.trainingDays), _legend(gc.lavender, t.allTimeSets)],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _latestStat(t.trainingDays, t.dayCount(latest.trainingDays), gc.teal),
            _latestStat(t.allTimeSets, '${latest.workingSets}', gc.lavender),
            if (latest.inProgress)
              Text(
                t.periodCycleInProgress,
                style: AppTheme.f(10.5, weight: FontWeight.w600, color: gc.teal),
              ),
          ],
        ),
      ],
    );
  }

  Widget _legend(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 18,
        height: 3,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
      ),
      const SizedBox(width: 6),
      Text(label, style: AppTheme.f(10.5, color: color)),
    ],
  );

  Widget _latestStat(String label, String value, Color color) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: AppTheme.f(13.5, weight: FontWeight.w800, color: color),
      ),
      Text(label, style: AppTheme.f(10, color: color.withValues(alpha: .75))),
    ],
  );
}

class _CycleTrainingHistoryPainter extends CustomPainter {
  const _CycleTrainingHistoryPainter({
    required this.windows,
    required this.days,
    required this.sets,
    required this.grid,
    required this.point,
  });

  final List<CycleTrainingWindow> windows;
  final Color days;
  final Color sets;
  final Color grid;
  final Color point;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid.withValues(alpha: .45)
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = size.height * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    if (windows.isEmpty) return;
    final maxDays = windows.map((window) => window.trainingDays).reduce((a, b) => a > b ? a : b);
    final maxSets = windows.map((window) => window.workingSets).reduce((a, b) => a > b ? a : b);

    void drawSeries(double Function(CycleTrainingWindow window) value, int maximum, Color color) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;
      final pointPaint = Paint()..color = point;
      final path = Path();
      for (var i = 0; i < windows.length; i++) {
        final x = windows.length == 1 ? 0.0 : size.width * i / (windows.length - 1);
        final y = size.height - value(windows[i]) / (maximum == 0 ? 1 : maximum) * size.height;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
        canvas.drawCircle(Offset(x, y), i == windows.length - 1 ? 3.5 : 2.5, pointPaint);
      }
      canvas.drawPath(path, paint);
    }

    drawSeries((window) => window.trainingDays.toDouble(), maxDays, days);
    drawSeries((window) => window.workingSets.toDouble(), maxSets, sets);
  }

  @override
  bool shouldRepaint(covariant _CycleTrainingHistoryPainter oldDelegate) =>
      oldDelegate.windows != windows || oldDelegate.days != days || oldDelegate.sets != sets;
}
