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
      final rule = const ProgressRule().copyWith(low: 0, high: 80, sets: 20, fails: 0, deloadPct: 50);

      expect(rule.low, 1);
      expect(rule.high, 60);
      expect(rule.sets, 10);
      expect(rule.maxSets, 12);
      expect(rule.fails, 1);
      expect(rule.deloadPct, 30);
      expect(rule.usesRange, isTrue);
    });
  });

  group('coaching evidence policy', () {
    final reviewedAt = DateTime(2026, 12, 8);

    test('catalog covers the current coaching categories without audit issues', () {
      expect(auditCoachingEvidence(now: reviewedAt), isEmpty);
      for (final kind in const {'load', 'muscle', 'balance', 'up'}) {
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
  });
}
