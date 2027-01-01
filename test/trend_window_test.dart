import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/day_clock.dart';
import 'package:jesselicious/services/trend_math.dart';

void main() {
  final day = DateTime(2026, 3, 8);
  DateTime at(int date, int hour, [int minute = 0]) => DateTime(2026, 3, date, hour, minute);

  test('logical day preserves midnight and assigns other pre-cutoff times to yesterday', () {
    expect(logicalDayOf(day, cutoffHour: 6), day);
    expect(logicalDayOf(at(8, 0, 1), cutoffHour: 6), DateTime(2026, 3, 7));
    expect(logicalDayOf(at(8, 5, 59), cutoffHour: 6), DateTime(2026, 3, 7));
    expect(logicalDayOf(at(8, 6), cutoffHour: 6), day);
    expect(logicalDayOf(at(8, 5, 59)), DateTime(2026, 3, 8));
  });

  test('trend lower bound compares records by logical day', () {
    final points = [
      (date: at(1, 4), value: 1.0),
      (date: at(1, 6), value: 2.0),
      (date: at(8, 2), value: 3.0),
    ];

    expect(pointsSince(points, 7, at(8, 3), cutoffHour: 6), [points[1], points[2]]);
    expect(pointsSince(points, 7, at(8, 3)), [points[2]]);
    expect(pointsSince(points, 0, at(8, 3)), points);
  });

  test('trend screen defaults use the configured global day cutoff', () {
    final oldCutoff = dayCutoffHour;
    dayCutoffHour = 6;
    addTearDown(() => dayCutoffHour = oldCutoff);
    final points = [
      (date: at(1, 4), value: 1.0),
      (date: at(1, 6), value: 2.0),
      (date: at(8, 2), value: 3.0),
    ];

    expect(pointsSince(points, 7, at(8, 3)), [points[1], points[2]]);
  });

  test('alarm times before the cutoff move into the following logical date', () {
    expect(logicalAtClock(day, 5, 30, cutoffHour: 6), DateTime(2026, 3, 9, 5, 30));
    expect(logicalAtClock(day, 6, 0, cutoffHour: 6), DateTime(2026, 3, 8, 6));
    expect(logicalAtClock(day, 5, 30), DateTime(2026, 3, 8, 5, 30));
  });
}