import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/coaching_evidence.dart';

void main() {
  final reviewedAt = DateTime(2027, 1, 2);

  test('catalog covers every current coaching insight without audit issues', () {
    expect(auditCoachingEvidence(now: reviewedAt), isEmpty);
    for (final kind in const {
      'load',
      'muscle',
      'balance',
      'up',
      'period-performance',
      'period-health',
      'period-products',
    }) {
      expect(coachingEvidenceFor(kind, now: reviewedAt), isNotEmpty, reason: kind);
    }
  });

  test('references require a safe URL, review fingerprint, and fresh review', () {
    final reference = coachingEvidenceCatalog.first;
    expect(reference.isSafeAndCurrent(reviewedAt), isTrue);
    expect(reference.isSafeAndCurrent(DateTime(2029, 12, 8)), isFalse);
    expect(Uri.parse(reference.url).scheme, 'https');
  });

  test('evidence lookup isolates unknown insight kinds', () {
    expect(coachingEvidenceFor('unknown', now: reviewedAt), isEmpty);
  });

  test('performance and period health references stay distinct', () {
    final performance = coachingEvidenceFor(
      'period-performance',
      now: reviewedAt,
    ).map((evidence) => evidence.id).toSet();
    final health = coachingEvidenceFor(
      'period-health',
      now: reviewedAt,
    ).map((evidence) => evidence.id).toSet();

    expect(performance, hasLength(3));
    expect(health, hasLength(6));
    expect(performance.intersection(health), isEmpty);
  });

  test('period product evidence stays specific to athlete bleeding context', () {
    final productEvidence = coachingEvidenceFor('period-products', now: reviewedAt);

    expect(productEvidence, hasLength(3));
    expect(
      productEvidence.map((evidence) => evidence.id),
      containsAll([
        'athlete-heavy-bleeding-prevalence-2016',
        'rugby-menstruation-performance-2020',
        'athlete-menstrual-blood-loss-iron-2025',
      ]),
    );
  });
}
