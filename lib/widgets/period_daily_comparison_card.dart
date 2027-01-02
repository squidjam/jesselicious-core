import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../l10n/l10n.dart';
import '../models/period.dart';
import '../models/workout.dart';
import '../services/period_daily_comparison.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'ui_kit.dart';

class PeriodDailyComparisonCard extends StatefulWidget {
  const PeriodDailyComparisonCard({
    super.key,
    required this.logs,
    required this.sessions,
    required this.phaseOn,
    required this.isPeriodDay,
    required this.today,
  });

  final Iterable<PeriodDayLog> logs;
  final Iterable<LoggedSession> sessions;
  final PeriodPhase? Function(DateTime date) phaseOn;
  final bool Function(DateTime date) isPeriodDay;
  final DateTime today;

  @override
  State<PeriodDailyComparisonCard> createState() => _PeriodDailyComparisonCardState();
}

class _PeriodDailyComparisonCardState extends State<PeriodDailyComparisonCard> {
  PeriodComparisonWindow _window = PeriodComparisonWindow.days30;
  PeriodDailyRatingMetric _rating = PeriodDailyRatingMetric.energy;
  PeriodDailyTrainingMetric _training = PeriodDailyTrainingMetric.workingSets;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final comparison = PeriodDailyComparison.calculate(
      logs: widget.logs,
      sessions: widget.sessions,
      phaseOn: widget.phaseOn,
      isPeriodDay: widget.isPeriodDay,
      today: widget.today,
      window: _window,
    );
    final ratingValues = [for (final point in comparison.points) point.rating(_rating)?.toDouble()];
    final trainingValues = [for (final point in comparison.points) point.trainingValue(_training)];
    return SoftCard(
      key: const ValueKey('period-daily-comparison-card'),
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.periodInsightsDailyTitle,
            style: AppTheme.f(15, weight: FontWeight.w700, color: gc.text),
          ),
          const SizedBox(height: 4),
          Text(t.periodInsightsDisclaimer, style: AppTheme.f(11, color: gc.textSecondary, height: 1.4)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            children: [
              for (final (index, window) in PeriodComparisonWindow.values.indexed)
                Semantics(
                  sortKey: OrdinalSortKey(index.toDouble()),
                  child: ChoiceChip(
                    key: ValueKey('period-daily-window-${window.name}'),
                    label: Text(_windowLabel(window)),
                    selected: _window == window,
                    onSelected: (_) => setState(() => _window = window),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            children: [
              _ratingChoice(PeriodDailyRatingMetric.energy, t.checkInEnergy),
              _ratingChoice(PeriodDailyRatingMetric.sleep, t.checkInSleep),
              _ratingChoice(PeriodDailyRatingMetric.pain, t.periodPainLevel),
            ],
          ),
          const SizedBox(height: 6),
          _DailyTrack(
            key: const ValueKey('period-daily-rating-chart'),
            label: _ratingLabel(_rating),
            values: ratingValues,
            maximum: _rating == PeriodDailyRatingMetric.pain ? 10 : 5,
            color: gc.magenta,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            children: [
              _trainingChoice(PeriodDailyTrainingMetric.trainingDays, t.trainingDays),
              _trainingChoice(PeriodDailyTrainingMetric.workingSets, t.allTimeSets),
              _trainingChoice(PeriodDailyTrainingMetric.minutes, t.duration),
            ],
          ),
          const SizedBox(height: 6),
          _DailyTrack(
            key: const ValueKey('period-daily-training-chart'),
            label: _trainingLabel(_training),
            values: trainingValues,
            maximum: _seriesMaximum(trainingValues),
            color: gc.teal,
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            key: const ValueKey('period-daily-cycle-marker-chart'),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final point in comparison.points)
                  Tooltip(
                    message: MaterialLocalizations.of(context).formatShortDate(point.date),
                    excludeFromSemantics: true,
                    child: Semantics(
                      label: MaterialLocalizations.of(context).formatShortDate(point.date),
                      value: _markerValue(point),
                      child: Container(
                        key: ValueKey('period-daily-marker-${_dateKey(point.date)}'),
                        width: comparison.points.length > 90 ? 5 : 8,
                        height: point.hasRecordedBleeding
                            ? 12
                            : point.estimatedPhase == null
                            ? 3
                            : 8,
                        margin: const EdgeInsetsDirectional.only(end: 1),
                        decoration: BoxDecoration(
                          color: point.hasRecordedBleeding
                              ? gc.magenta
                              : point.estimatedPhase == null
                              ? gc.bgRaised2
                              : gc.lavender.withValues(alpha: .5),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ratingChoice(PeriodDailyRatingMetric metric, String label) => Semantics(
    sortKey: OrdinalSortKey(metric.index.toDouble()),
    child: ChoiceChip(
      key: ValueKey('period-daily-rating-${metric.name}'),
      label: Text(label),
      selected: _rating == metric,
      onSelected: (_) => setState(() => _rating = metric),
    ),
  );

  Widget _trainingChoice(PeriodDailyTrainingMetric metric, String label) => Semantics(
    sortKey: OrdinalSortKey(metric.index.toDouble()),
    child: ChoiceChip(
      key: ValueKey('period-daily-training-${metric.name}'),
      label: Text(label),
      selected: _training == metric,
      onSelected: (_) => setState(() => _training = metric),
    ),
  );

  double _seriesMaximum(List<double?> values) {
    final present = values.whereType<double>();
    if (present.isEmpty) return 1;
    final max = present.reduce((a, b) => a > b ? a : b);
    return max > 0 ? max : 1;
  }

  String _windowLabel(PeriodComparisonWindow window) => switch (window) {
    PeriodComparisonWindow.days7 => t.days7,
    PeriodComparisonWindow.days30 => t.days30,
    PeriodComparisonWindow.days90 => t.days90,
    PeriodComparisonWindow.months6 => t.periodMonths6,
  };

  String _ratingLabel(PeriodDailyRatingMetric metric) => switch (metric) {
    PeriodDailyRatingMetric.energy => t.checkInEnergy,
    PeriodDailyRatingMetric.sleep => t.checkInSleep,
    PeriodDailyRatingMetric.pain => t.periodPainLevel,
  };

  String _trainingLabel(PeriodDailyTrainingMetric metric) => switch (metric) {
    PeriodDailyTrainingMetric.trainingDays => t.trainingDays,
    PeriodDailyTrainingMetric.workingSets => t.allTimeSets,
    PeriodDailyTrainingMetric.minutes => t.duration,
    PeriodDailyTrainingMetric.liftLoad || PeriodDailyTrainingMetric.liftReps => t.trainingDays,
  };

  String _markerValue(PeriodDailyComparisonPoint point) {
    if (point.hasRecordedBleeding) return t.periodFlow;
    return switch (point.estimatedPhase) {
      null => t.periodInsightsNoPhaseData,
      PeriodPhase.menstrual => t.periodPhaseMenstrual,
      PeriodPhase.follicular => t.periodPhaseFollicular,
      PeriodPhase.ovulatory => t.periodPhaseOvulatory,
      PeriodPhase.luteal => t.periodPhaseLuteal,
    };
  }

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

class _DailyTrack extends StatelessWidget {
  const _DailyTrack({
    super.key,
    required this.label,
    required this.values,
    required this.maximum,
    required this.color,
  });

  final String label;
  final List<double?> values;
  final double maximum;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final observations = values.whereType<double>().length;
    return Semantics(
      label: label,
      value: t.periodInsightsObservationCount(observations),
      child: ExcludeSemantics(
        child: SizedBox(
          height: 92,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: CustomPaint(
              painter: _DailyTrackPainter(
                values: values,
                maximum: maximum,
                line: color,
                grid: context.gc.border,
                point: context.gc.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyTrackPainter extends CustomPainter {
  const _DailyTrackPainter({
    required this.values,
    required this.maximum,
    required this.line,
    required this.grid,
    required this.point,
  });

  final List<double?> values;
  final double maximum;
  final Color line;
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
    if (values.isEmpty) return;
    final linePaint = Paint()
      ..color = line
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final pointPaint = Paint()..color = point;
    Offset position(int index, double value) => Offset(
      values.length == 1 ? 0 : size.width * index / (values.length - 1),
      size.height - (value / maximum).clamp(0.0, 1.0) * size.height,
    );
    Path? path;
    for (var i = 0; i < values.length; i++) {
      final value = values[i];
      if (value == null) {
        if (path != null) canvas.drawPath(path, linePaint);
        path = null;
        continue;
      }
      final at = position(i, value);
      path ??= Path()..moveTo(at.dx, at.dy);
      if (path.getBounds().isEmpty || at.dx != path.getBounds().right || at.dy != path.getBounds().bottom) {
        path.lineTo(at.dx, at.dy);
      }
      canvas.drawCircle(at, 2, pointPaint);
    }
    if (path != null) canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _DailyTrackPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.maximum != maximum || oldDelegate.line != line;
}
