import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import '../models/mood.dart';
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
    this.moods = const [],
  });

  final Iterable<PeriodDayLog> logs;
  final Iterable<MoodEntry> moods;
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
  String? _selectedExerciseId;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final comparison = PeriodDailyComparison.calculate(
      logs: widget.logs,
      sessions: widget.sessions,
      moods: widget.moods,
      phaseOn: widget.phaseOn,
      isPeriodDay: widget.isPeriodDay,
      today: widget.today,
      window: _window,
    );
    final exerciseId = comparison.exerciseOptions.any((option) => option.id == _selectedExerciseId)
        ? _selectedExerciseId!
        : comparison.exerciseOptions.firstOrNull?.id;
    final trainingMetric =
        exerciseId == null &&
            (_training == PeriodDailyTrainingMetric.liftLoad ||
                _training == PeriodDailyTrainingMetric.liftReps)
        ? PeriodDailyTrainingMetric.workingSets
        : _training;
    final ratingValues = [for (final point in comparison.points) point.rating(_rating)?.toDouble()];
    final trainingValues = [
      for (final point in comparison.points) point.trainingValue(trainingMetric, exerciseId: exerciseId),
    ];
    final ratingMaximum = _rating == PeriodDailyRatingMetric.pain ? 10.0 : 5.0;
    final trainingMaximum = _seriesMaximum(trainingValues);
    return SoftCard(
      key: const ValueKey('period-daily-comparison-card'),
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.periodInsightsTitle,
            style: AppTheme.f(15, weight: FontWeight.w700, color: gc.text),
          ),
          const SizedBox(height: 4),
          Text(t.periodInsightsDisclaimer, style: AppTheme.f(11, color: gc.textSecondary, height: 1.4)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: gc.bgRaised2, borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SegToggle(
                    [
                      for (final window in PeriodComparisonWindow.values)
                        SegOption(
                          _windowLabel(window),
                          _window == window,
                          () => setState(() => _window = window),
                        ),
                    ],
                    key: const ValueKey('period-daily-window-toggle'),
                    hPad: 16,
                  ),
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, box) {
                    final hasExercise = comparison.exerciseOptions.isNotEmpty;
                    final fieldCount = hasExercise ? 3 : 2;
                    final width = box.maxWidth < 560
                        ? box.maxWidth
                        : (box.maxWidth - 8 * (fieldCount - 1)) / fieldCount;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SizedBox(
                          width: width,
                          child: _selectField(
                            key: const ValueKey('period-daily-rating-select'),
                            label: t.periodInsightsDailyTitle,
                            value: _rating,
                            options: [
                              (PeriodDailyRatingMetric.energy, t.checkInEnergy),
                              (PeriodDailyRatingMetric.sleep, t.checkInSleep),
                              (PeriodDailyRatingMetric.pain, t.periodPainLevel),
                              (PeriodDailyRatingMetric.mood, t.moodTracking),
                              (PeriodDailyRatingMetric.stress, t.healthStress),
                            ],
                            onChanged: (value) => setState(() => _rating = value),
                          ),
                        ),
                        if (hasExercise)
                          SizedBox(
                            width: width,
                            child: _selectField(
                              key: const ValueKey('period-daily-exercise-select'),
                              label: t.exerciseName,
                              value: exerciseId!,
                              options: [
                                for (final option in comparison.exerciseOptions) (option.id, option.name),
                              ],
                              onChanged: (value) => setState(() => _selectedExerciseId = value),
                            ),
                          ),
                        SizedBox(
                          width: width,
                          child: _selectField(
                            key: const ValueKey('period-daily-training-select'),
                            label: t.periodInsightsWorkoutTitle,
                            value: trainingMetric,
                            options: [
                              (PeriodDailyTrainingMetric.trainingDays, t.trainingDays),
                              (PeriodDailyTrainingMetric.workingSets, t.allTimeSets),
                              (PeriodDailyTrainingMetric.minutes, t.duration),
                              if (exerciseId != null) ...[
                                (PeriodDailyTrainingMetric.liftLoad, t.recapTickVolume),
                                (PeriodDailyTrainingMetric.liftReps, t.trendReps),
                              ],
                            ],
                            onChanged: (value) => setState(() => _training = value),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            t.periodComparisonNormalizedHint,
            style: AppTheme.f(10.5, color: gc.textSecondary, height: 1.35),
          ),
          const SizedBox(height: 10),
          _DailyComparisonTrack(
            key: const ValueKey('period-daily-comparison-chart'),
            ratingLabel: _ratingLabel(_rating),
            trainingLabel: _trainingLabel(trainingMetric),
            ratingValues: ratingValues,
            trainingValues: trainingValues,
            ratingMaximum: ratingMaximum,
            trainingMaximum: trainingMaximum,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _chartLegend(gc.magenta, _ratingLabel(_rating)),
              _chartLegend(gc.teal, _trainingLabel(trainingMetric)),
            ],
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

  Widget _selectField<T extends Object>({
    Key? key,
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) {
    final gc = context.gc;
    return InputDecorator(
      key: key,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: gc.bgRaised,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: gc.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: gc.border),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          items: [
            for (final (item, itemLabel) in options) DropdownMenuItem<T>(value: item, child: Text(itemLabel)),
          ],
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      ),
    );
  }

  double _seriesMaximum(List<double?> values) {
    final present = values.whereType<double>();
    if (present.isEmpty) return 1;
    final max = present.reduce((a, b) => a > b ? a : b);
    return max > 0 ? max : 1;
  }

  Widget _chartLegend(Color color, String label) => Row(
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
    PeriodDailyRatingMetric.mood => t.moodTracking,
    PeriodDailyRatingMetric.stress => t.healthStress,
  };

  String _trainingLabel(PeriodDailyTrainingMetric metric) => switch (metric) {
    PeriodDailyTrainingMetric.trainingDays => t.trainingDays,
    PeriodDailyTrainingMetric.workingSets => t.allTimeSets,
    PeriodDailyTrainingMetric.minutes => t.duration,
    PeriodDailyTrainingMetric.liftLoad => t.recapTickVolume,
    PeriodDailyTrainingMetric.liftReps => t.trendReps,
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

class _DailyComparisonTrack extends StatelessWidget {
  const _DailyComparisonTrack({
    super.key,
    required this.ratingLabel,
    required this.trainingLabel,
    required this.ratingValues,
    required this.trainingValues,
    required this.ratingMaximum,
    required this.trainingMaximum,
  });

  final String ratingLabel;
  final String trainingLabel;
  final List<double?> ratingValues;
  final List<double?> trainingValues;
  final double ratingMaximum;
  final double trainingMaximum;

  @override
  Widget build(BuildContext context) {
    final ratingObservations = ratingValues.whereType<double>().length;
    final trainingObservations = trainingValues.whereType<double>().length;
    return Semantics(
      label: '$ratingLabel · $trainingLabel',
      value:
          '${t.periodInsightsObservationCount(ratingObservations)} · '
          '${t.periodInsightsObservationCount(trainingObservations)}',
      child: ExcludeSemantics(
        child: SizedBox(
          height: 132,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: CustomPaint(
              painter: _DailyComparisonPainter(
                ratingValues: ratingValues,
                trainingValues: trainingValues,
                ratingMaximum: ratingMaximum,
                trainingMaximum: trainingMaximum,
                ratingLine: context.gc.magenta,
                trainingLine: context.gc.teal,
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

class _DailyComparisonPainter extends CustomPainter {
  const _DailyComparisonPainter({
    required this.ratingValues,
    required this.trainingValues,
    required this.ratingMaximum,
    required this.trainingMaximum,
    required this.ratingLine,
    required this.trainingLine,
    required this.grid,
    required this.point,
  });

  final List<double?> ratingValues;
  final List<double?> trainingValues;
  final double ratingMaximum;
  final double trainingMaximum;
  final Color ratingLine;
  final Color trainingLine;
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
    if (ratingValues.isEmpty && trainingValues.isEmpty) return;
    void drawSeries(List<double?> values, double maximum, Color color) {
      final linePaint = Paint()
        ..color = color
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
        if (path == null) {
          path = Path()..moveTo(at.dx, at.dy);
        } else {
          path.lineTo(at.dx, at.dy);
        }
        canvas.drawCircle(at, 2, pointPaint);
      }
      if (path != null) canvas.drawPath(path, linePaint);
    }

    drawSeries(ratingValues, ratingMaximum, ratingLine);
    drawSeries(trainingValues, trainingMaximum, trainingLine);
  }

  @override
  bool shouldRepaint(covariant _DailyComparisonPainter oldDelegate) =>
      oldDelegate.ratingValues != ratingValues ||
      oldDelegate.trainingValues != trainingValues ||
      oldDelegate.ratingMaximum != ratingMaximum ||
      oldDelegate.trainingMaximum != trainingMaximum ||
      oldDelegate.ratingLine != ratingLine ||
      oldDelegate.trainingLine != trainingLine;
}
