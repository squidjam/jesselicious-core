import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/period.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/period_calendar_screen.dart';
import 'package:jesselicious/services/health_metrics.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/period_history_export.dart';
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

  Future<void> reveal(WidgetTester tester, Finder target) async {
    final scrollable = find.byType(Scrollable).first;
    final pagePosition = tester.state<ScrollableState>(scrollable).position;
    while (target.evaluate().isEmpty && pagePosition.pixels < pagePosition.maxScrollExtent) {
      pagePosition.jumpTo(
        (pagePosition.pixels + tester.view.physicalSize.height / tester.view.devicePixelRatio * .75).clamp(
          0.0,
          pagePosition.maxScrollExtent,
        ),
      );
      await tester.pumpAndSettle();
    }
    expect(target, findsOneWidget);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    final rect = tester.getRect(target);
    final viewportHeight = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final delta = rect.bottom > viewportHeight
        ? rect.bottom - viewportHeight + 16
        : rect.top < 0
        ? rect.top - 16
        : 0.0;
    pagePosition.jumpTo((pagePosition.pixels + delta).clamp(0.0, pagePosition.maxScrollExtent));
    await tester.pumpAndSettle();
  }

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
      energy: 2,
      sleep: 5,
      trainingReadiness: 4,
      symptoms: const ['cramps', 'fatigue'],
      cervicalMucus: PeriodCervicalMucus.eggWhite,
      product: PeriodProduct.cup,
      productEvents: [
        PeriodProductEvent(
          id: 'event-1',
          at: DateTime(2026, 1, 3, 10),
          product: PeriodProduct.cup,
          action: PeriodProductAction.checked,
          profileId: 'cup-profile',
          profileName: 'Daily cup',
          capacityMl: 30,
          fullnessPercent: 65,
        ),
      ],
      productObservations: const [
        PeriodMethodObservation(
          id: 'observation-1',
          eventId: 'event-1',
          methodId: 'mp_sap_c',
          methodVersion: '3',
          inputs: {'recordedValue': 0},
        ),
      ],
      notes: 'Optional detail',
    );
    expect(PeriodDayLog.fromJson(log.toJson()).toJson(), log.toJson());
    expect(PeriodDayLog.fromJson({'id': 'minimal', 'date': '2026-01-03'}).toJson(), {
      'id': 'minimal',
      'date': '2026-01-03',
    });

    final healthConnectLog = PeriodDayLog(
      id: 'health-connect-day',
      date: DateTime(2026, 1, 3),
      source: PeriodDayLogSource.healthConnect,
      trainingReadiness: 5,
    );
    expect(healthConnectLog.toJson().containsKey('trainingReadiness'), isFalse);
    expect(
      PeriodDayLog.fromJson({...healthConnectLog.toJson(), 'trainingReadiness': 5}).trainingReadiness,
      isNull,
    );
    expect(
      PeriodDayLog.fromJson({
        'id': 'partial-method-data',
        'date': '2026-01-03',
        'productObservations': [
          {},
          {'id': 'missing-fields'},
          'not-an-observation',
        ],
      }).productObservations,
      isEmpty,
    );
    expect(
      PeriodDayLog.fromJson({
        'id': 'invalid-method-data',
        'date': '2026-01-03',
        'productObservations': 'invalid',
      }).productObservations,
      isEmpty,
    );
    expect(
      PeriodProductEvent.fromJson({
        'id': 'legacy-event',
        'at': '2026-01-03T10:00:00.000',
        'product': 'pad',
        'action': 'checked',
      }).toJson(),
      {'id': 'legacy-event', 'at': '2026-01-03T10:00:00.000', 'product': 'pad', 'action': 'checked'},
    );
  });

  test('local period export excludes workouts and imported records and delete preserves imports', () {
    fit.addPeriodEntry(startDate: DateTime(2026, 7, 1), endDate: DateTime(2026, 7, 5));
    fit.periodEntries.add(
      PeriodEntry(id: 'hc-period-imported', startDate: DateTime(2026, 8, 1), endDate: DateTime(2026, 8, 5)),
    );
    fit.savePeriodDayLog(PeriodDayLog(id: 'local-day', date: DateTime(2026, 7, 2), flow: PeriodFlow.light));
    fit.periodDayLogs.add(
      PeriodDayLog(
        id: 'hc-period-day',
        date: DateTime(2026, 8, 2),
        source: PeriodDayLogSource.healthConnect,
        sourceRecordId: 'external',
      ),
    );
    final exported = jsonDecode(exportLocalPeriodHistory(fit)) as Map<String, dynamic>;
    expect(exported.containsKey('sessions'), isFalse);
    expect((exported['cycles'] as List), hasLength(1));
    expect((exported['daily'] as List), hasLength(1));

    fit.clearLocalPeriodHistory();
    expect(fit.periodEntries.map((entry) => entry.id), ['hc-period-imported']);
    expect(fit.periodDayLogs.map((entry) => entry.id), ['hc-period-day']);
  });

  test('product event snapshots survive profile edits and removal', () {
    const profile = PeriodProductProfile(
      id: 'profile-1',
      product: PeriodProduct.cup,
      name: 'Daily cup',
      capacityMl: 30,
    );
    fit.savePeriodProductProfile(profile);
    fit.savePeriodDayLog(
      PeriodDayLog(
        id: 'product-day',
        date: DateTime(2026, 1, 3),
        product: profile.product,
        productEvents: [
          PeriodProductEvent(
            id: 'event-1',
            at: DateTime(2026, 1, 3, 10),
            product: profile.product,
            action: PeriodProductAction.changed,
            profileId: profile.id,
            profileName: profile.name,
            capacityMl: profile.capacityMl,
            fullnessPercent: 65,
          ),
          PeriodProductEvent(
            id: 'event-2',
            at: DateTime(2026, 1, 3, 18),
            product: profile.product,
            action: PeriodProductAction.stopped,
            profileId: profile.id,
            profileName: profile.name,
            capacityMl: profile.capacityMl,
          ),
        ],
      ),
    );

    fit.savePeriodProductProfile(
      const PeriodProductProfile(
        id: 'profile-1',
        product: PeriodProduct.cup,
        name: 'Edited cup',
        capacityMl: 40,
      ),
    );
    expect(fit.localPeriodDayLog(DateTime(2026, 1, 3))!.productEvents.first.profileName, 'Daily cup');
    fit.removePeriodProductProfile(profile.id);
    final stored = fit.periodJson();
    fit.loadPeriod(stored);

    expect(fit.periodProductProfiles, isEmpty);
    final events = fit.localPeriodDayLog(DateTime(2026, 1, 3))!.productEvents;
    expect(events.first.profileId, 'profile-1');
    expect(events.first.profileName, 'Daily cup');
    expect(events.first.capacityMl, 30);
    expect(events.first.fullnessPercent, 65);
    expect(events.last.action, PeriodProductAction.stopped);
  });

  test('linked product observations persist in local logs without importing from Health Connect', () {
    final date = DateTime(2026, 1, 3);
    fit.savePeriodDayLog(
      PeriodDayLog(
        id: 'method-day',
        date: date,
        productEvents: [
          PeriodProductEvent(
            id: 'event-1',
            at: date.add(const Duration(hours: 10)),
            product: PeriodProduct.pad,
            action: PeriodProductAction.changed,
          ),
        ],
        productObservations: const [
          PeriodMethodObservation(
            id: 'observation-1',
            eventId: 'event-1',
            methodId: 'mp_sap_c',
            methodVersion: '3',
            inputs: {'recordedValue': 0},
          ),
        ],
      ),
    );

    final stored = fit.periodJson();
    fit.loadPeriod(stored);

    final observation = fit.localPeriodDayLog(date)!.productObservations.single;
    expect(observation.eventId, 'event-1');
    expect(observation.methodId, 'mp_sap_c');
    expect(observation.methodVersion, '3');
    expect(observation.inputs, {'recordedValue': 0});

    final imported = PeriodDayLog.fromJson({
      'id': 'health-day',
      'date': '2026-01-03',
      'source': 'healthConnect',
      'productObservations': [
        {
          'id': 'observation-1',
          'eventId': 'event-1',
          'methodId': 'mp_sap_c',
          'methodVersion': '3',
          'inputs': {'recordedValue': 0},
        },
      ],
    });
    expect(imported.productObservations, isEmpty);
    expect(imported.toJson(), isNot(contains('productObservations')));
  });

  test('daily wellbeing persists independently from workout ratings', () {
    final date = DateTime(2026, 1, 3);
    final workout = LoggedSession(date.add(const Duration(hours: 8)), 3600, const [], energy: 5, sleep: 1);
    fit.sessions.add(workout);

    fit.savePeriodDayLog(PeriodDayLog(id: 'daily-rating', date: date, energy: 2, sleep: 4));

    expect(fit.localPeriodDayLog(date)?.energy, 2);
    expect(fit.localPeriodDayLog(date)?.sleep, 4);
    expect(workout.energy, 5);
    expect(workout.sleep, 1);

    fit.loadPeriod(fit.periodJson());
    expect(fit.localPeriodDayLog(date)?.energy, 2);
    expect(fit.localPeriodDayLog(date)?.sleep, 4);
  });

  test('period estimates require history and use completed duration averages', () {
    fit.addPeriodEntry(startDate: DateTime(2026, 1, 1), endDate: DateTime(2026, 1, 4));
    expect(fit.projectedPeriod, isNull);
    expect(fit.estimatedFertileWindow, isNull);

    fit.addPeriodEntry(startDate: DateTime(2026, 1, 29), endDate: DateTime(2026, 2, 2));
    fit.addPeriodEntry(startDate: DateTime(2026, 2, 26));

    expect(fit.avgCycleLength, 28);
    expect(fit.avgPeriodDuration, 5);
    expect(fit.projectedPeriod, (start: DateTime(2026, 3, 26), end: DateTime(2026, 3, 30)));
    expect(fit.estimatedFertileWindow, (start: DateTime(2026, 3, 7), end: DateTime(2026, 3, 13)));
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
    expect(
      fit.periodDayLogs.map((log) => log.sourceRecordId),
      containsAll(['remote-flow-1', 'remote-mucus-1']),
    );

    final importedLog = fit.periodDayLogs.first;
    fit.hcPeriodsWrite = true;
    await fit.sharePeriodDayLog(importedLog);
    expect(importedLog.source, PeriodDayLogSource.healthConnect);

    fit.savePeriodDayLog(
      PeriodDayLog(
        id: 'local-period-day-2026-10-04',
        date: DateTime(2026, 10, 4),
        flow: PeriodFlow.light,
        clotLevel: PeriodClotLevel.none,
      ),
    );
    expect(fit.periodDayLogsFor(DateTime(2026, 10, 4)), hasLength(3));
    expect(fit.localPeriodDayLog(DateTime(2026, 10, 4))?.flow, PeriodFlow.light);
  });

  test('period data round-trips and reset clears local and imported day logs', () {
    fit.savePeriodDayLog(PeriodDayLog(id: 'local-day', date: DateTime(2026, 10, 4), flow: PeriodFlow.light));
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
    expect(find.textContaining('mL'), findsNothing);

    await tester.scrollUntilVisible(
      find.text(t.periodShowPeriodForecast),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(t.periodShowPeriodForecast), findsOneWidget);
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
    expect(find.text(t.periodShowFertilityForecast), findsOneWidget);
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

  testWidgets('selected day wellbeing ratings can be set and cleared separately', (tester) async {
    fit.periodTrackingEnabled = true;
    final date = DateTime.now();
    final workout = LoggedSession(date, 3600, const [], energy: 5, sleep: 1);
    fit.sessions.add(workout);

    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).first;
    final sleepControl = find.bySemanticsLabel('${t.checkInSleep} ${t.checkInLevel2}');
    final energyControl = find.bySemanticsLabel('${t.checkInEnergy} ${t.checkInLevel4}');
    final saveDay = find.byKey(const ValueKey('period-save-day'));
    final pagePosition = tester.state<ScrollableState>(scrollable).position;

    Future<void> reveal(Finder target) async {
      while (target.evaluate().isEmpty && pagePosition.pixels < pagePosition.maxScrollExtent) {
        pagePosition.jumpTo(
          (pagePosition.pixels + tester.view.physicalSize.height / tester.view.devicePixelRatio * .75).clamp(
            0.0,
            pagePosition.maxScrollExtent,
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(target, findsOneWidget);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
    }

    await reveal(sleepControl);
    await tester.tap(sleepControl);
    await reveal(energyControl);
    await tester.tap(energyControl);
    await reveal(saveDay);
    await tester.tap(saveDay);
    await tester.pumpAndSettle();

    expect(fit.localPeriodDayLog(date)?.sleep, 2);
    expect(fit.localPeriodDayLog(date)?.energy, 4);
    expect(workout.sleep, 1);
    expect(workout.energy, 5);

    await reveal(sleepControl);
    await tester.tap(sleepControl);
    await reveal(saveDay);
    await tester.tap(saveDay);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 401));

    expect(fit.localPeriodDayLog(date)?.sleep, isNull);
    expect(fit.localPeriodDayLog(date)?.energy, 4);
    expect(workout.sleep, 1);
    expect(workout.energy, 5);
  });

  testWidgets('flow, clots, and pain can be logged with zero distinct from not recorded', (tester) async {
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day);
    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();

    final flowHeavy = find.byKey(const ValueKey('period-flow-heavy'));
    await reveal(tester, flowHeavy);
    await tester.tap(flowHeavy);
    await tester.pumpAndSettle();
    final clotsMedium = find.byKey(const ValueKey('period-clots-medium'));
    await reveal(tester, clotsMedium);
    await tester.tap(clotsMedium);
    await tester.pumpAndSettle();

    final painSlider = find.byKey(const ValueKey('period-pain-slider'));
    await reveal(tester, painSlider);
    var sliderRect = tester.getRect(painSlider);
    await tester.tapAt(Offset(sliderRect.right - 12, sliderRect.center.dy));
    await tester.pumpAndSettle();
    sliderRect = tester.getRect(painSlider);
    await tester.tapAt(Offset(sliderRect.left + 12, sliderRect.center.dy));
    await tester.pumpAndSettle();

    final saveDay = find.byKey(const ValueKey('period-save-day'));
    await reveal(tester, saveDay);
    await tester.tap(saveDay);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 401));

    final log = fit.localPeriodDayLog(date)!;
    expect(log.flow, PeriodFlow.heavy);
    expect(log.clotLevel, PeriodClotLevel.medium);
    expect(log.painLevel, 0);

    final clearPain = find.byKey(const ValueKey('period-pain-not-recorded'));
    await reveal(tester, clearPain);
    await tester.tap(clearPain);
    await reveal(tester, saveDay);
    await tester.tap(saveDay);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 401));
    expect(fit.localPeriodDayLog(date)?.painLevel, isNull);
  });

  testWidgets('logging a product event on a past day asks for its time', (tester) async {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));
    final dayKey =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();

    final day = find.byKey(ValueKey('period-day-$dayKey'));
    await reveal(tester, day);
    await tester.tap(day);
    await tester.pumpAndSettle();

    final additionalDetails = find.byKey(const ValueKey('period-additional-details'));
    await reveal(tester, additionalDetails);
    await tester.tap(additionalDetails);
    await tester.pumpAndSettle();

    final productPicker = find.byKey(const ValueKey('period-product-picker'));
    await reveal(tester, productPicker);
    await tester.tap(productPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.periodProductPad).last);
    await tester.pumpAndSettle();

    final checkProduct = find.byKey(const ValueKey('period-product-check'));
    await reveal(tester, checkProduct);
    await tester.tap(checkProduct);
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
  });

  testWidgets('product fullness examples preserve recorded zero separately from missing', (tester) async {
    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();

    final additionalDetails = find.byKey(const ValueKey('period-additional-details'));
    await reveal(tester, additionalDetails);
    await tester.tap(additionalDetails);
    await tester.pumpAndSettle();

    final productPicker = find.byKey(const ValueKey('period-product-picker'));
    await reveal(tester, productPicker);
    await tester.tap(productPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.periodProductPad).last);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('period-product-evidence')), findsOneWidget);
    final illustration = find.byKey(const ValueKey('period-product-fullness-illustration'));
    final zeroAnchor = find.byKey(const ValueKey('period-product-fullness-anchor-0'));
    final recordFullness = find.byKey(const ValueKey('period-product-record-fullness'));
    await reveal(tester, illustration);
    expect(find.byKey(const ValueKey('period-product-fullness-scale')), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) => widget is Tooltip && widget.message == t.periodProductFullness(50)),
      findsOneWidget,
    );

    await tester.ensureVisible(zeroAnchor);
    await tester.tap(zeroAnchor);
    await tester.pumpAndSettle();

    expect(tester.widget<CheckboxListTile>(recordFullness).value, isTrue);
    final slider = tester.widget<Slider>(find.byKey(const ValueKey('period-product-fullness-slider')));
    expect(slider.value, 0);
    expect(
      find.descendant(of: illustration, matching: find.bySemanticsLabel(t.periodProductFullness(0))),
      findsOneWidget,
    );

    await tester.tap(recordFullness);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: illustration, matching: find.bySemanticsLabel(t.periodNotRecorded)),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('period-product-fullness-slider')), findsNothing);
  });

  testWidgets('product profile measurements are snapshotted and stop use remains distinct', (tester) async {
    fit.periodTrackingEnabled = true;
    final date = DateTime.now();
    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).first;
    final pagePosition = tester.state<ScrollableState>(scrollable).position;
    final viewportHeight = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    Future<void> reveal(Finder target) async {
      while (target.evaluate().isEmpty && pagePosition.pixels < pagePosition.maxScrollExtent) {
        pagePosition.jumpTo(
          (pagePosition.pixels + viewportHeight * .75).clamp(0.0, pagePosition.maxScrollExtent),
        );
        await tester.pumpAndSettle();
      }
      expect(target, findsOneWidget);
      final rect = tester.getRect(target);
      final delta = rect.bottom > viewportHeight
          ? rect.bottom - viewportHeight + 16
          : rect.top < 0
          ? rect.top - 16
          : 0.0;
      pagePosition.jumpTo((pagePosition.pixels + delta).clamp(0.0, pagePosition.maxScrollExtent));
      await tester.pumpAndSettle();
    }

    final additionalDetails = find.byKey(const ValueKey('period-additional-details'));
    await reveal(additionalDetails);
    await tester.tap(additionalDetails);
    await tester.pumpAndSettle();

    final productPicker = find.byKey(const ValueKey('period-product-picker'));
    await reveal(productPicker);
    await tester.tap(productPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.periodProductCup).last);
    await tester.pumpAndSettle();

    final addProfile = find.byKey(const ValueKey('period-product-add-profile'));
    await reveal(addProfile);
    await tester.tap(addProfile);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('period-product-profile-name')), 'Daily cup');
    await tester.enterText(find.byKey(const ValueKey('period-product-profile-capacity')), '٣٠');
    await tester.pumpAndSettle();
    final profileSave = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(FilledButton, t.save),
    );
    expect(profileSave, findsOneWidget);
    expect(tester.widget<FilledButton>(profileSave).onPressed, isNotNull);
    await tester.tap(profileSave);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(fit.periodProductProfiles, hasLength(1));

    await reveal(find.byKey(const ValueKey('period-product-record-fullness')));
    await tester.tap(find.byKey(const ValueKey('period-product-record-fullness')));
    await tester.pumpAndSettle();
    await reveal(find.byKey(const ValueKey('period-product-change')));
    await tester.tap(find.byKey(const ValueKey('period-product-change')));
    await tester.pumpAndSettle();
    await reveal(find.byKey(const ValueKey('period-product-stop')));
    await tester.tap(find.byKey(const ValueKey('period-product-stop')));
    await tester.pumpAndSettle();

    expect(find.textContaining(t.periodProductStopped), findsOneWidget);
    final saveDay = find.byKey(const ValueKey('period-save-day'));
    await reveal(saveDay);
    await tester.tap(saveDay);
    await tester.pumpAndSettle();

    final log = fit.localPeriodDayLog(date)!;
    expect(log.product, isNull);
    expect(log.productEvents, hasLength(2));
    expect(log.productEvents.first.action, PeriodProductAction.changed);
    expect(log.productEvents.first.profileName, 'Daily cup');
    expect(log.productEvents.first.capacityMl, 30);
    expect(log.productEvents.first.fullnessPercent, 0);
    expect(log.productEvents.last.action, PeriodProductAction.stopped);
    expect(log.productEvents.last.profileId, log.productEvents.first.profileId);
    expect(log.productEvents.last.fullnessPercent, isNull);
  });

  test('product timer settings load old period data and round-trip independently', () {
    fit.loadPeriod({'on': true, 'log': []});
    expect(fit.periodProductRemindersEnabled, isFalse);
    expect(fit.periodProductReminderLeadMinutes, 30);
    expect(fit.periodProductFallbackIntervalMinutes, isNull);

    fit.periodProductRemindersEnabled = true;
    fit.periodProductReminderLeadMinutes = 15;
    fit.periodProductFallbackIntervalMinutes = 120;
    final saved = fit.periodJson();
    fit.loadPeriod(saved);

    expect(fit.periodProductRemindersEnabled, isTrue);
    expect(fit.periodProductReminderLeadMinutes, 15);
    expect(fit.periodProductFallbackIntervalMinutes, 120);
  });

  testWidgets('same-day product switches keep each selected profile on its own event', (tester) async {
    fit.periodTrackingEnabled = true;
    fit.savePeriodProductProfile(
      const PeriodProductProfile(
        id: 'pad-profile',
        product: PeriodProduct.pad,
        name: 'Daily pad',
        absorbency: PeriodProductAbsorbency.regular,
      ),
    );
    fit.savePeriodProductProfile(
      const PeriodProductProfile(
        id: 'cup-profile',
        product: PeriodProduct.cup,
        name: 'Daily cup',
        capacityMl: 30,
      ),
    );

    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();
    final additionalDetails = find.byKey(const ValueKey('period-additional-details'));
    await reveal(tester, additionalDetails);
    await tester.tap(additionalDetails);
    await tester.pumpAndSettle();

    final productPicker = find.byKey(const ValueKey('period-product-picker'));
    await reveal(tester, productPicker);
    await tester.tap(productPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.periodProductPad).last);
    await tester.pumpAndSettle();
    final profilePicker = find.byKey(const ValueKey('period-product-profile-picker'));
    await reveal(tester, profilePicker);
    await tester.tap(profilePicker);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Daily pad').last);
    await tester.pumpAndSettle();
    final checkProduct = find.byKey(const ValueKey('period-product-check'));
    await reveal(tester, checkProduct);
    await tester.tap(checkProduct);
    await tester.pumpAndSettle();

    await reveal(tester, productPicker);
    await tester.tap(productPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.periodProductCup).last);
    await tester.pumpAndSettle();
    await reveal(tester, profilePicker);
    await tester.tap(profilePicker);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Daily cup').last);
    await tester.pumpAndSettle();
    final changeProduct = find.byKey(const ValueKey('period-product-change'));
    await reveal(tester, changeProduct);
    await tester.tap(changeProduct);
    await tester.pumpAndSettle();

    final saveDay = find.byKey(const ValueKey('period-save-day'));
    await reveal(tester, saveDay);
    await tester.tap(saveDay);
    await tester.pumpAndSettle();

    final events = fit.localPeriodDayLog(DateTime.now())!.productEvents;
    final padEvent = events.singleWhere((event) => event.product == PeriodProduct.pad);
    final cupEvent = events.singleWhere((event) => event.product == PeriodProduct.cup);
    expect(padEvent.profileId, 'pad-profile');
    expect(padEvent.profileName, 'Daily pad');
    expect(padEvent.action, PeriodProductAction.checked);
    expect(cupEvent.profileId, 'cup-profile');
    expect(cupEvent.profileName, 'Daily cup');
    expect(cupEvent.capacityMl, 30);
    expect(cupEvent.action, PeriodProductAction.changed);
  });

  testWidgets('editing and deleting product events preserves and removes linked observations', (
    tester,
  ) async {
    fit.periodTrackingEnabled = true;
    final today = DateTime.now();
    final date = DateTime(today.year, today.month, today.day);
    fit.savePeriodDayLog(
      PeriodDayLog(
        id: 'event-editor-day',
        date: date,
        product: PeriodProduct.cup,
        productEvents: [
          PeriodProductEvent(
            id: 'pad-event',
            at: date.add(const Duration(hours: 8)),
            product: PeriodProduct.pad,
            action: PeriodProductAction.checked,
            profileId: 'pad-profile',
            profileName: 'Daily pad',
            absorbency: PeriodProductAbsorbency.regular,
          ),
          PeriodProductEvent(
            id: 'cup-event',
            at: date.add(const Duration(hours: 12)),
            product: PeriodProduct.cup,
            action: PeriodProductAction.changed,
            profileId: 'cup-profile',
            profileName: 'Daily cup',
            capacityMl: 30,
          ),
        ],
        productObservations: const [
          PeriodMethodObservation(
            id: 'pad-observation',
            eventId: 'pad-event',
            methodId: 'mp_sap_c',
            methodVersion: '3',
            inputs: {'recordedValue': 0},
          ),
          PeriodMethodObservation(
            id: 'cup-observation',
            eventId: 'cup-event',
            methodId: 'mp_sap_c',
            methodVersion: '3',
            inputs: {'recordedValue': 1},
          ),
        ],
      ),
    );

    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();
    final additionalDetails = find.byKey(const ValueKey('period-additional-details'));
    await reveal(tester, additionalDetails);
    await tester.tap(additionalDetails);
    await tester.pumpAndSettle();

    final editEvent = find.byKey(const ValueKey('period-product-event-edit-pad-event'));
    await reveal(tester, editEvent);
    await tester.tap(editEvent);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<PeriodProductAction>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.periodProductChanged).last);
    await tester.pumpAndSettle();
    final editSave = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(FilledButton, t.save),
    );
    await tester.tap(editSave);
    await tester.pumpAndSettle();

    final deleteEvent = find.byKey(const ValueKey('period-product-event-delete-cup-event'));
    await reveal(tester, deleteEvent);
    await tester.tap(deleteEvent);
    await tester.pumpAndSettle();
    final saveDay = find.byKey(const ValueKey('period-save-day'));
    await reveal(tester, saveDay);
    await tester.tap(saveDay);
    await tester.pumpAndSettle();

    final saved = fit.localPeriodDayLog(date)!;
    expect(saved.productEvents, hasLength(1));
    expect(saved.productEvents.single.id, 'pad-event');
    expect(saved.productEvents.single.action, PeriodProductAction.changed);
    expect(saved.productEvents.single.product, PeriodProduct.pad);
    expect(saved.productEvents.single.profileName, 'Daily pad');
    expect(saved.productObservations.map((observation) => observation.id), ['pad-observation']);
  });

  testWidgets('product timer card exposes reminder and manual fallback settings', (tester) async {
    fit.periodTrackingEnabled = true;
    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();

    final card = find.byKey(const ValueKey('period-product-timer-card'));
    final scrollable = find.byType(Scrollable).first;
    final pagePosition = tester.state<ScrollableState>(scrollable).position;
    Future<void> reveal(Finder target) async {
      while (target.evaluate().isEmpty && pagePosition.pixels < pagePosition.maxScrollExtent) {
        pagePosition.jumpTo(
          (pagePosition.pixels + tester.view.physicalSize.height / tester.view.devicePixelRatio * .75).clamp(
            0.0,
            pagePosition.maxScrollExtent,
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(target, findsOneWidget);
      final rect = tester.getRect(target);
      final viewportHeight = tester.view.physicalSize.height / tester.view.devicePixelRatio;
      final delta = rect.bottom > viewportHeight
          ? rect.bottom - viewportHeight + 16
          : rect.top < 0
          ? rect.top - 16
          : 0.0;
      pagePosition.jumpTo((pagePosition.pixels + delta).clamp(0.0, pagePosition.maxScrollExtent));
      await tester.pumpAndSettle();
    }

    await reveal(card);
    expect(find.text(t.periodProductTimerNone), findsOneWidget);
    expect(find.text(t.periodProductTimerCaveat), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('period-product-reminder-switch')));
    await tester.pumpAndSettle();
    expect(fit.periodProductRemindersEnabled, isTrue);

    await reveal(find.byKey(const ValueKey('period-product-reminder-lead')));
    await tester.tap(find.byKey(const ValueKey('period-product-reminder-lead')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.periodProductMinutes(15)).last);
    await tester.pumpAndSettle();
    expect(fit.periodProductReminderLeadMinutes, 15);

    await reveal(find.byKey(const ValueKey('period-product-manual-interval')));
    await tester.tap(find.byKey(const ValueKey('period-product-manual-interval')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.periodProductHours(2)).last);
    await tester.pumpAndSettle();
    expect(fit.periodProductFallbackIntervalMinutes, 120);
  });

  testWidgets('period insights show empty state and announce logged calendar details', (tester) async {
    fit.periodTrackingEnabled = true;
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day);
    fit.savePeriodDayLog(PeriodDayLog(id: 'daily-rating', date: date, energy: 3));

    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();

    final dayCell = find.byKey(
      ValueKey(
        'period-day-${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      ),
    );
    await tester.ensureVisible(dayCell);
    final tooltip = find.ancestor(of: dayCell, matching: find.byType(Tooltip));
    expect(tester.widget<Tooltip>(tooltip).message, contains(t.periodLegendDetails));

    final insightsCard = find.byKey(const ValueKey('period-insights-card'));
    await reveal(tester, insightsCard);
    expect(find.text(t.periodInsightsNoData), findsOneWidget);
    expect(find.text(t.periodInsightsUnassigned(1, 0)), findsOneWidget);
  });

  testWidgets('period insights separate daily ratings from workout session values', (tester) async {
    fit.periodTrackingEnabled = true;
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day);
    fit.periodEntries.add(
      PeriodEntry(id: 'cycle', startDate: date, endDate: date.add(const Duration(days: 4)), cycleLength: 28),
    );
    fit.savePeriodDayLog(
      PeriodDayLog(id: 'daily-rating', date: date, energy: 4, sleep: 2, trainingReadiness: 3),
    );
    fit.sessions.add(
      LoggedSession(date.add(const Duration(hours: 9)), 60 * 60, const [], energy: 2, sleep: 5),
    );

    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();
    final insightsCard = find.byKey(const ValueKey('period-insights-card'));
    await reveal(tester, insightsCard);

    expect(find.text(t.periodInsightsPhaseHeader(t.periodPhaseMenstrual)), findsOneWidget);
    expect(find.text(t.periodInsightsDailyTitle), findsOneWidget);
    expect(find.text(t.periodInsightsMetric(t.checkInEnergy, '4.0', 1)), findsOneWidget);
    expect(find.text(t.periodInsightsMetric(t.periodTrainingReadiness, '3.0', 1)), findsOneWidget);
    expect(find.text(t.periodInsightsMetric(t.checkInEnergy, '2.0', 1)), findsOneWidget);
    expect(find.text(t.periodInsightsMetric(t.checkInSleep, '2.0', 1)), findsOneWidget);
    expect(find.text(t.periodInsightsMetric(t.checkInSleep, '5.0', 1)), findsOneWidget);
    expect(find.text(t.periodInsightsSessions(1)), findsOneWidget);
    expect(find.text(t.periodInsightsSmallSample), findsNWidgets(2));
    expect(find.text(t.periodInsightsDisclaimer), findsOneWidget);
  });

  testWidgets('training readiness is an optional self-rating saved with the day', (tester) async {
    fit.periodTrackingEnabled = true;
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day);

    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();

    final option = find.byKey(const ValueKey('period-training-readiness-option-4'));
    await reveal(tester, option);
    await tester.tap(option);
    await tester.pumpAndSettle();
    final saveButton = find.byKey(const ValueKey('period-save-day'));
    await reveal(tester, saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(fit.localPeriodDayLog(date)?.trainingReadiness, 4);
  });

  testWidgets('cycle timeline orders product events and separates daily details', (tester) async {
    fit.periodTrackingEnabled = true;
    fit.periodForecastEnabled = true;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final cycleStarts = [
      today.subtract(const Duration(days: 60)),
      today.subtract(const Duration(days: 32)),
      today.subtract(const Duration(days: 4)),
    ];
    fit.periodEntries.addAll([
      for (final (index, start) in cycleStarts.indexed)
        PeriodEntry(
          id: 'timeline-cycle-$index',
          startDate: start,
          endDate: start.add(const Duration(days: 4)),
          cycleLength: 28,
        ),
    ]);
    final logDate = cycleStarts.last.add(const Duration(days: 1));
    fit.periodDayLogs.add(
      PeriodDayLog(
        id: 'timeline-day',
        date: logDate,
        flow: PeriodFlow.light,
        trainingReadiness: 4,
        productEvents: [
          PeriodProductEvent(
            id: 'timeline-later',
            at: logDate.add(const Duration(hours: 18)),
            product: PeriodProduct.cup,
            action: PeriodProductAction.stopped,
            profileName: 'Everyday cup',
          ),
          PeriodProductEvent(
            id: 'timeline-earlier',
            at: logDate.add(const Duration(hours: 8)),
            product: PeriodProduct.cup,
            action: PeriodProductAction.changed,
            profileName: 'Everyday cup',
            fullnessPercent: 0,
          ),
        ],
      ),
    );

    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pumpAndSettle();
    final timeline = find.byKey(const ValueKey('period-cycle-timeline'));
    await tester.ensureVisible(timeline);
    await tester.pumpAndSettle();

    final earlier = find.descendant(
      of: timeline,
      matching: find.byKey(const ValueKey('period-cycle-event-timeline-earlier')),
    );
    final later = find.descendant(
      of: timeline,
      matching: find.byKey(const ValueKey('period-cycle-event-timeline-later')),
    );
    expect(earlier, findsOneWidget);
    expect(later, findsOneWidget);
    expect(tester.getTopLeft(earlier).dy, lessThan(tester.getTopLeft(later).dy));
    expect(
      find.descendant(of: timeline, matching: find.textContaining('${t.periodFlow}: ${t.periodFlowLight}')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: timeline, matching: find.textContaining('${t.periodTrainingReadiness}: 4/5')),
      findsOneWidget,
    );
    expect(find.descendant(of: timeline, matching: find.text(t.periodLegendLogged)), findsWidgets);
    expect(
      find.descendant(of: timeline, matching: find.textContaining(t.periodLegendProjected)),
      findsWidgets,
    );
    expect(find.descendant(of: earlier, matching: find.text(t.periodProductFullness(0))), findsOneWidget);
  });
}
