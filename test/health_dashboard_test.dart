import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/mood.dart';
import 'package:jesselicious/models/period.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/profile_screen.dart';
import 'package:jesselicious/screens/trend_screen.dart';
import 'package:jesselicious/services/health_metrics.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/exercise_history_sheet.dart';
import 'package:jesselicious/widgets/health_cards.dart';
import 'package:jesselicious/widgets/nutrition_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.healthGranted.clear();
    fit.healthFailed.clear();
    fit.onboarded = true;
    setAppLanguage('en');
  });

  DateTime day(int ago, [int hour = 8]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - ago, hour);
  }

  testWidgets('dashboard uses real observations and distinct colors', (tester) async {
    fit.bodyweight.addAll([BodyweightEntry(day(0, 7), 70), BodyweightEntry(day(0, 8), 71)]);
    fit.moodEntries.add(MoodEntry(id: 'test', date: day(1), mood: 3, stress: 4));
    fit.healthShown.addAll({HealthMetric.sleep, HealthMetric.heartRate});
    fit.healthGranted.addAll({HealthMetric.sleep, HealthMetric.heartRate});
    fit.healthByDay[HealthMetric.sleep] = {HealthMetrics.dayKey(day(2)): [420]};
    fit.healthByDay[HealthMetric.heartRate] = {HealthMetrics.dayKey(day(0)): [80]};

    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: const Scaffold(body: HealthScreen())));
    await tester.pump(const Duration(seconds: 1));

    final charts = tester.widgetList<ValueLineChart>(find.byType(ValueLineChart)).toList();
    expect(charts.length, 4);
    expect(charts.map((c) => c.color), [GymColors.dark.teal, GymColors.dark.lavender, GymColors.dark.danger, GymColors.dark.marigold]);
    expect(charts[0].values, [null, null, null, null, null, null, 71]);
    expect(charts[1].values, [null, null, null, null, 7, null, null]);
    expect(charts[2].values.last, 80);
    expect(charts[3].values, [null, null, null, null, null, 4, null]);
    expect(find.text(t.healthWeightSource), findsOneWidget);
    expect(find.text(t.healthStressSource), findsOneWidget);
  });

  testWidgets('dashboard links the period summary to the calendar when tracking is enabled', (tester) async {
    final start = day(3);
    fit.periodTrackingEnabled = true;
    fit.periodEntries.add(PeriodEntry(id: 'local-period', startDate: start, endDate: day(1)));

    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: const Scaffold(body: HealthScreen())));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byKey(const ValueKey('health-period-history')), findsOneWidget);
    expect(find.text(t.periodTracking), findsOneWidget);
    expect(find.text(t.healthPeriodSources), findsOneWidget);
    expect(find.text(t.shortDate(start)), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('health-period-history')));
    expect(fit.route, 'period');
  });

  testWidgets('unselected health and missing local data are not displayed as zero', (tester) async {
    fit.healthByDay[HealthMetric.sleep] = {HealthMetrics.dayKey(day(0)): [420]};
    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: const Scaffold(body: HealthScreen())));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ValueLineChart), findsNothing);
    expect(find.text(t.healthAllow), findsOneWidget);
    expect(find.text(t.healthNoData), findsNWidgets(2));
    expect(find.text(t.healthHeartPermission), findsNothing);
  });

  testWidgets('saved heart data does not re-enable heart permission', (tester) async {
    fit.healthShown.add(HealthMetric.heartRate);
    fit.healthByDay[HealthMetric.heartRate] = {HealthMetrics.dayKey(day(0)): [80]};
    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: const Scaffold(body: HealthScreen())));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(t.healthHeartPermission), findsNothing);
    expect(tester.widgetList<ValueLineChart>(find.byType(ValueLineChart)).single.values.last, 80);
  });

  testWidgets('revoked permission hides cached health and failed reads are visible', (tester) async {
    fit.healthShown.addAll({HealthMetric.sleep, HealthMetric.heartRate});
    fit.healthGranted.add(HealthMetric.heartRate);
    fit.healthByDay[HealthMetric.sleep] = {HealthMetrics.dayKey(day(0)): [420]};
    fit.healthByDay[HealthMetric.heartRate] = {HealthMetrics.dayKey(day(0)): [80]};
    fit.healthFailed.add(HealthMetric.heartRate);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: const Scaffold(body: HealthScreen())));
    await tester.pump(const Duration(seconds: 1));
    final charts = tester.widgetList<ValueLineChart>(find.byType(ValueLineChart)).toList();
    expect(charts.length, 1);
    expect(charts.single.values.last, 80);
    expect(find.text(t.healthAllow), findsNWidgets(2));
    expect(find.text('7:00'), findsNothing);
    expect(find.textContaining(t.healthReadFailed), findsWidgets);
  });

  testWidgets('local chart opens full history beyond the weekly preview', (tester) async {
    fit.bodyweight.addAll([BodyweightEntry(day(40), 70), BodyweightEntry(day(0), 71)]);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: const Scaffold(body: HealthScreen())));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text(t.healthWeightSource));
    await tester.pumpAndSettle();
    final screen = tester.widget<TrendScreen>(find.byType(TrendScreen));
    expect(screen.series.single.points.length, 2);
    expect(screen.series.single.points.first.date, day(40));
  });

  testWidgets('profile opens health history', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: const Scaffold(body: ProfileScreen())));
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(find.text(t.healthDashboardHint));
    await tester.tap(find.text(t.healthDashboardHint));
    expect(fit.route, 'health');
  });

  testWidgets('exercise history labels heart rate as belonging to the matching workout', (tester) async {
    final id = fit.matchExerciseByName('Bench Press')!.id;
    final first = LoggedExercise(id, 'Bench Press', 'chest', [LoggedSet(5, 50)]);
    final second = LoggedExercise(id, 'Bench Press', 'chest', [LoggedSet(5, 60)]);
    fit.sessions.addAll([
      LoggedSession(day(1), 1200, [first], hrAvg: 123),
      LoggedSession(day(1), 1200, [second]),
    ]);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(body: ExerciseHistorySheet(exerciseId: id)),
    ));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('${t.healthWorkoutHeart}: 123 ${t.healthBpm}'), findsOneWidget);
  });
}
