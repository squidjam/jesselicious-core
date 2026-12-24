enum CoachingEvidenceStrength { consensus, moderate, limited }

class CoachingEvidence {
  const CoachingEvidence({
    required this.id,
    required this.kinds,
    required this.title,
    required this.authorBody,
    required this.published,
    required this.identifier,
    required this.url,
    required this.provenance,
    required this.reviewedOn,
    required this.fingerprint,
    required this.strength,
    required this.limitation,
  });

  final String id;
  final Set<String> kinds;
  final String title;
  final String authorBody;
  final String published;
  final String identifier;
  final String url;
  final String provenance;
  final DateTime reviewedOn;
  final String fingerprint;
  final CoachingEvidenceStrength strength;
  final String limitation;

  bool isSafeAndCurrent(DateTime now) =>
      Uri.tryParse(url)?.scheme == 'https' &&
      Uri.tryParse(url)?.host.isNotEmpty == true &&
      fingerprint.isNotEmpty &&
      !now.isBefore(reviewedOn) &&
      now.difference(reviewedOn) <= const Duration(days: 730);
}

final coachingEvidenceCatalog = <CoachingEvidence>[
  CoachingEvidence(
    id: 'acsm-progression-2009',
    kinds: {'load', 'muscle', 'balance', 'up'},
    title: 'Progression Models in Resistance Training for Healthy Adults',
    authorBody: 'American College of Sports Medicine',
    published: '2009',
    identifier: 'DOI 10.1249/MSS.0b013e3181915670',
    url: 'https://pubmed.ncbi.nlm.nih.gov/19204579/',
    provenance: 'Peer-reviewed position stand indexed by PubMed',
    reviewedOn: DateTime(2026, 12, 8),
    fingerprint: 'acsm:19204579:doi-v1',
    strength: CoachingEvidenceStrength.consensus,
    limitation:
        'Supports gradual, individualized progression in healthy adults. Jesselicious signals are descriptive app rules, not a diagnosis or a personalized prescription.',
  ),
  CoachingEvidence(
    id: 'who-activity-2020',
    kinds: {'muscle', 'balance'},
    title: 'WHO guidelines on physical activity and sedentary behaviour',
    authorBody: 'World Health Organization',
    published: '2020',
    identifier: 'DOI 10.1136/bjsports-2020-102955',
    url: 'https://doi.org/10.1136/bjsports-2020-102955',
    provenance: 'International public-health guideline',
    reviewedOn: DateTime(2026, 12, 8),
    fingerprint: 'who:2020:activity-guideline-v1',
    strength: CoachingEvidenceStrength.consensus,
    limitation:
        'Population guidance does not prove that this app signal is correct for an individual. Recovery, goals, injury history, and personal preference still matter.',
  ),
];

List<CoachingEvidence> coachingEvidenceFor(String kind, {DateTime? now}) {
  final at = now ?? DateTime.now();
  return List.unmodifiable(
    coachingEvidenceCatalog.where((e) => e.kinds.contains(kind) && e.isSafeAndCurrent(at)),
  );
}

List<String> auditCoachingEvidence({DateTime? now}) {
  final at = now ?? DateTime.now();
  final ids = <String>{};
  final fingerprints = <String>{};
  final issues = <String>[];
  for (final evidence in coachingEvidenceCatalog) {
    if (!ids.add(evidence.id)) {
      issues.add('Duplicate evidence id: ${evidence.id}');
    }
    if (!fingerprints.add(evidence.fingerprint)) {
      issues.add('Duplicate evidence fingerprint: ${evidence.fingerprint}');
    }
    final uri = Uri.tryParse(evidence.url);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      issues.add('Unsafe evidence URL: ${evidence.id}');
    }
    if (!evidence.isSafeAndCurrent(at)) {
      issues.add('Stale evidence: ${evidence.id}');
    }
  }
  for (final kind in const {'load', 'muscle', 'balance', 'up'}) {
    if (coachingEvidenceFor(kind, now: at).isEmpty) {
      issues.add('Missing evidence: $kind');
    }
  }
  return issues;
}
