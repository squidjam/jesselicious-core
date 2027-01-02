import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/coaching_evidence.dart';

void main() {
  final reviewedAt = DateTime(2027, 1, 2);

  test('catalog covers every current coaching insight without audit issues', () {
    expect(auditCoachingEvidence(now: reviewedAt), isEmpty);
    for (final kind in const {'load', 'muscle', 'balance', 'up', 'period'}) {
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
}
