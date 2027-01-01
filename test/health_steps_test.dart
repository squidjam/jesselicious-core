import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/day_clock.dart' show dayCutoffHour, todayDate;
import 'package:jesselicious/services/health_steps.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  test('Android includes the entire calendar day for daily step records', () {
    final day = DateTime(2026, 10, 31, 11, 30);

    expect(HealthSteps.stepQueryRange(day), [
      DateTime(2026, 10, 31).millisecondsSinceEpoch,
      DateTime(2026, 11, 1).millisecondsSinceEpoch,
    ]);
  });

  test('iOS caps the current day and keeps past days intact', () {
    final now = DateTime(2026, 11, 1, 11, 30);
    final previousDay = DateTime(2026, 10, 31);
    final today = DateTime(2026, 11, 1);

    expect(HealthSteps.stepQueryRange(today, cutoff: now), [
      today.millisecondsSinceEpoch,
      now.millisecondsSinceEpoch,
    ]);
    expect(HealthSteps.stepQueryRange(previousDay, cutoff: now), [
      previousDay.millisecondsSinceEpoch,
      today.millisecondsSinceEpoch,
    ]);
  });

  test('step state follows the logical today and seven-day range', () {
    final previousCutoff = dayCutoffHour;
    addTearDown(() {
      dayCutoffHour = previousCutoff;
      fit.stepsByDay.clear();
    });

    final now = DateTime.now();
    dayCutoffHour = now.hour < 23 ? now.hour + 1 : 23;
    final today = todayDate();
    String key(DateTime day) =>
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    fit.stepsByDay
      ..clear()
      ..[key(today)] = 9876;

    expect(fit.stepsToday, 9876);
    expect(fit.stepsWeekDays, [for (var i = 6; i >= 0; i--) shiftDays(today, -i)]);
  });
}
