import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/health_metrics.dart';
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

  test('mood and period tracking are default-off and persist independently', () {
    expect(fit.moodTrackingEnabled, isFalse);
    expect(fit.periodTrackingEnabled, isFalse);

    fit.setMoodTrackingEnabled(true);
    fit.persistNow();
    fit.setMoodTrackingEnabled(false);
    fit.loadFromStore();
    expect(fit.moodTrackingEnabled, isTrue);
    expect(fit.periodTrackingEnabled, isFalse);

    fit.setPeriodTrackingEnabled(true);
    fit.persistNow();
    fit.setPeriodTrackingEnabled(false);
    fit.loadFromStore();
    expect(fit.moodTrackingEnabled, isTrue);
    expect(fit.periodTrackingEnabled, isTrue);
  });

  test('reset all data revokes mood and period opt-ins and clears entries', () {
    fit.setMoodTrackingEnabled(true);
    fit.setPeriodTrackingEnabled(true);
    fit.addMoodEntry(date: DateTime(2026, 12, 7), mood: 4);
    fit.addPeriodEntry(startDate: DateTime(2026, 12, 1));

    fit.resetAllData();

    expect(fit.moodTrackingEnabled, isFalse);
    expect(fit.periodTrackingEnabled, isFalse);
    expect(fit.moodEntries, isEmpty);
    expect(fit.periodEntries, isEmpty);
  });

  test('period estimates are calendar-based and do not create medical data', () {
    fit.addPeriodEntry(startDate: DateTime(2026, 11, 1), cycleLength: 28);
    expect(fit.nextExpectedPeriod, DateTime(2026, 11, 29));
    expect(fit.fertileWindow, (
      start: DateTime(2026, 11, 10),
      end: DateTime(2026, 11, 16),
    ));
  });

  test('period and low sleep both offer non-blocking slower guidance', () {
    fit.setPeriodTrackingEnabled(true);
    fit.addPeriodEntry(startDate: DateTime.now());
    expect(fit.takeItSlowerHint, contains('Cycle day'));

    fit.removePeriodEntry(fit.lastPeriod!.id);
    fit.setMoodTrackingEnabled(true);
    fit.addMoodEntry(date: DateTime.now(), mood: 3, sleep: 1);
    expect(fit.takeItSlowerHint, contains('Low sleep'));

    fit.moodEntries.clear();
    fit.healthShown.add(HealthMetric.sleep);
    fit.healthByDay[HealthMetric.sleep] = {
      HealthMetrics.dayKey(DateTime.now()): [300.0],
    };
    expect(fit.takeItSlowerHint, contains('Health Connect'));
  });
}
