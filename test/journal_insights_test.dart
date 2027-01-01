import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/mood.dart';
import 'package:jesselicious/models/note.dart';
import 'package:jesselicious/models/period.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/journal_insights_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.setUnits('kg');
  });

  test('matches the selected calendar day across notes, workouts, mood, and period context', () {
    final date = DateTime(2026, 1, 10);
    fit.moodTrackingEnabled = true;
    fit.periodTrackingEnabled = true;
    fit.notes.add(GymNote(
      id: 'note',
      exerciseId: '',
      date: date.add(const Duration(hours: 20)),
      kind: NoteKind.note,
      text: 'Felt strong',
      createdAt: date,
    ));
    fit.sessions.add(LoggedSession(
      date.add(const Duration(hours: 12)),
      3600,
      [LoggedExercise('bench', 'Bench', 'chest', [LoggedSet(8, 50)])],
    ));
    fit.moodEntries.add(MoodEntry(id: 'mood', date: date.add(const Duration(hours: 18)), mood: 4, energy: 5));
    fit.periodEntries.add(PeriodEntry(
      id: 'period',
      startDate: date.subtract(const Duration(days: 2)),
      endDate: date,
      cycleLength: 28,
    ));

    final context = fit.journalDayContext(date.add(const Duration(hours: 23)));

    expect(context.date, date);
    expect(context.notes.map((note) => note.id), ['note']);
    expect(context.workouts, 1);
    expect(context.sets, 1);
    expect(context.durationSec, 3600);
    expect(context.volumeKg, 400);
    expect(context.mood?.mood, 4);
    expect(context.periodDay, isTrue);
    expect(context.lastPeriodStart, date.subtract(const Duration(days: 2)));
    expect(context.cycleDay, 3);
  });

  test('does not use stored mood or period records while their trackers are disabled', () {
    final start = DateTime(2026, 2, 1);
    for (var index = 0; index < 6; index++) {
      final date = start.add(Duration(days: index));
      _addWorkout(date, 10.0 + index);
      fit.moodEntries.add(MoodEntry(id: 'm$index', date: date, mood: index < 3 ? 2 : 4));
    }
    fit.periodEntries.add(PeriodEntry(id: 'p', startDate: start, endDate: start.add(const Duration(days: 2)), cycleLength: 28));

    final context = fit.journalDayContext(start);
    final insights = fit.journalPerformanceInsights(through: start.add(const Duration(days: 5)), windowDays: 6);

    expect(context.mood, isNull);
    expect(context.periodDay, isFalse);
    expect(context.lastPeriodStart, isNull);
    expect(context.cycleDay, isNull);
    expect(insights.moodComparisons, isEmpty);
    expect(insights.periodSummary, isNull);
  });

  test('compares mood dimensions only across training days with both score ranges', () {
    final start = DateTime(2026, 3, 1);
    fit.moodTrackingEnabled = true;
    for (var index = 0; index < 6; index++) {
      final date = start.add(Duration(days: index));
      _addWorkout(date, index < 3 ? 10 : 20);
      fit.moodEntries.add(MoodEntry(
        id: 'm$index',
        date: date,
        mood: index < 3 ? 2 : 4,
        energy: index < 3 ? 1 : 5,
      ));
    }
    fit.moodEntries.add(MoodEntry(id: 'no-workout', date: start.add(const Duration(days: 6)), mood: 1));

    final insights = fit.journalPerformanceInsights(through: start.add(const Duration(days: 5)), windowDays: 6);

    expect(insights.moodComparisons.map((comparison) => comparison.dimension), [
      JournalMoodDimension.mood,
      JournalMoodDimension.energy,
    ]);
    final mood = insights.moodComparisons.first;
    expect(mood.lower.days, 3);
    expect(mood.lower.volumeKg, 100);
    expect(mood.higher.days, 3);
    expect(mood.higher.volumeKg, 200);
  });

  test('returns no mood conclusion when either score group has fewer than three days', () {
    final start = DateTime(2026, 4, 1);
    fit.moodTrackingEnabled = true;
    for (var index = 0; index < 5; index++) {
      final date = start.add(Duration(days: index));
      _addWorkout(date, 10.0 + index);
      fit.moodEntries.add(MoodEntry(id: 'm$index', date: date, mood: index < 2 ? 2 : 4));
    }

    final insights = fit.journalPerformanceInsights(through: start.add(const Duration(days: 4)), windowDays: 5);

    expect(insights.moodComparisons, isEmpty);
  });

  test('summarizes performance on recorded period days only when at least three days match', () {
    final start = DateTime(2026, 5, 1);
    fit.periodTrackingEnabled = true;
    fit.periodEntries.add(PeriodEntry(
      id: 'p',
      startDate: start,
      endDate: start.add(const Duration(days: 2)),
      cycleLength: 28,
    ));
    for (var index = 0; index < 6; index++) {
      _addWorkout(start.add(Duration(days: index)), index < 3 ? 10 : 20);
    }

    final insights = fit.journalPerformanceInsights(through: start.add(const Duration(days: 5)), windowDays: 6);

    expect(insights.periodSummary?.days, 3);
    expect(insights.periodSummary?.volumeKg, 100);
  });

  testWidgets('renders score comparisons without cause-and-effect claims', (tester) async {
    final start = DateTime(2026, 6, 1);
    fit.moodTrackingEnabled = true;
    setAppLanguage('en');
    for (var index = 0; index < 6; index++) {
      final date = start.add(Duration(days: index));
      _addWorkout(date, index < 3 ? 10 : 20);
      fit.moodEntries.add(MoodEntry(id: 'm$index', date: date, mood: index < 3 ? 2 : 4));
    }

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: JournalInsightsSheet(date: start.add(const Duration(days: 5))),
    ));
    await tester.pumpAndSettle();

    final renderedText = tester
        .widgetList<Text>(find.byType(Text))
        .map((widget) => widget.data ?? widget.textSpan?.toPlainText() ?? '')
        .join(' ');
    expect(renderedText, contains('1–2'));
    expect(renderedText, contains('4–5'));
    expect(RegExp(r'\b(caused by|because of|leads to|results in)\b', caseSensitive: false).hasMatch(renderedText), isFalse);
  });
}

void _addWorkout(DateTime day, double weight) {
  fit.sessions.add(LoggedSession(
    day.add(const Duration(hours: 12)),
    1800,
    [LoggedExercise('bench', 'Bench', 'chest', [LoggedSet(10, weight)])],
  ));
}
