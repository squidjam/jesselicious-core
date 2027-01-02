import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/mood.dart';
import 'package:jesselicious/models/period.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/cycle_training_insights.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/cycle_training_dashboard.dart';
import 'package:jesselicious/widgets/period_daily_comparison_card.dart';

void main() {
  setUp(() => setAppLanguage('en'));

  tearDown(() => setAppLanguage('en'));

  Widget host(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
    locale: locale,
    theme: AppTheme.dark,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(2)),
      child: Scaffold(
        body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );

  CycleTrainingDashboard cycleDashboard() {
    final insights = CycleTrainingInsights.calculate(
      periodEntries: [PeriodEntry(id: 'cycle', startDate: DateTime(2026, 1, 1))],
      sessions: [
        LoggedSession(DateTime(2026, 1, 3), 1800, [
          LoggedExercise('squat', 'Squat', 'legs', [LoggedSet(8, 0)]),
        ]),
      ],
      phaseOn: (_) => PeriodPhase.follicular,
      now: DateTime(2026, 1, 3),
    );
    return CycleTrainingDashboard(insights: insights);
  }

  PeriodDailyComparisonCard dailyCard() => PeriodDailyComparisonCard(
    logs: [
      PeriodDayLog(
        id: 'day',
        date: DateTime(2026, 1, 3),
        energy: 4,
        productEvents: [
          PeriodProductEvent(
            id: 'product-change',
            at: DateTime(2026, 1, 3, 8),
            product: PeriodProduct.pad,
            action: PeriodProductAction.changed,
            fullnessPercent: 75,
          ),
        ],
      ),
    ],
    moods: [MoodEntry(id: 'mood', date: DateTime(2026, 1, 3), mood: 5, stress: 2)],
    sessions: [
      LoggedSession(DateTime(2026, 1, 3), 1800, [
        LoggedExercise('squat', 'Squat', 'legs', [LoggedSet(8, 0)]),
      ]),
    ],
    phaseOn: (_) => PeriodPhase.follicular,
    isPeriodDay: (date) => date.day == 3,
    today: DateTime(2026, 1, 3),
  );

  testWidgets('period insight labels survive 200% text scaling', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(host(Column(children: [cycleDashboard(), dailyCard()])));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.bySemanticsLabel(t.periodInsightsPhasePoint(t.periodPhaseFollicular, t.voiceReps(8), 1)),
      findsOneWidget,
    );
    final bars = tester.widgetList<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).toList();
    expect(bars, hasLength(4));
    expect(bars.map((bar) => bar.value), [0, 1, 0, 0]);
    expect(find.byKey(const ValueKey('cycle-training-history-chart')), findsOneWidget);
    expect(find.bySemanticsLabel(t.checkInEnergy), findsWidgets);
    expect(find.bySemanticsLabel(t.allTimeSets), findsWidgets);
    expect(find.byKey(const ValueKey('period-daily-comparison-chart')), findsOneWidget);
    expect(find.byKey(const ValueKey('period-daily-rating-select')), findsOneWidget);
    expect(find.byKey(const ValueKey('period-daily-training-select')), findsOneWidget);
    final ratingSelect = find.byKey(const ValueKey('period-daily-rating-select'));
    await tester.ensureVisible(ratingSelect);
    await tester.tap(ratingSelect);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.moodTracking).last);
    await tester.pumpAndSettle();
    final trainingSelect = find.byKey(const ValueKey('period-daily-training-select'));
    await tester.ensureVisible(trainingSelect);
    await tester.tap(trainingSelect);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.recapTickVolume).last);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('${t.moodTracking} · ${t.recapTickVolume}'), findsOneWidget);
    final evidence = find.byKey(const ValueKey('period-correlation-evidence'));
    await tester.ensureVisible(evidence);
    await tester.tap(evidence);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('open-evidence-prospective-pmdd-diary-2017')), findsOneWidget);
    expect(find.byKey(const ValueKey('open-evidence-menstrual-cycle-performance-meta-2020')), findsNothing);
    semantics.dispose();
  });

  testWidgets('exercise progress uses performance evidence', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(host(cycleDashboard()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('cycle-training-evidence')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('open-evidence-menstrual-cycle-performance-meta-2020')), findsOneWidget);
    expect(find.byKey(const ValueKey('open-evidence-prospective-pmdd-diary-2017')), findsNothing);
  });

  testWidgets('product-use training signals open athlete evidence', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(host(dailyCard()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('period-daily-rating-select')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.periodProductTrainingChanges).last);
    await tester.pumpAndSettle();
    final evidence = find.byKey(const ValueKey('period-correlation-evidence'));
    await tester.ensureVisible(evidence);
    await tester.tap(evidence);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('open-evidence-athlete-heavy-bleeding-prevalence-2016')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('open-evidence-menstrual-cycle-performance-meta-2020')), findsNothing);
  });

  testWidgets('period insights inherit RTL and reflow without overflow', (tester) async {
    setAppLanguage('ar');
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      host(Column(children: [cycleDashboard(), dailyCard()]), locale: const Locale('ar')),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      Directionality.of(tester.element(find.byKey(const ValueKey('cycle-training-dashboard')))),
      TextDirection.rtl,
    );
  });
}
