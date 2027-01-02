import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/period.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/period_calendar_screen.dart';
import 'package:jesselicious/screens/progress_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/period_insights.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final day = DateTime(2026, 1, 3);

  PeriodDayLog dailyLog(
    String id,
    DateTime date, {
    int? energy,
    int? sleep,
    int? trainingReadiness,
    PeriodDayLogSource source = PeriodDayLogSource.local,
  }) => PeriodDayLog(
    id: id,
    date: date,
    energy: energy,
    sleep: sleep,
    trainingReadiness: trainingReadiness,
    source: source,
  );

  test('daily ratings exclude missing values and count each date once', () {
    final insights = PeriodInsights.calculate(
      logs: [
        dailyLog('energy', day, energy: 2),
        dailyLog('sleep', day, sleep: 4),
        dailyLog('missing', day.add(const Duration(days: 1))),
        dailyLog(
          'imported',
          day.add(const Duration(days: 2)),
          energy: 1,
          source: PeriodDayLogSource.healthConnect,
        ),
      ],
      sessions: const [],
      phaseOn: (_) => PeriodPhase.follicular,
    );

    final phase = insights.phases[PeriodPhase.follicular]!;
    expect(phase.dailyLoggedDays, 1);
    expect(phase.dailyEnergy?.average, 2);
    expect(phase.dailyEnergy?.observations, 1);
    expect(phase.dailySleep?.average, 4);
    expect(phase.dailySleep?.observations, 1);
    expect(insights.unassignedDailyDays, 0);
  });

  test('training readiness summarizes local self-ratings once per date outside phase groups', () {
    final insights = PeriodInsights.calculate(
      logs: [
        dailyLog('readiness-first', day, trainingReadiness: 2),
        dailyLog('readiness-duplicate', day, trainingReadiness: 5),
        dailyLog('readiness-next', day.add(const Duration(days: 1)), trainingReadiness: 4),
        dailyLog('readiness-invalid', day.add(const Duration(days: 2)), trainingReadiness: 0),
        dailyLog(
          'readiness-imported',
          day.add(const Duration(days: 3)),
          trainingReadiness: 5,
          source: PeriodDayLogSource.healthConnect,
        ),
      ],
      sessions: const [],
      phaseOn: (_) => null,
    );

    expect(insights.trainingReadiness?.average, 3);
    expect(insights.trainingReadiness?.observations, 2);
    expect(insights.hasAssignedData, isFalse);
  });

  test('pain and symptoms summarize recorded local observations once per date', () {
    final nextDay = day.add(const Duration(days: 1));
    final insights = PeriodInsights.calculate(
      logs: [
        PeriodDayLog(id: 'pain-zero', date: day, painLevel: 0, symptoms: const ['cramps', 'bloating']),
        PeriodDayLog(
          id: 'duplicate',
          date: day.add(const Duration(hours: 12)),
          painLevel: 8,
          symptoms: const ['cramps'],
        ),
        PeriodDayLog(id: 'next-day', date: nextDay, painLevel: 10, symptoms: const ['cramps']),
        dailyLog('unrecorded', day.add(const Duration(days: 2))),
        PeriodDayLog(
          id: 'imported',
          date: day.add(const Duration(days: 3)),
          painLevel: 9,
          symptoms: const ['cramps'],
          source: PeriodDayLogSource.healthConnect,
        ),
      ],
      sessions: const [],
      phaseOn: (date) => date == day ? PeriodPhase.menstrual : PeriodPhase.luteal,
      cycleDayOn: (date) => date.day,
    );

    final menstrual = insights.phases[PeriodPhase.menstrual]!;
    expect(menstrual.dailyPain?.average, 0);
    expect(menstrual.dailyPain?.observations, 1);
    expect(menstrual.symptomDays, {'cramps': 1, 'bloating': 1});

    final luteal = insights.phases[PeriodPhase.luteal]!;
    expect(luteal.dailyPain?.average, 10);
    expect(luteal.dailyPain?.observations, 1);
    expect(luteal.symptomDays, {'cramps': 1});

    expect(insights.cycleDays[day.day]!.dailyPain?.observations, 1);
    expect(insights.cycleDays[day.day]!.symptomDays['cramps'], 1);
    expect(insights.unassignedDailyDays, 0);
  });

  test('unassigned pain and symptom days remain visible in unassigned counts', () {
    final insights = PeriodInsights.calculate(
      logs: [
        PeriodDayLog(id: 'unassigned', date: day, painLevel: 0, symptoms: const ['cramps']),
      ],
      sessions: const [],
      phaseOn: (_) => null,
      cycleDayOn: (_) => null,
    );

    expect(insights.hasAssignedData, isFalse);
    expect(insights.unassignedDailyDays, 1);
    expect(insights.unassignedCycleDayDailyDays, 1);
  });

  test('flow and clot patterns count explicitly recorded local days by phase and cycle day', () {
    final otherDay = day.add(const Duration(days: 1));
    final unrecordedDay = day.add(const Duration(days: 2));
    final insights = PeriodInsights.calculate(
      logs: [
        PeriodDayLog(id: 'first', date: day, flow: PeriodFlow.light, clotLevel: PeriodClotLevel.none),
        PeriodDayLog(
          id: 'duplicate',
          date: day.add(const Duration(hours: 12)),
          clotLevel: PeriodClotLevel.small,
        ),
        PeriodDayLog(id: 'other', date: otherDay, flow: PeriodFlow.heavy, clotLevel: PeriodClotLevel.large),
        dailyLog('unrecorded', unrecordedDay, energy: 4),
        PeriodDayLog(
          id: 'imported',
          date: day.add(const Duration(days: 3)),
          flow: PeriodFlow.medium,
          clotLevel: PeriodClotLevel.medium,
          source: PeriodDayLogSource.healthConnect,
        ),
      ],
      sessions: const [],
      phaseOn: (_) => PeriodPhase.menstrual,
      cycleDayOn: (date) => date == day
          ? 1
          : date == otherDay
          ? 2
          : null,
    );

    final phase = insights.phases[PeriodPhase.menstrual]!;
    expect(phase.flowDays, {PeriodFlow.light: 1, PeriodFlow.heavy: 1});
    expect(phase.clotDays, {PeriodClotLevel.none: 1, PeriodClotLevel.large: 1});
    expect(phase.hasLowSample, isTrue);
    expect(insights.cycleDays[1]!.flowDays, {PeriodFlow.light: 1});
    expect(insights.cycleDays[1]!.clotDays, {PeriodClotLevel.none: 1});
    expect(insights.cycleDays[2]!.flowDays, {PeriodFlow.heavy: 1});
    expect(insights.cycleDays[2]!.clotDays, {PeriodClotLevel.large: 1});
    expect(insights.unassignedCycleDayDailyDays, 1);
  });

  test('unassigned flow and clot observations stay out of assigned summaries', () {
    final insights = PeriodInsights.calculate(
      logs: [
        PeriodDayLog(id: 'unassigned', date: day, flow: PeriodFlow.spotting, clotLevel: PeriodClotLevel.none),
      ],
      sessions: const [],
      phaseOn: (_) => null,
      cycleDayOn: (_) => null,
    );

    expect(insights.hasAssignedData, isFalse);
    expect(insights.unassignedDailyDays, 1);
    expect(insights.unassignedCycleDayDailyDays, 1);
    expect(insights.phases.values.every((phase) => phase.flowDays.isEmpty && phase.clotDays.isEmpty), isTrue);
    expect(insights.cycleDays, isEmpty);
  });

  test('multiple workout sessions remain separate from unique daily ratings', () {
    final insights = PeriodInsights.calculate(
      logs: [dailyLog('daily', day, energy: 4, sleep: 3)],
      sessions: [
        LoggedSession(day.add(const Duration(hours: 9)), 30 * 60, const [], energy: 1),
        LoggedSession(day.add(const Duration(hours: 17)), 60 * 60, const [], energy: 5, sleep: 3),
      ],
      phaseOn: (_) => PeriodPhase.menstrual,
    );

    final phase = insights.phases[PeriodPhase.menstrual]!;
    expect(phase.dailyLoggedDays, 1);
    expect(phase.dailyEnergy?.observations, 1);
    expect(phase.workoutSessions, 2);
    expect(phase.workoutEnergy?.average, 3);
    expect(phase.workoutEnergy?.observations, 2);
    expect(phase.workoutSleep?.average, 3);
    expect(phase.workoutSleep?.observations, 1);
    expect(phase.averageWorkoutMinutes?.average, 45);
    expect(phase.averageWorkoutMinutes?.observations, 2);
  });

  test('dates without an estimated phase remain unassigned, not low scores', () {
    final insights = PeriodInsights.calculate(
      logs: [dailyLog('daily', day, energy: 3)],
      sessions: [LoggedSession(day, 3600, const [])],
      phaseOn: (_) => null,
    );

    expect(insights.hasAssignedData, isFalse);
    expect(insights.unassignedDailyDays, 1);
    expect(insights.unassignedWorkoutSessions, 1);
    expect(
      insights.phases.values.every((phase) => phase.dailyLoggedDays == 0 && phase.workoutSessions == 0),
      isTrue,
    );
  });

  test('low-sample status reflects available observations for each metric', () {
    final sparse = PeriodInsights.calculate(
      logs: [dailyLog('one', day, sleep: 4)],
      sessions: const [],
      phaseOn: (_) => PeriodPhase.luteal,
    );
    final sufficient = PeriodInsights.calculate(
      logs: [
        dailyLog('one', day, sleep: 4),
        dailyLog('two', day.add(const Duration(days: 1)), sleep: 3),
        dailyLog('three', day.add(const Duration(days: 2)), sleep: 5),
      ],
      sessions: const [],
      phaseOn: (_) => PeriodPhase.luteal,
    );

    expect(sparse.phases[PeriodPhase.luteal]!.hasLowSample, isTrue);
    expect(sufficient.phases[PeriodPhase.luteal]!.hasLowSample, isFalse);
  });

  test('cycle-day summaries keep daily dates and workout sessions separate', () {
    final insights = PeriodInsights.calculate(
      logs: [
        dailyLog('day-one', day, energy: 4, sleep: 3),
        dailyLog('day-two', day.add(const Duration(days: 1)), energy: 2),
      ],
      sessions: [LoggedSession(day.add(const Duration(hours: 9)), 60 * 60, const [], energy: 5)],
      phaseOn: (_) => PeriodPhase.follicular,
      cycleDayOn: (date) => date.day,
    );

    expect(insights.cycleDays[3]!.dailyLoggedDays, 1);
    expect(insights.cycleDays[3]!.dailyEnergy!.average, 4);
    expect(insights.cycleDays[3]!.workoutSessions, 1);
    expect(insights.cycleDays[3]!.workoutEnergy!.observations, 1);
    expect(insights.cycleDays[4]!.dailyEnergy!.average, 2);
    expect(insights.unassignedCycleDayDailyDays, 0);
    expect(insights.unassignedCycleDayWorkoutSessions, 0);
  });

  test('cycle comparisons summarize only completed local cycles by logged day', () {
    final firstStart = day;
    final secondStart = day.add(const Duration(days: 28));
    final thirdStart = day.add(const Duration(days: 56));
    final fourthStart = day.add(const Duration(days: 84));
    final insights = PeriodInsights.calculate(
      logs: [
        PeriodDayLog(id: 'first-day', date: firstStart, painLevel: 0, flow: PeriodFlow.light),
        PeriodDayLog(
          id: 'duplicate-first-day',
          date: firstStart.add(const Duration(hours: 12)),
          painLevel: 8,
          flow: PeriodFlow.heavy,
        ),
        PeriodDayLog(id: 'second-day', date: firstStart.add(const Duration(days: 1)), painLevel: 4),
        PeriodDayLog(id: 'next-cycle-day', date: secondStart, painLevel: 8, flow: PeriodFlow.heavy),
        PeriodDayLog(
          id: 'imported-day',
          date: secondStart.add(const Duration(days: 1)),
          painLevel: 1,
          flow: PeriodFlow.light,
          source: PeriodDayLogSource.healthConnect,
        ),
        PeriodDayLog(id: 'third-cycle-day-1', date: thirdStart, painLevel: 2, flow: PeriodFlow.light),
        PeriodDayLog(
          id: 'third-cycle-day-2',
          date: thirdStart.add(const Duration(days: 1)),
          painLevel: 4,
          flow: PeriodFlow.medium,
        ),
        PeriodDayLog(
          id: 'third-cycle-day-3',
          date: thirdStart.add(const Duration(days: 2)),
          painLevel: 6,
          flow: PeriodFlow.heavy,
        ),
        PeriodDayLog(id: 'open-cycle-day', date: fourthStart, painLevel: 10, flow: PeriodFlow.medium),
      ],
      sessions: const [],
      phaseOn: (_) => PeriodPhase.menstrual,
      periods: [
        PeriodEntry(id: 'third', startDate: thirdStart),
        PeriodEntry(id: 'fourth', startDate: fourthStart),
        PeriodEntry(id: 'first', startDate: firstStart),
        PeriodEntry(id: 'second', startDate: secondStart),
      ],
    );

    expect(insights.cycleComparisons, hasLength(3));
    final firstCycle = insights.cycleComparisons.first;
    expect(firstCycle.startDate, firstStart);
    expect(firstCycle.loggedDays, 2);
    expect(firstCycle.pain?.average, 2);
    expect(firstCycle.pain?.observations, 2);
    expect(firstCycle.flowDays, {PeriodFlow.light: 1});
    expect(firstCycle.flowObservationCount, 1);
    expect(firstCycle.hasLowSample, isTrue);

    final secondCycle = insights.cycleComparisons[1];
    expect(secondCycle.startDate, secondStart);
    expect(secondCycle.loggedDays, 1);
    expect(secondCycle.pain?.average, 8);
    expect(secondCycle.flowDays, {PeriodFlow.heavy: 1});
    expect(secondCycle.hasLowSample, isTrue);

    final sufficientCycle = insights.cycleComparisons.last;
    expect(sufficientCycle.startDate, thirdStart);
    expect(sufficientCycle.loggedDays, 3);
    expect(sufficientCycle.pain?.average, 4);
    expect(sufficientCycle.flowObservationCount, 3);
    expect(sufficientCycle.hasLowSample, isFalse);
  });

  test('local product events summarize profiles by event phase and cycle day', () {
    final nextDay = day.add(const Duration(days: 1));
    final unassignedDay = day.add(const Duration(days: 2));
    PeriodProductEvent event(
      String id,
      DateTime at,
      PeriodProductAction action, {
      int? fullnessPercent,
      String profileId = 'cup-profile',
      String profileName = 'Daily cup',
      PeriodProduct product = PeriodProduct.cup,
    }) => PeriodProductEvent(
      id: id,
      at: at,
      product: product,
      action: action,
      profileId: profileId,
      profileName: profileName,
      fullnessPercent: fullnessPercent,
    );

    final insights = PeriodInsights.calculate(
      logs: [
        PeriodDayLog(
          id: 'cup-day',
          date: day,
          productEvents: [
            event('check', day.add(const Duration(hours: 8)), PeriodProductAction.checked),
            event(
              'change-zero',
              day.add(const Duration(hours: 10)),
              PeriodProductAction.changed,
              fullnessPercent: 0,
            ),
            event('change-missing', day.add(const Duration(hours: 12)), PeriodProductAction.changed),
            event('stop', day.add(const Duration(hours: 14)), PeriodProductAction.stopped),
            event(
              'pad-check',
              day.add(const Duration(hours: 15)),
              PeriodProductAction.checked,
              profileId: 'pad-profile',
              profileName: 'Overnight pad',
              product: PeriodProduct.pad,
            ),
          ],
        ),
        PeriodDayLog(
          id: 'next-day',
          date: day,
          productEvents: [
            event(
              'later-change',
              nextDay.add(const Duration(hours: 9)),
              PeriodProductAction.changed,
              fullnessPercent: 50,
            ),
          ],
        ),
        PeriodDayLog(
          id: 'unassigned-day',
          date: day,
          productEvents: [event('unassigned-check', unassignedDay, PeriodProductAction.checked)],
        ),
        PeriodDayLog(
          id: 'imported-day',
          date: day,
          source: PeriodDayLogSource.healthConnect,
          productEvents: [event('imported-change', day, PeriodProductAction.changed, fullnessPercent: 90)],
        ),
      ],
      sessions: const [],
      phaseOn: (date) => date == day
          ? PeriodPhase.menstrual
          : date == nextDay
          ? PeriodPhase.luteal
          : null,
      cycleDayOn: (date) => date == day
          ? 3
          : date == nextDay
          ? 4
          : null,
    );

    final menstrual = insights.phases[PeriodPhase.menstrual]!;
    final cup = menstrual.productInsights['cup-profile']!;
    expect(cup.profileName, 'Daily cup');
    expect(cup.eventCount, 4);
    expect(cup.eventCounts, {
      PeriodProductAction.checked: 1,
      PeriodProductAction.changed: 2,
      PeriodProductAction.stopped: 1,
    });
    expect(cup.fullnessAtChanges, {0: 1});
    expect(cup.fullnessObservationCount, 1);
    expect(cup.changesWithoutFullness, 1);
    expect(cup.hasLowSample, isTrue);
    expect(menstrual.productInsights['pad-profile']!.eventCount, 1);

    final lutealCup = insights.phases[PeriodPhase.luteal]!.productInsights['cup-profile']!;
    expect(lutealCup.eventCounts[PeriodProductAction.changed], 1);
    expect(lutealCup.fullnessAtChanges, {50: 1});
    expect(insights.cycleDays[3]!.productInsights['cup-profile']!.fullnessAtChanges, {0: 1});
    expect(insights.cycleDays[4]!.productInsights['cup-profile']!.fullnessAtChanges, {50: 1});
    expect(insights.hasAssignedData, isTrue);
    expect(insights.hasCycleDayData, isTrue);
    expect(insights.unassignedProductEvents, 1);
    expect(insights.unassignedCycleDayProductEvents, 1);
  });

  test('method observations and legacy bleeding fields stay separate from product recap', () {
    final insights = PeriodInsights.calculate(
      logs: [
        PeriodDayLog(
          id: 'observed-products',
          date: day,
          flow: PeriodFlow.heavy,
          clotLevel: PeriodClotLevel.large,
          estimatedBleedingMl: 88,
          productEvents: [
            PeriodProductEvent(
              id: 'sap-pad-event',
              at: day.add(const Duration(hours: 8)),
              product: PeriodProduct.pad,
              action: PeriodProductAction.changed,
              profileId: 'sap-pad-profile',
              profileName: 'SAP pad',
              fullnessPercent: 0,
            ),
            PeriodProductEvent(
              id: 'cup-event',
              at: day.add(const Duration(hours: 12)),
              product: PeriodProduct.cup,
              action: PeriodProductAction.changed,
              profileId: 'cup-profile',
              profileName: 'Cup',
              fullnessPercent: 100,
            ),
          ],
          productObservations: const [
            PeriodMethodObservation(
              id: 'pad-method-observation',
              eventId: 'sap-pad-event',
              methodId: 'mp_sap_c',
              methodVersion: '3',
              inputs: {'pictogram': 'e'},
            ),
            PeriodMethodObservation(
              id: 'cup-method-observation',
              eventId: 'cup-event',
              methodId: 'mp_sap_c',
              methodVersion: '3',
              inputs: {'pictogram': 'e'},
            ),
          ],
        ),
        PeriodDayLog(
          id: 'legacy-only',
          date: day.add(const Duration(days: 1)),
          flow: PeriodFlow.light,
          estimatedBleedingMl: 42,
        ),
      ],
      sessions: const [],
      phaseOn: (_) => PeriodPhase.menstrual,
      cycleDayOn: (_) => 3,
    );

    final phase = insights.phases[PeriodPhase.menstrual]!;
    expect(phase.productInsights, hasLength(2));
    expect(phase.productInsights['sap-pad-profile']!.eventCount, 1);
    expect(phase.productInsights['sap-pad-profile']!.fullnessAtChanges, {0: 1});
    expect(phase.productInsights['cup-profile']!.eventCount, 1);
    expect(phase.productInsights['cup-profile']!.fullnessAtChanges, {100: 1});
    expect(phase.flowDays, {PeriodFlow.heavy: 1, PeriodFlow.light: 1});
    expect(phase.clotDays, {PeriodClotLevel.large: 1});
  });

  testWidgets('Progress exposes phase and cycle-day period charts when enabled', (tester) async {
    tester.view.physicalSize = const Size(900, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    setAppLanguage('en');

    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day).subtract(const Duration(days: 4));
    final previousStart = start.subtract(const Duration(days: 28));
    final loggedDay = start.add(const Duration(days: 3));
    fit.periodTrackingEnabled = true;
    fit.periodEntries.addAll([
      PeriodEntry(id: 'previous-cycle-for-progress', startDate: previousStart, cycleLength: 28),
      PeriodEntry(
        id: 'cycle-for-progress',
        startDate: start,
        endDate: start.add(const Duration(days: 4)),
        cycleLength: 28,
      ),
    ]);
    fit.periodDayLogs.add(
      PeriodDayLog(
        id: 'previous-cycle-flow',
        date: previousStart.add(const Duration(days: 2)),
        painLevel: 4,
        flow: PeriodFlow.heavy,
      ),
    );
    fit.periodDayLogs.add(
      PeriodDayLog(
        id: 'daily-progress',
        date: loggedDay,
        energy: 4,
        sleep: 3,
        trainingReadiness: 4,
        painLevel: 4,
        flow: PeriodFlow.light,
        clotLevel: PeriodClotLevel.none,
        symptoms: const ['cramps'],
        productEvents: [
          PeriodProductEvent(
            id: 'progress-product-check',
            at: loggedDay.add(const Duration(hours: 8)),
            product: PeriodProduct.cup,
            action: PeriodProductAction.checked,
            profileId: 'progress-cup',
            profileName: 'Daily cup',
          ),
          PeriodProductEvent(
            id: 'progress-product-change-zero',
            at: loggedDay.add(const Duration(hours: 10)),
            product: PeriodProduct.cup,
            action: PeriodProductAction.changed,
            profileId: 'progress-cup',
            profileName: 'Daily cup',
            fullnessPercent: 0,
          ),
          PeriodProductEvent(
            id: 'progress-product-change-missing',
            at: loggedDay.add(const Duration(hours: 12)),
            product: PeriodProduct.cup,
            action: PeriodProductAction.changed,
            profileId: 'progress-cup',
            profileName: 'Daily cup',
          ),
        ],
      ),
    );
    fit.sessions.add(LoggedSession(loggedDay.add(const Duration(hours: 9)), 60 * 60, const [], energy: 5));

    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: const ProgressScreen()));
    await tester.pumpAndSettle();

    final card = find.byKey(const ValueKey('period-insights-chart-card'));
    await tester.ensureVisible(card);
    expect(find.text(t.periodInsightsMetric(t.periodTrainingReadiness, '4.0', 1)), findsOneWidget);
    expect(find.byKey(const ValueKey('period-insight-phase-chart')), findsOneWidget);
    expect(find.byKey(const ValueKey('period-insight-chart-metric-dailyPain')), findsOneWidget);
    expect(find.byKey(const ValueKey('period-insight-phase-symptoms')), findsOneWidget);
    expect(find.text('Cramps · n=1'), findsOneWidget);
    expect(find.byKey(ValueKey('period-symptom-bar-cramps-${t.periodPhaseMenstrual}')), findsOneWidget);
    expect(find.byKey(const ValueKey('period-insight-phase-flow-clots')), findsOneWidget);
    expect(
      find.byKey(ValueKey('period-category-bar-PeriodFlow-light-${t.periodPhaseMenstrual}')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('period-category-bar-PeriodClotLevel-none-${t.periodPhaseMenstrual}')),
      findsOneWidget,
    );
    expect(find.text('Product-use observations'), findsOneWidget);
    expect(find.text('Events: 3'), findsOneWidget);
    expect(find.text('Recorded fullness at change (%)'), findsOneWidget);
    expect(find.text('0% · n=1'), findsOneWidget);
    expect(find.text('Changes without a fullness reading: 1'), findsOneWidget);
    expect(
      find.text(
        'No Menstrual Pictogram result is shown; the instrument’s exact requirements and permission for use in this app have not been confirmed.',
      ),
      findsOneWidget,
    );
    expect(find.text('Cycle-to-cycle comparison'), findsOneWidget);
    expect(find.text('Days with pain or flow logged: 1'), findsOneWidget);
    expect(
      find.byKey(ValueKey('period-cycle-pain-chart-${previousStart.millisecondsSinceEpoch}')),
      findsOneWidget,
    );
    expect(
      find.byKey(
        ValueKey('period-cycle-flow-chart-${previousStart.millisecondsSinceEpoch}-${PeriodFlow.heavy.name}'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('period-insight-chart-metric-dailyPain')));
    await tester.pumpAndSettle();
    expect(find.text('4.0/10'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('period-insight-chart-axis-cycleDay')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('period-insight-cycle-day-chart')), findsOneWidget);
    expect(find.byKey(const ValueKey('period-insight-cycle-day-symptoms')), findsOneWidget);
    expect(find.byKey(const ValueKey('period-insight-cycle-day-flow-clots')), findsOneWidget);
    expect(find.text('Events: 3'), findsOneWidget);
    expect(find.text('0% · n=1'), findsOneWidget);
  });

  testWidgets('period screen links directly to health correlations', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.periodTrackingEnabled = true;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: PeriodScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final link = find.byKey(const ValueKey('period-open-health-insights'));
    expect(link, findsOneWidget);
    await tester.tap(link);
    await tester.pump();
    expect(fit.route, 'health');
  });
}
