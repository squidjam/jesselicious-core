import 'package:jesselicious_training/coaching_evidence.dart';
import 'package:jesselicious_training/progression.dart';
import 'package:test/test.dart';

void main() {
  group('progression rule contract', () {
    test('retains the compact persisted keys and reads legacy defaults', () {
      const rule = ProgressRule(kind: ProgressKind.double, low: 6, high: 10, sets: 4, maxSets: 6, fails: 2, deloadPct: 15);

      expect(rule.toJson(), {'k': 2, 'lo': 6, 'hi': 10, 's': 4, 'ms': 6, 'f': 2, 'd': 15});
      expect(ProgressRule.fromJson(rule.toJson()).toJson(), rule.toJson());
      expect(ProgressRule.fromJson({}).kind, ProgressKind.linear);
    });

    test('keeps bounded rule settings and reports range-based rules', () {
      final rule = const ProgressRule(kind: ProgressKind.double).copyWith(low: 0, high: 80, sets: 20, fails: 0, deloadPct: 50);

      expect(rule.low, 1);
      expect(rule.high, 60);
      expect(rule.sets, 10);
      expect(rule.maxSets, 11);
      expect(rule.fails, 1);
      expect(rule.deloadPct, 30);
      expect(rule.usesRange, isTrue);
    });

    test('adds wave and set-scheme settings without changing legacy enum values', () {
      expect(ProgressKind.manual.index, 0);
      expect(ProgressKind.amrap.index, 4);
      expect(ProgressKind.wave.index, 5);

      const rule = ProgressRule(
        kind: ProgressKind.wave,
        scheme: SetScheme.pyramid,
        maxRpe: 9,
        dropPct: 15,
        tm: 100,
        since: 1234,
        extra: 2,
      );
      expect(ProgressRule.fromJson(rule.toJson()).toJson(), rule.toJson());
      expect(ProgressRule.fromJson({'k': 4}).kind, ProgressKind.amrap);
      expect(ProgressRule.fromJson({'k': 4}).activeScheme, SetScheme.straight);
    });

    test('bounds effort, scheme, and wave values', () {
      final rule = const ProgressRule().copyWith(
        maxRpe: 11,
        dropPct: 40,
        tm: -5,
        extra: 9,
      );

      expect(rule.maxRpe, 9.5);
      expect(rule.dropPct, 25);
      expect(rule.tm, 0);
      expect(rule.extra, 5);
      expect(const ProgressRule(kind: ProgressKind.volume).allowsScheme, isFalse);
      expect(const ProgressRule(kind: ProgressKind.double, scheme: SetScheme.pyramid).activeScheme, SetScheme.pyramid);
    });
  });

  group('portable progression prescriptions', () {
    double round(double value) => (value / 2.5).round() * 2.5;

    test('top set and pyramid schemes produce predictable back-off targets', () {
      final topSet = progressionScheme(
        rule: const ProgressRule(kind: ProgressKind.linear, scheme: SetScheme.topSet, dropPct: 10),
        topWeight: 100,
        reps: 8,
        count: 3,
        lighterBy: (top, pct) => round(top * (100 - pct) / 100),
      );
      expect(topSet.map((set) => (set.reps, set.weight)).toList(), [(8, 100), (8, 90), (8, 90)]);

      final pyramid = progressionScheme(
        rule: const ProgressRule(kind: ProgressKind.double, scheme: SetScheme.pyramid, dropPct: 10),
        topWeight: 100,
        reps: 8,
        count: 3,
        lighterBy: (top, pct) => round(top * (100 - pct) / 100),
      );
      expect(pyramid.map((set) => (set.reps, set.weight)).toList(), [(8, 100), (10, 90), (12, 80)]);
    });

    test('wave plans include the week target and optional back-off sets', () {
      final week = waveTargets(week: 2, trainingMax: 100, extra: 2, roundWeight: round);

      expect(week.map((set) => (set.reps, set.weight, set.amrap)).toList(), [
        (5, 75.0, false),
        (3, 85.0, false),
        (1, 95.0, true),
        (5, 75.0, false),
        (5, 75.0, false),
      ]);
      expect(waveTargets(week: 3, trainingMax: 100, extra: 2, roundWeight: round), hasLength(3));
    });

    test('wave cycle only rolls after four sessions and deloads on a missed top set', () {
      final rule = const ProgressRule(kind: ProgressKind.wave, tm: 100, since: 0);
      final passing = [
        WaveHistoryEntry(1, [5, 5, 5]),
        WaveHistoryEntry(2, [3, 3, 3]),
        WaveHistoryEntry(3, [5, 3, 1]),
        WaveHistoryEntry(4, [5, 5, 5]),
      ];
      final partial = calculateWaveCycle(
        rule: rule,
        history: passing.take(2),
        step: 2.5,
        suggestedTrainingMax: 0,
        roundDeload: round,
      )!;
      expect(partial.week, 2);
      expect(partial.rolled, isFalse);

      final passed = calculateWaveCycle(
        rule: rule,
        history: passing,
        step: 2.5,
        suggestedTrainingMax: 0,
        roundDeload: round,
      )!;
      expect(passed.trainingMax, 102.5);
      expect(passed.since, 4);
      expect(passed.week, 0);
      expect(passed.rolled, isTrue);

      final missed = calculateWaveCycle(
        rule: rule,
        history: [...passing.take(2), WaveHistoryEntry(3, [5, 3, 0]), passing.last],
        step: 2.5,
        suggestedTrainingMax: 0,
        roundDeload: round,
      )!;
      expect(missed.trainingMax, 90);
      expect(missed.since, 4);
    });
  });

  group('coaching evidence policy', () {
    final reviewedAt = DateTime(2027, 1, 2);

    test('catalog covers the current coaching categories without audit issues', () {
      expect(auditCoachingEvidence(now: reviewedAt), isEmpty);
      for (final kind in const {'load', 'muscle', 'balance', 'up', 'period-performance', 'period-health', 'period-products'}) {
        expect(coachingEvidenceFor(kind, now: reviewedAt), isNotEmpty, reason: kind);
      }
    });

    test('only current HTTPS references are returned', () {
      final reference = coachingEvidenceCatalog.first;
      expect(reference.isSafeAndCurrent(reviewedAt), isTrue);
      expect(reference.isSafeAndCurrent(DateTime(2029, 12, 8)), isFalse);
      expect(Uri.parse(reference.url).scheme, 'https');
      expect(coachingEvidenceFor('unknown', now: reviewedAt), isEmpty);
    });

    test('performance and period health references stay distinct', () {
      final performance = coachingEvidenceFor('period-performance', now: reviewedAt)
          .map((evidence) => evidence.id)
          .toSet();
      final health = coachingEvidenceFor('period-health', now: reviewedAt)
          .map((evidence) => evidence.id)
          .toSet();

      expect(performance, hasLength(3));
      expect(health, hasLength(6));
      expect(performance.intersection(health), isEmpty);
    });

    test('period product evidence covers athlete bleeding context', () {
      expect(coachingEvidenceFor('period-products', now: reviewedAt), hasLength(3));
    });
  });
}
