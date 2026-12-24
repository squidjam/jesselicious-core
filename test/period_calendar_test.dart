import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/period.dart';
import 'package:jesselicious/screens/period_screen.dart';
import 'package:jesselicious/services/health_metrics.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    setAppLanguage('en');
  });

  Widget host(Widget child) => MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: child),
      );

  test('legacy cycle JSON and optional daily details round-trip', () {
    final legacy = <String, dynamic>{
      'id': 'period-old',
      's': '2026-01-01',
      'e': '2026-01-05',
      'c': 28,
      'n': 'Existing note',
      'sy': ['cramps'],
    };
    expect(PeriodEntry.fromJson(legacy).toJson(), legacy);

    final log = PeriodDayLog(
      id: 'local-day',
      date: DateTime(2026, 1, 3),
      flow: PeriodFlow.medium,
      clotLevel: PeriodClotLevel.none,
      painLevel: 0,
      symptoms: const ['cramps', 'fatigue'],
      cervicalMucus: PeriodCervicalMucus.eggWhite,
      product: PeriodProduct.cup,
      productEvents: [
        PeriodProductEvent(
          id: 'event-1',
          at: DateTime(2026, 1, 3, 10),
          product: PeriodProduct.cup,
          action: PeriodProductAction.checked,
        ),
      ],
      notes: 'Optional detail',
    );
    expect(PeriodDayLog.fromJson(log.toJson()).toJson(), log.toJson());
    expect(PeriodDayLog.fromJson({'id': 'minimal', 'date': '2026-01-03'}).toJson(), {
      'id': 'minimal',
      'date': '2026-01-03',
    });
  });

  test('period estimates require history and use completed duration averages', () {
    fit.addPeriodEntry(startDate: DateTime(2026, 1, 1), endDate: DateTime(2026, 1, 4));
    expect(fit.projectedPeriod, isNull);
    expect(fit.estimatedFertileWindow, isNull);

    fit.addPeriodEntry(startDate: DateTime(2026, 1, 29), endDate: DateTime(2026, 2, 2));
    fit.addPeriodEntry(startDate: DateTime(2026, 2, 26));

    expect(fit.avgCycleLength, 28);
    expect(fit.avgPeriodDuration, 5);
    expect(fit.projectedPeriod, (
      start: DateTime(2026, 3, 26),
      end: DateTime(2026, 3, 30),
    ));
    expect(fit.estimatedFertileWindow, (
      start: DateTime(2026, 3, 7),
      end: DateTime(2026, 3, 13),
    ));
  });

  test('Health Connect daily details deduplicate and keep source provenance', () async {
    final imported = [
      HealthPeriodDetailRecord(
        id: 'remote-flow-1',
        date: DateTime(2026, 10, 4),
        kind: 'flow',
        value: 'heavy',
      ),
      HealthPeriodDetailRecord(
        id: 'remote-mucus-1',
        date: DateTime(2026, 10, 4),
        kind: 'cervicalMucus',
        value: 'watery',
      ),
    ];

    expect(fit.importHealthConnectPeriodDetails(imported), isTrue);
    expect(fit.importHealthConnectPeriodDetails(imported), isFalse);
    expect(fit.periodDayLogs, hasLength(2));
    expect(fit.periodDayLogs.every((log) => log.source == PeriodDayLogSource.healthConnect), isTrue);
    expect(fit.periodDayLogs.map((log) => log.sourceRecordId), containsAll(['remote-flow-1', 'remote-mucus-1']));

    final importedLog = fit.periodDayLogs.first;
    fit.hcPeriodsWrite = true;
    await fit.sharePeriodDayLog(importedLog);
    expect(importedLog.source, PeriodDayLogSource.healthConnect);

    fit.savePeriodDayLog(PeriodDayLog(
      id: 'local-period-day-2026-10-04',
      date: DateTime(2026, 10, 4),
      flow: PeriodFlow.light,
      clotLevel: PeriodClotLevel.none,
    ));
    expect(fit.periodDayLogsFor(DateTime(2026, 10, 4)), hasLength(3));
    expect(fit.localPeriodDayLog(DateTime(2026, 10, 4))?.flow, PeriodFlow.light);
  });

  test('period data round-trips and reset clears local and imported day logs', () {
    fit.savePeriodDayLog(PeriodDayLog(
      id: 'local-day',
      date: DateTime(2026, 10, 4),
      flow: PeriodFlow.light,
    ));
    fit.loadPeriod(fit.periodJson());
    expect(fit.localPeriodDayLog(DateTime(2026, 10, 4))?.flow, PeriodFlow.light);

    fit.resetAllData();
    expect(fit.periodEntries, isEmpty);
    expect(fit.periodDayLogs, isEmpty);
    expect(fit.periodForecastEnabled, isFalse);
    expect(fit.fertilityForecastEnabled, isFalse);
  });

  test('period Health Connect read remains off when the platform is unavailable', () async {
    if (HealthMetrics.supportsPeriodSync) return;

    expect(await fit.setHcPeriodsRead(true), isFalse);
    expect(fit.hcPeriodsRead, isFalse);
  });

  testWidgets('calendar exposes independent forecasts and optional daily details', (tester) async {
    final today = DateTime.now();
    fit.addPeriodEntry(
      startDate: DateTime(today.year, today.month, today.day - 14),
      endDate: DateTime(today.year, today.month, today.day - 10),
    );
    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('period-month-previous')), findsOneWidget);
    expect(find.text(t.periodCalendarIntro), findsOneWidget);
    expect(find.text(t.periodShowPeriodForecast), findsOneWidget);
    expect(find.text(t.periodShowFertilityForecast), findsOneWidget);
    expect(find.textContaining('mL'), findsNothing);

    await tester.scrollUntilVisible(
      find.text(t.periodShowPeriodForecast),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(t.periodShowPeriodForecast));
    await tester.pumpAndSettle();
    expect(fit.periodForecastEnabled, isTrue);
    expect(fit.fertilityForecastEnabled, isFalse);
    expect(find.text(t.periodForecastNeedsHistory), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(t.periodShowFertilityForecast),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(t.periodShowFertilityForecast));
    await tester.pumpAndSettle();
    expect(fit.fertilityForecastEnabled, isTrue);
    expect(find.text(t.periodEstimateDisclaimer), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(t.periodLearnPhases),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(t.periodLearnPhases));
    await tester.pumpAndSettle();
    expect(find.text(t.periodPhasesTitle), findsOneWidget);
    expect(find.text(t.periodPhaseCaveat), findsOneWidget);
  });

  testWidgets('calendar prevents another start inside an already recorded period', (tester) async {
    final today = DateTime.now();
    fit.addPeriodEntry(
      startDate: DateTime(today.year, today.month, today.day - 2),
      endDate: DateTime(today.year, today.month, today.day + 2),
    );
    fit.persistNow();
    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text(t.periodAlreadyRecorded),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(t.periodAlreadyRecorded), findsOneWidget);
    expect(find.byKey(const ValueKey('period-start')), findsNothing);
  });
}
