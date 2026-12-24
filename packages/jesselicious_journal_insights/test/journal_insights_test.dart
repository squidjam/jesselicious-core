import 'package:jesselicious_contracts/journal_insights.dart';
import 'package:jesselicious_journal_insights/journal_insights.dart';
import 'package:test/test.dart';

void main() {
  const analyzer = JournalInsightsAnalyzer();

  test('compares only matching training days with enough data in both score groups', () {
    final start = DateTime(2026, 3, 1);
    final days = [
      for (var index = 0; index < 6; index++)
        JournalPerformanceDay(
          date: start.add(Duration(days: index, hours: 12)),
          sets: 2,
          volumeKg: index < 3 ? 100 : 200,
          mood: index < 3 ? 2 : 4,
          energy: index < 3 ? 1 : 5,
          periodDay: false,
        ),
    ];
    days.add(JournalPerformanceDay(
      date: start.add(const Duration(days: 6)),
      sets: 9,
      volumeKg: 900,
      mood: 5,
      periodDay: false,
    ));

    final result = analyzer.analyze(JournalInsightsRequest(
      through: start.add(const Duration(days: 5, hours: 23)),
      windowDays: 6,
      days: days,
    ));

    expect(result.moodComparisons.map((comparison) => comparison.dimension), [
      JournalMoodDimension.mood,
      JournalMoodDimension.energy,
    ]);
    expect(result.moodComparisons.first.lower.days, 3);
    expect(result.moodComparisons.first.lower.volumeKg, 100);
    expect(result.moodComparisons.first.higher.volumeKg, 200);
  });

  test('period summary requires three recorded training days and averages daily volume', () {
    final start = DateTime(2026, 5, 1);
    final result = analyzer.analyze(JournalInsightsRequest(
      through: start.add(const Duration(days: 5)),
      windowDays: 6,
      days: [
        for (var index = 0; index < 6; index++)
          JournalPerformanceDay(
            date: start.add(Duration(days: index)),
            sets: 2,
            volumeKg: index < 3 ? 100 : 200,
            periodDay: index < 3,
          ),
      ],
    ));

    expect(result.periodSummary?.days, 3);
    expect(result.periodSummary?.volumeKg, 100);
    expect(result.periodSummary?.sets, 2);
  });

  test('insufficient data, missing scores, and out-of-window dates produce no conclusions', () {
    final start = DateTime(2026, 7, 1);
    final result = analyzer.analyze(JournalInsightsRequest(
      through: start.add(const Duration(days: 3)),
      windowDays: 3,
      days: [
        for (var index = 0; index < 3; index++)
          JournalPerformanceDay(
            date: start.add(Duration(days: index)),
            sets: 1,
            volumeKg: 10,
            mood: index < 2 ? 2 : null,
            periodDay: index < 2,
          ),
        JournalPerformanceDay(
          date: start,
          sets: 1,
          volumeKg: 10,
          mood: 5,
          periodDay: true,
        ),
      ],
    ));

    expect(result.moodComparisons, isEmpty);
    expect(result.periodSummary, isNull);
  });

  test('request and result lists are immutable snapshots', () {
    final source = <JournalPerformanceDay>[
      JournalPerformanceDay(date: DateTime(2026, 1, 1), sets: 1, volumeKg: 10, periodDay: false),
    ];
    final request = JournalInsightsRequest(through: DateTime(2026, 1, 1), days: source);
    source.clear();

    final result = analyzer.analyze(request);

    expect(request.days, hasLength(1));
    expect(() => request.days.clear(), throwsUnsupportedError);
    expect(() => result.moodComparisons.clear(), throwsUnsupportedError);
  });
}
