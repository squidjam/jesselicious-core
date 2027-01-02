import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/period.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
  });

  test('period tracking requires persisted consent and withdrawal disables sharing', () {
    fit.setPeriodTrackingEnabled(true);
    expect(fit.periodTrackingEnabled, isFalse);
    expect(fit.periodDataConsent, isFalse);

    fit.enablePeriodTrackingWithConsent();
    fit.hcPeriodsRead = true;
    fit.hcPeriodsWrite = true;
    fit.persistNow();

    fit.loadPeriod(fit.periodJson());
    expect(fit.periodTrackingEnabled, isTrue);
    expect(fit.periodDataConsent, isTrue);

    fit.setPeriodTrackingEnabled(false);
    expect(fit.periodTrackingEnabled, isFalse);
    expect(fit.periodDataConsent, isFalse);
    expect(fit.hcPeriodsRead, isFalse);
    expect(fit.hcPeriodsWrite, isFalse);
  });

  test('legacy enabled period records require fresh consent without losing data', () {
    final entry = PeriodEntry(id: 'legacy', startDate: DateTime(2026, 12, 1));
    fit.loadPeriod({
      'on': true,
      'log': [entry.toJson()],
    });

    expect(fit.periodDataConsent, isFalse);
    expect(fit.periodTrackingEnabled, isFalse);
    expect(fit.periodEntries.map((item) => item.id), ['legacy']);
  });

  test('local export excludes workouts, imported records, and source metadata', () {
    fit.addPeriodEntry(startDate: DateTime(2026, 12, 1), endDate: DateTime(2026, 12, 5));
    fit.periodEntries.add(PeriodEntry(id: 'hc-period-imported', startDate: DateTime(2026, 11, 1)));
    fit.periodDayLogs
      ..add(
        PeriodDayLog(
          id: 'local-day',
          date: DateTime(2026, 12, 2),
          painLevel: 0,
          sourceRecordId: 'local-metadata',
        ),
      )
      ..add(
        PeriodDayLog(
          id: 'hc-day',
          date: DateTime(2026, 12, 2),
          source: PeriodDayLogSource.healthConnect,
          sourceRecordId: 'external-record',
        ),
      );
    fit.sessions.add(LoggedSession(DateTime(2026, 12, 2), 1800, const []));

    final raw = fit.exportPeriodHistoryJson(exportedAt: DateTime.utc(2026, 12, 31));
    final exported = jsonDecode(raw) as Map<String, dynamic>;

    expect(exported['format'], 'jesselicious.period-history');
    expect(exported['version'], 1);
    expect(exported['exportedAt'], '2026-12-31T00:00:00.000Z');
    expect((exported['cycles'] as List), hasLength(1));
    expect((exported['daily'] as List), hasLength(1));
    expect(exported.containsKey('sessions'), isFalse);
    expect(raw, isNot(contains('external-record')));
    expect(raw, isNot(contains('local-metadata')));
  });

  test('deleting period data preserves workouts and imported records', () {
    fit.enablePeriodTrackingWithConsent();
    fit.hcPeriodsRead = true;
    fit.hcPeriodsWrite = true;
    fit.addPeriodEntry(startDate: DateTime(2026, 12, 1), endDate: DateTime(2026, 12, 5));
    fit.periodEntries.add(PeriodEntry(id: 'hc-period-imported', startDate: DateTime(2026, 11, 1)));
    fit.savePeriodDayLog(PeriodDayLog(id: 'local-day', date: DateTime(2026, 12, 2), energy: 4));
    fit.periodDayLogs.add(
      PeriodDayLog(
        id: 'hc-day',
        date: DateTime(2026, 12, 2),
        source: PeriodDayLogSource.healthConnect,
        sourceRecordId: 'external-record',
      ),
    );
    final workout = LoggedSession(DateTime(2026, 12, 2), 1800, const []);
    fit.sessions.add(workout);

    fit.deletePeriodData();

    expect(fit.hasLocalPeriodData, isFalse);
    expect(fit.periodEntries.map((entry) => entry.id), ['hc-period-imported']);
    expect(fit.periodDayLogs.map((entry) => entry.id), ['hc-day']);
    expect(fit.periodTrackingEnabled, isFalse);
    expect(fit.periodDataConsent, isFalse);
    expect(fit.hcPeriodsRead, isFalse);
    expect(fit.hcPeriodsWrite, isFalse);
    expect(fit.sessions, contains(same(workout)));
  });
}
