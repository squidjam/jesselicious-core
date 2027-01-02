import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/period.dart';
import '../services/period_insights.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'ui_kit.dart';

enum _InsightAxis { phase, cycleDay }

enum _InsightMetric { dailyEnergy, dailySleep, dailyPain, workoutEnergy, workoutSleep, workoutDuration }

class PeriodInsightsChartCard extends StatefulWidget {
  const PeriodInsightsChartCard({super.key, required this.insights});

  final PeriodInsights insights;

  @override
  State<PeriodInsightsChartCard> createState() => _PeriodInsightsChartCardState();
}

class _PeriodInsightsChartCardState extends State<PeriodInsightsChartCard> {
  _InsightAxis _axis = _InsightAxis.phase;
  _InsightMetric _metric = _InsightMetric.dailyEnergy;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final summaries = _summaries();
    final observations = summaries.fold<int>(0, (total, summary) => total + summary.observations);
    return Material(
      type: MaterialType.transparency,
      child: SoftCard(
        key: const ValueKey('period-insights-chart-card'),
        radius: 18,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.periodInsightsTitle,
              style: AppTheme.f(15, weight: FontWeight.w700, color: gc.text),
            ),
            const SizedBox(height: 4),
            Text(t.periodInsightsSubtitle, style: AppTheme.f(11.5, color: gc.textSecondary, height: 1.35)),
            if (widget.insights.trainingReadiness case final readiness?) ...[
              const SizedBox(height: 12),
              Divider(height: 1, color: gc.border),
              const SizedBox(height: 12),
              Text(
                t.periodInsightsMetric(
                  t.periodTrainingReadiness,
                  decimalText(readiness.average.toStringAsFixed(1)),
                  readiness.observations,
                ),
                style: AppTheme.f(12, color: gc.text),
              ),
              if (readiness.observations < PeriodInsights.minimumSampleCount)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(t.periodInsightsSmallSample, style: AppTheme.f(11, color: gc.textTertiary)),
                ),
            ],
            const SizedBox(height: 12),
            Text(
              t.periodInsightsDailyTitle,
              style: AppTheme.f(11.5, weight: FontWeight.w600, color: gc.textSecondary),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 7,
              runSpacing: 6,
              children: [
                _metricChoice(_InsightMetric.dailyEnergy, t.checkInEnergy),
                _metricChoice(_InsightMetric.dailySleep, t.checkInSleep),
                _metricChoice(_InsightMetric.dailyPain, t.periodPainLevel),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              t.periodInsightsWorkoutTitle,
              style: AppTheme.f(11.5, weight: FontWeight.w600, color: gc.textSecondary),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 7,
              runSpacing: 6,
              children: [
                _metricChoice(_InsightMetric.workoutEnergy, t.checkInEnergy),
                _metricChoice(_InsightMetric.workoutSleep, t.checkInSleep),
                _metricChoice(_InsightMetric.workoutDuration, t.periodInsightsDuration),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              children: [
                _axisChoice(_InsightAxis.phase, t.periodInsightsByPhase),
                _axisChoice(_InsightAxis.cycleDay, t.periodInsightsByCycleDay),
              ],
            ),
            const SizedBox(height: 10),
            if (observations == 0)
              _notice(context, t.periodInsightsNoMetric)
            else if (_axis == _InsightAxis.phase)
              _phaseChart(context)
            else
              _cycleDayChart(context),
            if (_hasSymptoms) ...[
              const Divider(height: 22),
              Text(
                t.periodSymptoms,
                style: AppTheme.f(12, weight: FontWeight.w700, color: gc.text),
              ),
              const SizedBox(height: 8),
              if (_axis == _InsightAxis.phase) _phaseSymptoms(gc) else _cycleDaySymptoms(gc),
              if (_hasSmallSymptomSample)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(t.periodInsightsSmallSample, style: AppTheme.f(11, color: gc.textTertiary)),
                ),
            ],
            if (_hasFlowOrClots) ...[
              const Divider(height: 22),
              if (_axis == _InsightAxis.phase) _phaseFlowClots(gc) else _cycleDayFlowClots(gc),
              if (_hasSmallFlowClotSample)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(t.periodInsightsSmallSample, style: AppTheme.f(11, color: gc.textTertiary)),
                ),
            ],
            if (_hasProductInsights) ...[
              const Divider(height: 22),
              Text(
                t.periodProductInsightsTitle,
                style: AppTheme.f(12, weight: FontWeight.w700, color: gc.text),
              ),
              const SizedBox(height: 8),
              for (final group in _productGroups()) _productGroup(gc, group),
              if (_unassignedProductEvents > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _axis == _InsightAxis.phase
                        ? t.periodProductInsightsUnassignedPhase(_unassignedProductEvents)
                        : t.periodProductInsightsUnassignedCycleDay(_unassignedProductEvents),
                    style: AppTheme.f(10.5, color: gc.textTertiary, height: 1.35),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  t.periodProductInsightsDisclaimer,
                  style: AppTheme.f(10.5, color: gc.textTertiary, height: 1.4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  t.periodProductInsightsMpUnavailable,
                  style: AppTheme.f(10.5, color: gc.textTertiary, height: 1.4),
                ),
              ),
            ],
            if (widget.insights.cycleComparisons.isNotEmpty) ...[
              const Divider(height: 22),
              Text(
                t.periodCycleComparisonTitle,
                style: AppTheme.f(12, weight: FontWeight.w700, color: gc.text),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final comparison in widget.insights.cycleComparisons)
                      _cycleComparison(gc, comparison),
                  ],
                ),
              ),
            ],
            if (observations > 0) ...[
              const SizedBox(height: 8),
              Text(
                t.periodInsightsObservationCount(observations),
                style: AppTheme.f(11, weight: FontWeight.w600, color: gc.textSecondary),
              ),
              if (observations < PeriodInsights.minimumSampleCount)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(t.periodInsightsSmallSample, style: AppTheme.f(11, color: gc.textTertiary)),
                ),
            ],
            if (_hasUnassignedObservations)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  _axis == _InsightAxis.phase
                      ? t.periodInsightsUnassigned(
                          widget.insights.unassignedDailyDays,
                          widget.insights.unassignedWorkoutSessions,
                        )
                      : t.periodInsightsUnassignedCycleDay(
                          widget.insights.unassignedCycleDayDailyDays,
                          widget.insights.unassignedCycleDayWorkoutSessions,
                        ),
                  style: AppTheme.f(10.5, color: gc.textTertiary, height: 1.35),
                ),
              ),
            const Divider(height: 22),
            Text(t.periodInsightsDisclaimer, style: AppTheme.f(11, color: gc.textTertiary, height: 1.4)),
          ],
        ),
      ),
    );
  }

  List<PeriodMetricSummary> _summaries() {
    if (_axis == _InsightAxis.phase) {
      return widget.insights.phases.values.map(_phaseMetric).whereType<PeriodMetricSummary>().toList();
    }
    return widget.insights.cycleDays.values.map(_cycleDayMetric).whereType<PeriodMetricSummary>().toList();
  }

  PeriodMetricSummary? _phaseMetric(PeriodPhaseInsight insight) => switch (_metric) {
    _InsightMetric.dailyEnergy => insight.dailyEnergy,
    _InsightMetric.dailySleep => insight.dailySleep,
    _InsightMetric.dailyPain => insight.dailyPain,
    _InsightMetric.workoutEnergy => insight.workoutEnergy,
    _InsightMetric.workoutSleep => insight.workoutSleep,
    _InsightMetric.workoutDuration => insight.averageWorkoutMinutes,
  };

  PeriodMetricSummary? _cycleDayMetric(PeriodCycleDayInsight insight) => switch (_metric) {
    _InsightMetric.dailyEnergy => insight.dailyEnergy,
    _InsightMetric.dailySleep => insight.dailySleep,
    _InsightMetric.dailyPain => insight.dailyPain,
    _InsightMetric.workoutEnergy => insight.workoutEnergy,
    _InsightMetric.workoutSleep => insight.workoutSleep,
    _InsightMetric.workoutDuration => insight.averageWorkoutMinutes,
  };

  bool get _hasProductInsights => _productGroups().isNotEmpty || _unassignedProductEvents > 0;

  int get _unassignedProductEvents => _axis == _InsightAxis.phase
      ? widget.insights.unassignedProductEvents
      : widget.insights.unassignedCycleDayProductEvents;

  List<({String groupLabel, PeriodProductInsight insight})> _productGroups() {
    final groups = <({String groupLabel, PeriodProductInsight insight})>[];
    if (_axis == _InsightAxis.phase) {
      for (final phase in PeriodPhase.values) {
        for (final insight
            in widget.insights.phases[phase]?.productInsights.values ?? const <PeriodProductInsight>[]) {
          groups.add((groupLabel: t.periodInsightsPhaseHeader(_phaseLabel(phase)), insight: insight));
        }
      }
    } else {
      final cycleDays = widget.insights.cycleDays.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
      for (final entry in cycleDays) {
        for (final insight in entry.value.productInsights.values) {
          groups.add((groupLabel: t.periodInsightsCycleDayLabel(entry.key), insight: insight));
        }
      }
    }
    return groups;
  }

  Widget _productGroup(GymColors gc, ({String groupLabel, PeriodProductInsight insight}) group) {
    final insight = group.insight;
    final fullness = insight.fullnessAtChanges.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${group.groupLabel} · ${insight.profileName ?? _productLabel(insight.product)}',
            style: AppTheme.f(11, weight: FontWeight.w600, color: gc.textSecondary),
          ),
          Text(
            t.periodProductInsightsEventCount(insight.eventCount),
            style: AppTheme.f(10.5, color: gc.textTertiary),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final action in PeriodProductAction.values)
                if (insight.eventCounts[action] case final count? when count > 0)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('${_productActionLabel(action)} · ${t.periodInsightsCount(count)}'),
                  ),
            ],
          ),
          if (fullness.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                t.periodProductInsightsFullnessAtChange,
                style: AppTheme.f(10.5, weight: FontWeight.w600, color: gc.textSecondary),
              ),
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final entry in fullness)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('${entry.key}% · ${t.periodInsightsCount(entry.value)}'),
                  ),
              ],
            ),
            Text(
              t.periodInsightsObservationCount(insight.fullnessObservationCount),
              style: AppTheme.f(10, color: gc.textTertiary),
            ),
          ],
          if (insight.changesWithoutFullness > 0)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                t.periodProductInsightsMissingChanges(insight.changesWithoutFullness),
                style: AppTheme.f(10.5, color: gc.textTertiary),
              ),
            ),
          if (insight.hasLowSample)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(t.periodInsightsSmallSample, style: AppTheme.f(10.5, color: gc.textTertiary)),
            ),
        ],
      ),
    );
  }

  String _productLabel(PeriodProduct product) => switch (product) {
    PeriodProduct.pad => t.periodProductPad,
    PeriodProduct.tampon => t.periodProductTampon,
    PeriodProduct.cup => t.periodProductCup,
    PeriodProduct.disc => t.periodProductDisc,
    PeriodProduct.other => t.periodProductOther,
  };

  String _productActionLabel(PeriodProductAction action) => switch (action) {
    PeriodProductAction.checked => t.periodProductChecked,
    PeriodProductAction.changed => t.periodProductChanged,
    PeriodProductAction.stopped => t.periodProductTimerStopped,
  };

  Widget _cycleComparison(GymColors gc, PeriodCycleComparison comparison) => Container(
    width: 190,
    margin: const EdgeInsetsDirectional.only(end: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: gc.bgRaised2, borderRadius: BorderRadius.circular(12)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.periodCycleComparisonStart(
            MaterialLocalizations.of(context).formatShortDate(comparison.startDate),
          ),
          style: AppTheme.f(11, weight: FontWeight.w700, color: gc.text),
        ),
        const SizedBox(height: 4),
        Text(
          t.periodCycleComparisonLoggedDays(comparison.loggedDays),
          style: AppTheme.f(10, color: gc.textTertiary),
        ),
        if (comparison.pain case final pain?)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  '${t.periodPainLevel}: ${pain.average.toStringAsFixed(1)}/10 · '
                  '${t.periodInsightsObservationCount(pain.observations)}',
                  style: AppTheme.f(10.5, color: gc.textSecondary),
                ),
              ),
              const SizedBox(height: 4),
              Semantics(
                label: '${t.periodPainLevel}: ${pain.average.toStringAsFixed(1)}/10',
                value: t.periodInsightsObservationCount(pain.observations),
                child: ExcludeSemantics(
                  child: LinearProgressIndicator(
                    key: ValueKey('period-cycle-pain-chart-${comparison.startDate.millisecondsSinceEpoch}'),
                    value: (pain.average / 10).clamp(0, 1).toDouble(),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(4),
                    backgroundColor: gc.bgRaised,
                    color: gc.magenta,
                  ),
                ),
              ),
            ],
          ),
        if (comparison.flowDays.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              t.periodFlow,
              style: AppTheme.f(10.5, weight: FontWeight.w600, color: gc.textSecondary),
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            height: 68,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final flow in PeriodFlow.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Tooltip(
                        message:
                            '${_flowLabel(flow)} · ${t.periodInsightsCount(comparison.flowDays[flow] ?? 0)}',
                        excludeFromSemantics: true,
                        child: Semantics(
                          label: _flowLabel(flow),
                          value: t.periodInsightsCount(comparison.flowDays[flow] ?? 0),
                          child: Column(
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.bottomCenter,
                                  child: FractionallySizedBox(
                                    heightFactor: _flowShare(comparison.flowDays, flow),
                                    widthFactor: 1,
                                    child: DecoratedBox(
                                      key: ValueKey(
                                        'period-cycle-flow-chart-${comparison.startDate.millisecondsSinceEpoch}-${flow.name}',
                                      ),
                                      decoration: BoxDecoration(
                                        color: _flowTone(gc, flow),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _flowLabel(flow),
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                style: AppTheme.f(8.5, color: gc.textSecondary),
                              ),
                              Text(
                                '${comparison.flowDays[flow] ?? 0}',
                                style: AppTheme.f(8.5, color: gc.textTertiary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (comparison.pain == null && comparison.flowDays.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(t.periodInsightsNoMetric, style: AppTheme.f(10.5, color: gc.textTertiary)),
          ),
        if (comparison.hasLowSample)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(t.periodInsightsSmallSample, style: AppTheme.f(10.5, color: gc.textTertiary)),
          ),
      ],
    ),
  );

  double _flowShare(Map<PeriodFlow, int> counts, PeriodFlow flow) {
    final maximum = counts.values.fold<int>(0, (a, b) => a > b ? a : b);
    if (maximum == 0) return 0;
    return (counts[flow] ?? 0) / maximum;
  }

  Color _flowTone(GymColors gc, PeriodFlow flow) => switch (flow) {
    PeriodFlow.spotting => gc.lavender.withValues(alpha: .5),
    PeriodFlow.light => gc.lavender.withValues(alpha: .8),
    PeriodFlow.medium => gc.magenta.withValues(alpha: .75),
    PeriodFlow.heavy => gc.magenta,
  };

  Widget _metricChoice(_InsightMetric metric, String label) => ChoiceChip(
    key: ValueKey('period-insight-chart-metric-${metric.name}'),
    label: Text(label),
    selected: _metric == metric,
    onSelected: (_) => setState(() => _metric = metric),
  );

  Widget _axisChoice(_InsightAxis axis, String label) => ChoiceChip(
    key: ValueKey('period-insight-chart-axis-${axis.name}'),
    label: Text(label),
    selected: _axis == axis,
    onSelected: (_) => setState(() => _axis = axis),
  );

  Widget _phaseChart(BuildContext context) {
    final points = [for (final phase in PeriodPhase.values) (phase, widget.insights.phases[phase])];
    final summaries = points
        .map((point) => point.$2 == null ? null : _phaseMetric(point.$2!))
        .whereType<PeriodMetricSummary>()
        .toList();
    if (summaries.isEmpty) return _notice(context, t.periodInsightsNoPhaseData);
    final scale = _scale(summaries);
    final gc = context.gc;
    return Column(
      key: const ValueKey('period-insight-phase-chart'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (phase, insight) in points)
          _phaseRow(gc, phase, insight == null ? null : _phaseMetric(insight), scale),
      ],
    );
  }

  Widget _phaseRow(GymColors gc, PeriodPhase phase, PeriodMetricSummary? summary, double scale) {
    final phaseName = _phaseLabel(phase);
    final semanticLabel = summary == null
        ? t.periodInsightsPhasePointEmpty(phaseName)
        : t.periodInsightsPhasePoint(phaseName, _displayValue(summary.average), summary.observations);
    return Semantics(
      label: semanticLabel,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 84,
              child: Text(
                phaseName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.f(11, color: gc.textSecondary),
              ),
            ),
            Expanded(
              child: LinearProgressIndicator(
                value: ((summary?.average ?? 0) / scale).clamp(0, 1).toDouble(),
                minHeight: 8,
                borderRadius: BorderRadius.circular(5),
                backgroundColor: gc.bgRaised2,
                color: summary == null ? gc.bgRaised2 : gc.lavender,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: _metric == _InsightMetric.workoutDuration || _metric == _InsightMetric.dailyPain
                  ? 48
                  : 34,
              child: Text(
                summary == null ? '—' : _displayValue(summary.average),
                textAlign: TextAlign.end,
                style: AppTheme.f(10.5, weight: FontWeight.w700, color: gc.text),
              ),
            ),
            const SizedBox(width: 5),
            SizedBox(
              width: 30,
              child: Text(
                summary == null ? '' : t.periodInsightsCount(summary.observations),
                textAlign: TextAlign.end,
                style: AppTheme.f(9.5, color: gc.textTertiary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cycleDayChart(BuildContext context) {
    final points = widget.insights.cycleDays.values.toList()
      ..sort((a, b) => a.cycleDay.compareTo(b.cycleDay));
    final populated = points.map(_cycleDayMetric).whereType<PeriodMetricSummary>().toList();
    if (populated.isEmpty) return _notice(context, t.periodInsightsNoCycleDays);
    final scale = _scale(populated);
    final gc = context.gc;
    return Column(
      key: const ValueKey('period-insight-cycle-day-chart'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [for (final point in points) ?_cycleDayBar(point, gc, scale)],
          ),
        ),
      ],
    );
  }

  Widget? _cycleDayBar(PeriodCycleDayInsight point, GymColors gc, double scale) {
    final summary = _cycleDayMetric(point);
    if (summary == null) return null;
    return Semantics(
      label: t.periodInsightsCycleDayPoint(
        point.cycleDay,
        _displayValue(summary.average),
        summary.observations,
      ),
      child: SizedBox(
        width: 50,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _displayValue(summary.average),
              style: AppTheme.f(9.5, weight: FontWeight.w700, color: gc.text),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 60,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: 18,
                  height: 60 * (summary.average / scale).clamp(0, 1).toDouble(),
                  decoration: BoxDecoration(color: gc.lavender, borderRadius: BorderRadius.circular(5)),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              t.periodInsightsCycleDayLabel(point.cycleDay),
              style: AppTheme.f(9.5, color: gc.textSecondary),
            ),
            Text(t.periodInsightsCount(summary.observations), style: AppTheme.f(9, color: gc.textTertiary)),
          ],
        ),
      ),
    );
  }

  bool get _hasSymptoms =>
      widget.insights.phases.values.any((insight) => insight.symptomDays.isNotEmpty) ||
      widget.insights.cycleDays.values.any((insight) => insight.symptomDays.isNotEmpty);

  bool get _hasSmallSymptomSample => [
    ...widget.insights.phases.values.expand((insight) => insight.symptomDays.values),
    ...widget.insights.cycleDays.values.expand((insight) => insight.symptomDays.values),
  ].any((count) => count < PeriodInsights.minimumSampleCount);

  Widget _phaseSymptoms(GymColors gc) => Column(
    key: const ValueKey('period-insight-phase-symptoms'),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final phase in PeriodPhase.values)
        if (widget.insights.phases[phase] case final insight? when insight.symptomDays.isNotEmpty)
          _symptomGroup(gc, _phaseLabel(phase), insight.symptomDays),
    ],
  );

  Widget _cycleDaySymptoms(GymColors gc) {
    final points =
        widget.insights.cycleDays.values.where((insight) => insight.symptomDays.isNotEmpty).toList()
          ..sort((a, b) => a.cycleDay.compareTo(b.cycleDay));
    return SingleChildScrollView(
      key: const ValueKey('period-insight-cycle-day-symptoms'),
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final point in points)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SizedBox(
                width: 144,
                child: _symptomGroup(gc, t.periodInsightsCycleDayLabel(point.cycleDay), point.symptomDays),
              ),
            ),
        ],
      ),
    );
  }

  Widget _symptomGroup(GymColors gc, String label, Map<String, int> symptoms) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: gc.bgRaised2, borderRadius: BorderRadius.circular(12)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.f(11, weight: FontWeight.w700, color: gc.textSecondary),
        ),
        const SizedBox(height: 4),
        for (final entry in _sortedSymptoms(symptoms))
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_symptomLabel(entry.key)} · ${t.periodInsightsCount(entry.value)}',
                    style: AppTheme.f(11, color: gc.text),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 76,
                  child: LinearProgressIndicator(
                    key: ValueKey('period-symptom-bar-${entry.key}-$label'),
                    value: _countShare(symptoms, entry.value),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(4),
                    backgroundColor: gc.bgRaised,
                    color: gc.magenta,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  bool get _hasFlowOrClots =>
      widget.insights.phases.values.any(
        (insight) => insight.flowDays.isNotEmpty || insight.clotDays.isNotEmpty,
      ) ||
      widget.insights.cycleDays.values.any(
        (insight) => insight.flowDays.isNotEmpty || insight.clotDays.isNotEmpty,
      );

  bool get _hasSmallFlowClotSample => _axis == _InsightAxis.phase
      ? widget.insights.phases.values.any((insight) => insight.hasLowFlowClotSample)
      : widget.insights.cycleDays.values.any((insight) => insight.hasLowFlowClotSample);

  bool get _hasUnassignedObservations => _axis == _InsightAxis.phase
      ? widget.insights.unassignedDailyDays > 0 || widget.insights.unassignedWorkoutSessions > 0
      : widget.insights.unassignedCycleDayDailyDays > 0 ||
            widget.insights.unassignedCycleDayWorkoutSessions > 0;

  Widget _phaseFlowClots(GymColors gc) => Column(
    key: const ValueKey('period-insight-phase-flow-clots'),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _categoricalDistribution<PeriodFlow>(
        gc,
        title: t.periodFlowIntensity,
        categories: PeriodFlow.values,
        categoryLabel: _flowLabel,
        groups: [
          for (final phase in PeriodPhase.values)
            (
              label: _phaseLabel(phase),
              counts: widget.insights.phases[phase]?.flowDays ?? const <PeriodFlow, int>{},
            ),
        ],
      ),
      _categoricalDistribution<PeriodClotLevel>(
        gc,
        title: t.periodClots,
        categories: PeriodClotLevel.values,
        categoryLabel: _clotLabel,
        groups: [
          for (final phase in PeriodPhase.values)
            (
              label: _phaseLabel(phase),
              counts: widget.insights.phases[phase]?.clotDays ?? const <PeriodClotLevel, int>{},
            ),
        ],
      ),
    ],
  );

  Widget _cycleDayFlowClots(GymColors gc) {
    final points = widget.insights.cycleDays.values.toList()
      ..sort((a, b) => a.cycleDay.compareTo(b.cycleDay));
    return Column(
      key: const ValueKey('period-insight-cycle-day-flow-clots'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _categoricalDistribution<PeriodFlow>(
          gc,
          title: t.periodFlowIntensity,
          categories: PeriodFlow.values,
          categoryLabel: _flowLabel,
          horizontal: true,
          groups: [
            for (final point in points)
              (label: t.periodInsightsCycleDayLabel(point.cycleDay), counts: point.flowDays),
          ],
        ),
        _categoricalDistribution<PeriodClotLevel>(
          gc,
          title: t.periodClots,
          categories: PeriodClotLevel.values,
          categoryLabel: _clotLabel,
          horizontal: true,
          groups: [
            for (final point in points)
              (label: t.periodInsightsCycleDayLabel(point.cycleDay), counts: point.clotDays),
          ],
        ),
      ],
    );
  }

  Widget _categoricalDistribution<T extends Enum>(
    GymColors gc, {
    required String title,
    required List<T> categories,
    required String Function(T category) categoryLabel,
    required List<({String label, Map<T, int> counts})> groups,
    bool horizontal = false,
  }) {
    final populated = groups.where((group) => group.counts.isNotEmpty).toList();
    if (populated.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.f(12, weight: FontWeight.w700, color: gc.text),
          ),
          if (horizontal)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final group in populated)
                    Padding(
                      padding: const EdgeInsets.only(top: 7, right: 8),
                      child: SizedBox(
                        width: 144,
                        child: _categoricalGroup(gc, group, categories, categoryLabel),
                      ),
                    ),
                ],
              ),
            )
          else
            for (final group in populated)
              Padding(
                padding: const EdgeInsets.only(top: 7),
                child: _categoricalGroup(gc, group, categories, categoryLabel),
              ),
        ],
      ),
    );
  }

  Widget _categoricalGroup<T extends Enum>(
    GymColors gc,
    ({String label, Map<T, int> counts}) group,
    List<T> categories,
    String Function(T category) categoryLabel,
  ) {
    final maximum = group.counts.values.fold<int>(0, (a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          group.label,
          style: AppTheme.f(11, weight: FontWeight.w600, color: gc.textSecondary),
        ),
        Text(
          t.periodInsightsObservationCount(group.counts.values.fold<int>(0, (total, count) => total + count)),
          style: AppTheme.f(10, color: gc.textTertiary),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 66,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final category in categories)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Tooltip(
                      message:
                          '${categoryLabel(category)} · ${t.periodInsightsCount(group.counts[category] ?? 0)}',
                      excludeFromSemantics: true,
                      child: Semantics(
                        label: categoryLabel(category),
                        value: t.periodInsightsCount(group.counts[category] ?? 0),
                        child: Column(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: AlignmentDirectional.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: maximum == 0 ? 0 : (group.counts[category] ?? 0) / maximum,
                                  widthFactor: 1,
                                  child: DecoratedBox(
                                    key: ValueKey(
                                      'period-category-bar-${category.runtimeType}-${category.name}-${group.label}',
                                    ),
                                    decoration: BoxDecoration(
                                      color: _categoryTone(gc, category),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              categoryLabel(category),
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              style: AppTheme.f(8.5, color: gc.textSecondary),
                            ),
                            Text(
                              '${group.counts[category] ?? 0}',
                              style: AppTheme.f(8.5, color: gc.textTertiary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  double _countShare(Map<String, int> counts, int count) {
    final maximum = counts.values.fold<int>(0, (a, b) => a > b ? a : b);
    return maximum == 0 ? 0 : count / maximum;
  }

  Color _categoryTone(GymColors gc, Enum category) => switch (category) {
    PeriodFlow.spotting => gc.lavender.withValues(alpha: .5),
    PeriodFlow.light => gc.lavender.withValues(alpha: .8),
    PeriodFlow.medium => gc.magenta.withValues(alpha: .75),
    PeriodFlow.heavy => gc.magenta,
    PeriodClotLevel.none => gc.lavender.withValues(alpha: .35),
    PeriodClotLevel.small => gc.lavender.withValues(alpha: .65),
    PeriodClotLevel.medium => gc.magenta.withValues(alpha: .75),
    PeriodClotLevel.large => gc.magenta,
    _ => gc.lavender,
  };

  List<MapEntry<String, int>> _sortedSymptoms(Map<String, int> symptoms) =>
      symptoms.entries.toList()..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });

  String _symptomLabel(String symptom) => switch (symptom) {
    'cramps' => t.periodSymptomCramps,
    'bloating' => t.periodSymptomBloating,
    'headache' => t.periodSymptomHeadache,
    'fatigue' => t.periodSymptomFatigue,
    'lowMood' => t.periodSymptomLowMood,
    'nausea' => t.periodSymptomNausea,
    'backPain' => t.periodSymptomBackPain,
    'breastTenderness' => t.periodSymptomBreastTenderness,
    'diarrhea' => t.periodSymptomDiarrhea,
    'cravings' => t.periodSymptomCravings,
    'insomnia' => t.periodSymptomInsomnia,
    'dizziness' => t.periodSymptomDizziness,
    _ => symptom,
  };

  String _flowLabel(PeriodFlow flow) => switch (flow) {
    PeriodFlow.spotting => t.periodFlowSpotting,
    PeriodFlow.light => t.periodFlowLight,
    PeriodFlow.medium => t.periodFlowMedium,
    PeriodFlow.heavy => t.periodFlowHeavy,
  };

  String _clotLabel(PeriodClotLevel clot) => switch (clot) {
    PeriodClotLevel.none => t.periodClotsNone,
    PeriodClotLevel.small => t.periodClotsSmall,
    PeriodClotLevel.medium => t.periodClotsMedium,
    PeriodClotLevel.large => t.periodClotsLarge,
  };

  double _scale(Iterable<PeriodMetricSummary> summaries) {
    if (_metric == _InsightMetric.dailyPain) return 10;
    if (_metric != _InsightMetric.workoutDuration) return 5;
    var maximum = 0.0;
    for (final summary in summaries) {
      maximum = math.max(maximum, summary.average);
    }
    return maximum > 0 ? maximum : 1;
  }

  String _displayValue(double value) => switch (_metric) {
    _InsightMetric.dailyPain => '${value.toStringAsFixed(1)}/10',
    _InsightMetric.workoutDuration => '${value.toStringAsFixed(1)} min',
    _ => value.toStringAsFixed(1),
  };

  String _phaseLabel(PeriodPhase phase) => switch (phase) {
    PeriodPhase.menstrual => t.periodPhaseMenstrual,
    PeriodPhase.follicular => t.periodPhaseFollicular,
    PeriodPhase.ovulatory => t.periodPhaseOvulatory,
    PeriodPhase.luteal => t.periodPhaseLuteal,
  };

  Widget _notice(BuildContext context, String message) => Container(
    key: const ValueKey('period-insights-chart-notice'),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: context.gc.bgRaised2, borderRadius: BorderRadius.circular(12)),
    child: Text(message, style: AppTheme.f(12, color: context.gc.textSecondary, height: 1.35)),
  );
}
