import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/day_clock.dart' show dayCutoffHour, dayOf;
import 'package:jesselicious/state/fit_state.dart';

void main() {
  setUp(() {
    dayCutoffHour = 0;
    fit.planMoves.clear();
    fit.weeklyPlan.clear();
    fit.planExtras.clear();
    fit.multiPlan = false;
  });

  tearDown(() {
    dayCutoffHour = 0;
    fit.planMoves.clear();
    fit.weeklyPlan.clear();
    fit.planExtras.clear();
    fit.multiPlan = false;
  });

  test('moved plans are looked up against the logical day', () {
    dayCutoffHour = 2;
    final earlyMorning = DateTime(2026, 12, 29, 1, 30);
    final logicalDay = dayOf(earlyMorning);
    final routineId = 'logical-day-routine';
    fit.planMoves[_dayKey(logicalDay)] = [routineId];

    expect(fit.planIdsFor(earlyMorning), [routineId]);
    expect(fit.movedOn(earlyMorning), isTrue);
  });
}

String _dayKey(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';