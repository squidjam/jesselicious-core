import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/period.dart';
import '../screens/coaching_evidence_sheet.dart';
import '../services/period_insights.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'ui_kit.dart';

class PeriodInsightsCard extends StatelessWidget {
  const PeriodInsightsCard({super.key, required this.insights});

  final PeriodInsights insights;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final productEventCount = insights.phases.values.fold<int>(
      0,
      (total, insight) =>
          total + insight.productInsights.values.fold<int>(0, (count, product) => count + product.eventCount),
    );
    return SoftCard(
      key: const ValueKey('period-insights-card'),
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
          if (!insights.hasAssignedData && insights.trainingReadiness == null) ...[
            const SizedBox(height: 12),
            Text(t.periodInsightsNoData, style: AppTheme.f(12, color: gc.textSecondary, height: 1.35)),
          ],
          if (insights.trainingReadiness case final readiness?) ...[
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
          for (final phase in PeriodPhase.values)
            if (insights.phases[phase] case final insight? when insight.hasData) ...[
              const SizedBox(height: 14),
              Divider(height: 1, color: gc.border),
              const SizedBox(height: 12),
              Text(
                t.periodInsightsPhaseHeader(_phaseLabel(phase)),
                style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text),
              ),
              if (insight.dailyLoggedDays > 0) ...[
                const SizedBox(height: 8),
                Text(
                  t.periodInsightsDailyTitle,
                  style: AppTheme.f(11.5, weight: FontWeight.w600, color: gc.textSecondary),
                ),
                if (insight.dailyEnergy case final metric?) _metric(gc, t.checkInEnergy, metric),
                if (insight.dailySleep case final metric?) _metric(gc, t.checkInSleep, metric),
              ],
              if (insight.dailyPain != null || insight.symptomDays.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  t.periodDailyDetailsTitle,
                  style: AppTheme.f(11.5, weight: FontWeight.w600, color: gc.textSecondary),
                ),
                if (insight.dailyPain case final pain?)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      '${t.periodPainLevel}: ${pain.average.toStringAsFixed(1)}/10 · ${t.periodInsightsCount(pain.observations)}',
                      style: AppTheme.f(12, color: gc.text),
                    ),
                  ),
                if (insight.symptomDays.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    t.periodSymptoms,
                    style: AppTheme.f(11, weight: FontWeight.w600, color: gc.textSecondary),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final entry in _sortedSymptoms(insight.symptomDays))
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text('${_symptomLabel(entry.key)} · ${t.periodInsightsCount(entry.value)}'),
                        ),
                    ],
                  ),
                ],
              ],
              if (insight.workoutSessions > 0) ...[
                const SizedBox(height: 8),
                Text(
                  t.periodInsightsWorkoutTitle,
                  style: AppTheme.f(11.5, weight: FontWeight.w600, color: gc.textSecondary),
                ),
                Text(
                  t.periodInsightsSessions(insight.workoutSessions),
                  style: AppTheme.f(12, color: gc.text),
                ),
                if (insight.averageWorkoutMinutes case final duration?)
                  Text(
                    t.periodInsightsAverageDuration(
                      decimalText(duration.average.toStringAsFixed(1)),
                      duration.observations,
                    ),
                    style: AppTheme.f(12, color: gc.text),
                  ),
                if (insight.workoutEnergy case final metric?) _metric(gc, t.checkInEnergy, metric),
                if (insight.workoutSleep case final metric?) _metric(gc, t.checkInSleep, metric),
              ],
              if (insight.productInsights.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  t.periodProductInsightsTitle,
                  style: AppTheme.f(11.5, weight: FontWeight.w600, color: gc.textSecondary),
                ),
                for (final product in insight.productInsights.values) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      '${product.profileName ?? _productLabel(product.product)} · ${t.periodProductInsightsEventCount(product.eventCount)}',
                      style: AppTheme.f(12, color: gc.text),
                    ),
                  ),
                  Text(
                    '${t.periodProductTrainingChanges}: ${product.eventCounts[PeriodProductAction.changed] ?? 0}',
                    style: AppTheme.f(11, color: gc.textSecondary),
                  ),
                  if (_averageFullness(product) case final fullness?)
                    Text(
                      '${t.periodProductTrainingFullness}: ${t.periodProductFullness(fullness.round())}',
                      style: AppTheme.f(11, color: gc.textSecondary),
                    ),
                ],
              ],
              if (insight.hasLowSample) ...[
                const SizedBox(height: 5),
                Text(t.periodInsightsSmallSample, style: AppTheme.f(11, color: gc.textTertiary)),
              ],
            ],
          if (productEventCount > 0) ...[
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('period-insights-product-evidence'),
                onPressed: () => showCoachingEvidenceSheet(
                  context,
                  'period-products',
                  conclusion: t.periodProductTrainingEvidenceConclusion(productEventCount),
                ),
                icon: const Icon(Icons.menu_book_outlined, size: 13),
                label: Text(t.coachingEvidenceTitle),
                style: TextButton.styleFrom(
                  foregroundColor: gc.textTertiary,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ],
          if (insights.unassignedDailyDays > 0 || insights.unassignedWorkoutSessions > 0) ...[
            const SizedBox(height: 12),
            Text(
              t.periodInsightsUnassigned(insights.unassignedDailyDays, insights.unassignedWorkoutSessions),
              style: AppTheme.f(11.5, color: gc.textTertiary, height: 1.35),
            ),
          ],
          const SizedBox(height: 12),
          Text(t.periodInsightsDisclaimer, style: AppTheme.f(11, color: gc.textTertiary, height: 1.4)),
        ],
      ),
    );
  }

  Widget _metric(GymColors gc, String label, PeriodMetricSummary metric) => Padding(
    padding: const EdgeInsets.only(top: 3),
    child: Text(
      t.periodInsightsMetric(label, decimalText(metric.average.toStringAsFixed(1)), metric.observations),
      style: AppTheme.f(12, color: gc.text),
    ),
  );

  String _phaseLabel(PeriodPhase phase) => switch (phase) {
    PeriodPhase.menstrual => t.periodPhaseMenstrual,
    PeriodPhase.follicular => t.periodPhaseFollicular,
    PeriodPhase.ovulatory => t.periodPhaseOvulatory,
    PeriodPhase.luteal => t.periodPhaseLuteal,
  };

  double? _averageFullness(PeriodProductInsight product) {
    final count = product.fullnessObservationCount;
    if (count == 0) return null;
    return product.fullnessAtChanges.entries.fold<int>(0, (total, entry) => total + entry.key * entry.value) /
        count;
  }

  String _productLabel(PeriodProduct product) => switch (product) {
    PeriodProduct.pad => t.periodProductPad,
    PeriodProduct.tampon => t.periodProductTampon,
    PeriodProduct.cup => t.periodProductCup,
    PeriodProduct.disc => t.periodProductDisc,
    PeriodProduct.other => t.periodProductOther,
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
}
