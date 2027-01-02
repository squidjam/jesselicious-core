import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../l10n/l10n.dart';
import '../models/mood.dart';
import '../models/period.dart';
import '../models/workout.dart';
import '../screens/coaching_evidence_sheet.dart';
import '../services/period_daily_comparison.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'charts.dart';
import 'glass.dart';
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
    final ratingValues = [for (final point in comparison.points) point.rating(_rating)];
    final trainingValues = [
      for (final point in comparison.points) point.trainingValue(trainingMetric, exerciseId: exerciseId),
    ];
    final matchedDays = [
      for (var index = 0; index < comparison.points.length; index++)
        if (ratingValues[index] != null && trainingValues[index] != null) comparison.points[index],
    ].length;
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
                          child: _selectorTrigger(
                            gc,
                            key: const ValueKey('period-daily-rating-select'),
                            label: t.periodInsightsDailyTitle,
                            value: _ratingLabel(_rating),
                            icon: PhosphorIconsRegular.heartbeat,
                            onTap: () => _pickSelector(
                              context,
                              title: t.periodInsightsDailyTitle,
                              current: _rating,
                              options: [
                                (PeriodDailyRatingMetric.energy, t.checkInEnergy),
                                (PeriodDailyRatingMetric.sleep, t.checkInSleep),
                                (PeriodDailyRatingMetric.pain, t.periodPainLevel),
                                (PeriodDailyRatingMetric.mood, t.moodTracking),
                                (PeriodDailyRatingMetric.stress, t.healthStress),
                                (PeriodDailyRatingMetric.productChanges, t.periodProductTrainingChanges),
                                (PeriodDailyRatingMetric.productFullness, t.periodProductTrainingFullness),
                              ],
                              onSelected: (value) => setState(() => _rating = value),
                            ),
                          ),
                        ),
                        if (hasExercise)
                          SizedBox(
                            width: width,
                            child: _selectorTrigger(
                              gc,
                              key: const ValueKey('period-daily-exercise-select'),
                              label: t.exerciseName,
                              value: comparison.exerciseOptions
                                  .firstWhere((option) => option.id == exerciseId)
                                  .name,
                              icon: PhosphorIconsRegular.barbell,
                              onTap: () => _pickSelector(
                                context,
                                title: t.exerciseName,
                                current: exerciseId!,
                                options: [
                                  for (final option in comparison.exerciseOptions) (option.id, option.name),
                                ],
                                onSelected: (value) => setState(() => _selectedExerciseId = value),
                              ),
                            ),
                          ),
                        SizedBox(
                          width: width,
                          child: _selectorTrigger(
                            gc,
                            key: const ValueKey('period-daily-training-select'),
                            label: t.periodInsightsWorkoutTitle,
                            value: _trainingLabel(trainingMetric),
                            icon: PhosphorIconsRegular.chartLineUp,
                            onTap: () => _pickSelector(
                              context,
                              title: t.periodInsightsWorkoutTitle,
                              current: trainingMetric,
                              options: [
                                (PeriodDailyTrainingMetric.trainingDays, t.trainingDays),
                                (PeriodDailyTrainingMetric.workingSets, t.allTimeSets),
                                (PeriodDailyTrainingMetric.minutes, t.duration),
                                if (exerciseId != null) ...[
                                  (PeriodDailyTrainingMetric.liftLoad, t.recapTickVolume),
                                  (PeriodDailyTrainingMetric.liftReps, t.trendReps),
                                ],
                              ],
                              onSelected: (value) => setState(() => _training = value),
                            ),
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
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('period-correlation-evidence'),
              onPressed: () => showCoachingEvidenceSheet(
                context,
                _isProductSignal ? 'period-products' : 'period-health',
                conclusion: _isProductSignal
                    ? t.periodProductTrainingEvidenceConclusion(matchedDays)
                    : t.periodCorrelationEvidenceConclusion(matchedDays),
              ),
              icon: const Icon(PhosphorIconsRegular.bookOpen, size: 13),
              label: Text(t.coachingEvidenceTitle),
              style: TextButton.styleFrom(
                foregroundColor: gc.textTertiary,
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _DailyComparisonTrack(
            key: const ValueKey('period-daily-comparison-chart'),
            ratingLabel: _ratingLabel(_rating),
            trainingLabel: _trainingLabel(trainingMetric),
            ratingValues: ratingValues,
            trainingValues: trainingValues,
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

  Widget _selectorTrigger(
    GymColors gc, {
    Key? key,
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: '$label: $value',
      child: Pressable(
        key: key,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: gc.bgRaised,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: gc.border),
            ),
            child: Row(
              children: [
                Icon(icon, size: 17, color: gc.textSecondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(label, style: AppTheme.f(9.5, color: gc.textTertiary, height: 1.1)),
                      const SizedBox(height: 3),
                      Text(
                        value,
                        style: AppTheme.f(12.5, weight: FontWeight.w700, color: gc.text),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(PhosphorIconsBold.caretDown, size: 12, color: gc.textTertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _pickSelector<T extends Object>(
    BuildContext context, {
    required String title,
    required T current,
    required List<(T, String)> options,
    required ValueChanged<T> onSelected,
  }) {
    showAppSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheet) {
        final gc = sheet.gc;
        return Container(
          padding: sheetPad(sheet),
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * .75),
          decoration: sheetDecoration(gc),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHandle(),
              const SizedBox(height: 16),
              SheetTitle(title),
              const SizedBox(height: 14),
              Flexible(
                child: OptionGroup([
                  for (final (option, label) in options)
                    OptionItem(
                      label,
                      selected: option == current,
                      onTap: () {
                        onSelected(option);
                        Navigator.of(sheet).pop();
                      },
                    ),
                ], scroll: options.length > 5),
              ),
            ],
          ),
        );
      },
    );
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
      Flexible(
        child: Text(label, style: AppTheme.f(10.5, color: color), softWrap: true),
      ),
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
    PeriodDailyRatingMetric.productChanges => t.periodProductTrainingChanges,
    PeriodDailyRatingMetric.productFullness => t.periodProductTrainingFullness,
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

  bool get _isProductSignal =>
      _rating == PeriodDailyRatingMetric.productChanges || _rating == PeriodDailyRatingMetric.productFullness;
}

class _DailyComparisonTrack extends StatelessWidget {
  const _DailyComparisonTrack({
    super.key,
    required this.ratingLabel,
    required this.trainingLabel,
    required this.ratingValues,
    required this.trainingValues,
  });

  final String ratingLabel;
  final String trainingLabel;
  final List<double?> ratingValues;
  final List<double?> trainingValues;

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
            child: ComparisonTrendChart(
              first: ratingValues,
              second: trainingValues,
              firstColor: context.gc.magenta,
              secondColor: context.gc.teal,
            ),
          ),
        ),
      ),
    );
  }
}
