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
    required this.takeaway,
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
  final String takeaway;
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
    takeaway:
        'Progressive overload supports long-term strength development in healthy adults, but the app signal still needs individual context.',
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
    takeaway:
        'Regular physical activity supports health across the population; personal recovery, preference, and constraints still matter.',
    provenance: 'International public-health guideline',
    reviewedOn: DateTime(2026, 12, 8),
    fingerprint: 'who:2020:activity-guideline-v1',
    strength: CoachingEvidenceStrength.consensus,
    limitation:
        'Population guidance does not prove that this app signal is correct for an individual. Recovery, goals, injury history, and personal preference still matter.',
  ),
  CoachingEvidence(
    id: 'menstrual-cycle-performance-meta-2020',
    kinds: {'period'},
    title: 'The Effects of Menstrual Cycle Phase on Exercise Performance in Eumenorrheic Women',
    authorBody: 'McNulty and colleagues',
    published: '2020',
    identifier: 'DOI 10.1007/s40279-020-01319-3',
    url: 'https://doi.org/10.1007/s40279-020-01319-3',
    takeaway:
        'Pooled evidence suggests at most a trivial average performance reduction in the early follicular phase, with substantial uncertainty and large individual variation.',
    provenance: 'Peer-reviewed systematic review and meta-analysis',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'mcnulty:2020:cycle-performance-meta-v1',
    strength: CoachingEvidenceStrength.moderate,
    limitation:
        'The effect estimate was compatible with no meaningful difference, and study methods and cycle verification varied. This does not establish a phase-based prescription.',
  ),
  CoachingEvidence(
    id: 'menstrual-cycle-strength-meta-2024',
    kinds: {'period'},
    title: 'The Influence of Menstrual Cycle Phases on Maximal Strength Performance in Healthy Female Adults',
    authorBody: 'Niering and colleagues',
    published: '2024',
    identifier: 'DOI 10.3390/sports12010031',
    url: 'https://doi.org/10.3390/sports12010031',
    takeaway:
        'Strength differences across phases are mixed and generally small, with most included research graded low or very low quality.',
    provenance: 'Peer-reviewed systematic review and meta-analysis',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'niering:2024:cycle-strength-meta-v1',
    strength: CoachingEvidenceStrength.limited,
    limitation:
        'Few phase-specific comparisons were available and many studies were low quality. There is no reliably strongest phase for every person.',
  ),
  CoachingEvidence(
    id: 'exercise-pms-meta-2020',
    kinds: {'period'},
    title: 'Exercise for premenstrual syndrome',
    authorBody: 'Pearce and colleagues',
    published: '2020',
    identifier: 'DOI 10.3399/bjgpopen20X101032',
    url: 'https://doi.org/10.3399/bjgpopen20X101032',
    takeaway:
        'Exercise may improve physical and psychological PMS symptoms for some people, but the evidence is heterogeneous and often at high risk of bias.',
    provenance: 'Peer-reviewed systematic review and meta-analysis of randomized trials',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'pearce:2020:exercise-pms-meta-v1',
    strength: CoachingEvidenceStrength.limited,
    limitation:
        'A possible group benefit does not prove that a training pattern caused an individual symptom change or that exercise replaces medical care.',
  ),
  CoachingEvidence(
    id: 'rcog-pms-diary-2018',
    kinds: {'period'},
    title: 'Managing premenstrual syndrome (PMS)',
    authorBody: 'Royal College of Obstetricians and Gynaecologists',
    published: '2018',
    identifier: 'Patient information guidance',
    url:
        'https://www.rcog.org.uk/for-the-public/browse-our-patient-information/managing-premenstrual-syndrome-pms/',
    takeaway:
        'Symptoms may vary from cycle to cycle; prospective notes across at least two consecutive cycles can help a clinician assess a repeatable pattern.',
    provenance: 'National obstetric and gynaecology patient guidance',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'rcog:2018:pms-diary-guidance-v1',
    strength: CoachingEvidenceStrength.consensus,
    limitation:
        'A diary alone does not diagnose PMS or PMDD, and the guidance is explicitly for discussion with a healthcare professional.',
  ),
  CoachingEvidence(
    id: 'statpearls-premenstrual-disorders-2026',
    kinds: {'period'},
    title: 'Premenstrual Disorders',
    authorBody: 'Miller and Carlson',
    published: '2026',
    identifier: 'PubMed PMID 30335340',
    url: 'https://pubmed.ncbi.nlm.nih.gov/30335340/',
    takeaway:
        'Clinical assessment of PMDD includes prospective daily ratings across at least two symptomatic cycles; a clinician may assess sooner when symptoms are severe.',
    provenance: 'Clinical reference indexed by PubMed',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'statpearls:30335340:premenstrual-disorders-v1',
    strength: CoachingEvidenceStrength.limited,
    limitation:
        'This is a clinical reference rather than a controlled trial. The app cannot make a diagnosis or decide when someone is safe to wait for care.',
  ),
  CoachingEvidence(
    id: 'acog-painful-periods-2020',
    kinds: {'period'},
    title: 'Painful Periods',
    authorBody: 'American College of Obstetricians and Gynecologists',
    published: '2020; reviewed 2026',
    identifier: 'Patient guidance',
    url: 'https://www.acog.org/womens-health/faqs/painful-periods',
    takeaway:
        'Recurring period pain that is severe, worsening, or disruptive is a reason to seek medical guidance rather than assume it is normal.',
    provenance: 'Professional obstetric and gynecology patient guidance',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'acog:2020:painful-periods-v1',
    strength: CoachingEvidenceStrength.consensus,
    limitation:
        'The guidance addresses painful periods, not every cause of mood, energy, or training changes. Use it to support, not replace, individualized clinical advice.',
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
  for (final kind in const {'load', 'muscle', 'balance', 'up', 'period'}) {
    if (coachingEvidenceFor(kind, now: at).isEmpty) {
      issues.add('Missing evidence: $kind');
    }
  }
  return issues;
}
