import 'package:flutter_test/flutter_test.dart';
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
}
