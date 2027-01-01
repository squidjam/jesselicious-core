import 'package:jesselicious_contracts/journal_insights.dart';
import 'package:test/test.dart';

void main() {
  test('request retains a snapshot of its derived daily inputs', () {
    final days = [
      JournalPerformanceDay(
        date: DateTime(2026, 3, 2),
        sets: 4,
        volumeKg: 250,
        mood: 4,
        periodDay: false,
      ),
    ];

    final request = JournalInsightsRequest(through: DateTime(2026, 3, 2), days: days);
    days.clear();

    expect(request.days, hasLength(1));
    expect(request.days.single.mood, 4);
    expect(request.days.single.periodDay, isFalse);
  });
}
