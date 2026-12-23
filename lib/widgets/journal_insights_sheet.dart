import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../models/mood.dart';
import '../models/note.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'note_kit.dart';
import 'ui_kit.dart';

class JournalInsightsSheet extends StatelessWidget {
  const JournalInsightsSheet({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final day = fit.journalDayContext(date);
    final insights = fit.journalPerformanceInsights(through: date);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Material(
        color: gc.bg,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.journal, style: AppTheme.f(19, weight: FontWeight.w800, color: gc.text)),
                          const SizedBox(height: 3),
                          Text(t.fullDate(day.date), style: AppTheme.f(12.5, weight: FontWeight.w500, color: gc.textSecondary)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: t.close,
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(PhosphorIconsRegular.x),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                  children: [
                    Text(t.trendFullView, style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text)),
                    const SizedBox(height: 10),
                    SoftCard(
                      child: Column(
                        children: [
                          _valueRow(gc, t.statWorkouts, '${day.workouts}'),
                          _valueRow(gc, t.statSets, '${day.sets}'),
                          _valueRow(gc, t.trendVolume, fit.volumeLabel(day.volumeKg)),
                        ],
                      ),
                    ),
                    if (day.notes.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(t.noteCount(day.notes.length), style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text)),
                      const SizedBox(height: 8),
                      for (final note in day.notes)
                        NoteCard(note: note, showExercise: true, showDate: false),
                    ],
                    const SizedBox(height: 18),
                    if (fit.moodTrackingEnabled) ...[
                      Text(t.moodTracking, style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text)),
                      const SizedBox(height: 8),
                      _moodCard(gc, day.mood),
                    ],
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => _openTracker(context, 'mood'),
                        icon: const Icon(PhosphorIconsRegular.smiley, size: 18),
                        label: Text(t.moodTracking),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (fit.periodTrackingEnabled) ...[
                      Text(t.periodTracking, style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text)),
                      const SizedBox(height: 8),
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (day.periodDay) Text(t.periodLogTitle, style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text)),
                            if (day.lastPeriodStart != null)
                              _valueRow(gc, t.periodLogTitle, t.shortDate(day.lastPeriodStart!)),
                            if (day.cycleDay != null)
                              _valueRow(gc, 'Cycle day', '${day.cycleDay}'),
                            if (day.lastPeriodStart == null) Text(t.periodEstimateDisclaimer, style: AppTheme.f(12, weight: FontWeight.w500, color: gc.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => _openTracker(context, 'period'),
                        icon: const Icon(PhosphorIconsRegular.calendarBlank, size: 18),
                        label: Text(t.periodTracking),
                      ),
                    ),
                    if (insights.moodComparisons.isNotEmpty || insights.periodSummary != null) ...[
                      const SizedBox(height: 16),
                      Text(t.trendFullView, style: AppTheme.f(14, weight: FontWeight.w700, color: gc.text)),
                    ],
                    for (final comparison in insights.moodComparisons) ...[
                      const SizedBox(height: 8),
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_dimensionLabel(comparison.dimension), style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text)),
                            const SizedBox(height: 10),
                            _comparisonRow(gc, '1–2', comparison.lower),
                            const SizedBox(height: 6),
                            _comparisonRow(gc, '4–5', comparison.higher),
                          ],
                        ),
                      ),
                    ],
                    if (insights.periodSummary case final summary?) ...[
                      const SizedBox(height: 8),
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.periodLogTitle, style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text)),
                            const SizedBox(height: 8),
                            _valueRow(gc, t.trendVolume, fit.volumeLabel(summary.volumeKg)),
                            _valueRow(gc, t.statDays, '${summary.days}'),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Text(t.timelineBodyHint, style: AppTheme.f(12, weight: FontWeight.w500, color: gc.textTertiary, height: 1.4)),
                    if (fit.periodTrackingEnabled) ...[
                      const SizedBox(height: 8),
                      Text(t.periodEstimateDisclaimer, style: AppTheme.f(12, weight: FontWeight.w500, color: gc.textTertiary, height: 1.4)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moodCard(GymColors gc, MoodEntry? mood) {
    if (mood == null) {
      return SoftCard(child: Text(t.moodCheckIn, style: AppTheme.f(13, weight: FontWeight.w500, color: gc.textSecondary)));
    }
    return SoftCard(
      child: Column(
        children: [
          _valueRow(gc, t.moodHowFeel, '${moodEmoji(mood.mood)} ${mood.mood}/5'),
          if (mood.energy != null) _valueRow(gc, 'Energy', '${mood.energy}/5'),
          if (mood.stress != null) _valueRow(gc, 'Stress', '${mood.stress}/5'),
          if (mood.sleep != null) _valueRow(gc, 'Sleep', '${mood.sleep}/5'),
          if (mood.pain != null) _valueRow(gc, 'Pain', '${mood.pain}/5'),
        ],
      ),
    );
  }

  Widget _valueRow(GymColors gc, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppTheme.f(12.5, weight: FontWeight.w500, color: gc.textSecondary))),
            Text(value, style: AppTheme.f(12.5, weight: FontWeight.w700, color: gc.text)),
          ],
        ),
      );

  Widget _comparisonRow(GymColors gc, String scoreRange, JournalDailyAverage average) =>
      _valueRow(gc, '$scoreRange · ${average.days} ${t.statDays}', fit.volumeLabel(average.volumeKg));

  String _dimensionLabel(JournalMoodDimension dimension) => switch (dimension) {
        JournalMoodDimension.mood => t.moodHowFeel,
        JournalMoodDimension.energy => 'Energy',
        JournalMoodDimension.stress => 'Stress',
        JournalMoodDimension.sleep => 'Sleep',
        JournalMoodDimension.pain => 'Pain',
      };

  void _openTracker(BuildContext context, String route) {
    Navigator.of(context).pop();
    fit.pushRoute(route);
  }
}
