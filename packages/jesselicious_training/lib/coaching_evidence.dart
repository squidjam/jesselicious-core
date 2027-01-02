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
    kinds: {'period-performance'},
    title:
        'The Effects of Menstrual Cycle Phase on Exercise Performance in Eumenorrheic Women',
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
    kinds: {'period-performance'},
    title:
        'The Influence of Menstrual Cycle Phases on Maximal Strength Performance in Healthy Female Adults',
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
    kinds: {'period-performance'},
    title: 'Exercise for premenstrual syndrome',
    authorBody: 'Pearce and colleagues',
    published: '2020',
    identifier: 'DOI 10.3399/bjgpopen20X101032',
    url: 'https://doi.org/10.3399/bjgpopen20X101032',
    takeaway:
        'Exercise may improve physical and psychological PMS symptoms for some people, but the evidence is heterogeneous and often at high risk of bias.',
    provenance:
        'Peer-reviewed systematic review and meta-analysis of randomized trials',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'pearce:2020:exercise-pms-meta-v1',
    strength: CoachingEvidenceStrength.limited,
    limitation:
        'A possible group benefit does not prove that a training pattern caused an individual symptom change or that exercise replaces medical care.',
  ),
  CoachingEvidence(
    id: 'prospective-pmdd-diary-2017',
    kinds: {'period-health'},
    title:
        'Toward the Reliable Diagnosis of DSM-5 Premenstrual Dysphoric Disorder',
    authorBody: 'Eisenlohr-Moul and colleagues',
    published: '2017',
    identifier: 'DOI 10.1176/appi.ajp.2016.15121510',
    url: 'https://doi.org/10.1176/appi.ajp.2016.15121510',
    takeaway:
        'Prospective daily symptom ratings across multiple cycles can help clinicians assess recurrent premenstrual mood symptoms more reliably than recall alone.',
    provenance: 'Peer-reviewed prospective validation study',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'eisenlohr-moul:2017:pmdd-prospective-diary-v1',
    strength: CoachingEvidenceStrength.moderate,
    limitation:
        'The study recruited people reporting premenstrual emotional symptoms. A diary in this app is not the validated clinical instrument and cannot diagnose PMDD.',
  ),
  CoachingEvidence(
    id: 'nhs-pmdd-2026',
    kinds: {'period-health'},
    title: 'Premenstrual dysphoric disorder (PMDD)',
    authorBody: 'National Health Service',
    published: 'Reviewed 2026',
    identifier: 'Patient guidance',
    url: 'https://www.nhs.uk/conditions/pmdd-premenstrual-dysphoric-disorder/',
    takeaway:
        'Severe emotional symptoms may recur before a period and improve after it starts. A symptom diary over at least two cycles can support a clinician discussion.',
    provenance: 'National public-health patient guidance',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'nhs:2026:pmdd-guidance-v1',
    strength: CoachingEvidenceStrength.consensus,
    limitation:
        'Timing alone does not establish PMDD. Seek help for concerning symptoms without waiting to complete a diary, especially in a mental-health crisis.',
  ),
  CoachingEvidence(
    id: 'nhs-irregular-periods-2026',
    kinds: {'period-health'},
    title: 'Irregular periods',
    authorBody: 'National Health Service',
    published: 'Reviewed 2026',
    identifier: 'Patient guidance',
    url: 'https://www.nhs.uk/symptoms/irregular-periods/',
    takeaway:
        'Recording period start dates can reveal a new or repeated change in a personal pattern and provide useful context for a clinician.',
    provenance: 'National public-health patient guidance',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'nhs:2026:irregular-periods-guidance-v1',
    strength: CoachingEvidenceStrength.consensus,
    limitation:
        'Variation is not necessarily a problem. Age, contraception, pregnancy, illness, and other circumstances can all affect cycle timing.',
  ),
  CoachingEvidence(
    id: 'nhs-heavy-periods-2024',
    kinds: {'period-health'},
    title: 'Heavy periods',
    authorBody: 'National Health Service',
    published: 'Reviewed 2024',
    identifier: 'Patient guidance',
    url: 'https://www.nhs.uk/conditions/heavy-periods/',
    takeaway:
        'Heavy bleeding that affects daily life, persists, or occurs with severe pain, between periods, or after sex merits clinical review.',
    provenance: 'National public-health patient guidance',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'nhs:2024:heavy-periods-guidance-v1',
    strength: CoachingEvidenceStrength.consensus,
    limitation:
        'Product changes and duration can support a discussion, but they do not prove a cause or quantify blood loss accurately for an individual.',
  ),
  CoachingEvidence(
    id: 'acog-menstrual-vital-sign-2015',
    kinds: {'period-health'},
    title:
        'Menstruation in Girls and Adolescents: Using the Menstrual Cycle as a Vital Sign',
    authorBody: 'American College of Obstetricians and Gynecologists',
    published: '2015; reaffirmed 2025',
    identifier: 'Committee opinion',
    url:
        'https://www.acog.org/clinical/guidance/committee-opinion/2015/12/menstruation-in-girls-and-adolescents-using-the-menstrual-cycle-as-a-vital-sign/',
    takeaway:
        'Menstrual timing and bleeding patterns can be a useful part of an overall health conversation.',
    provenance: 'Professional obstetric and gynecology committee opinion',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'acog:2015:menstrual-cycle-vital-sign-v1',
    strength: CoachingEvidenceStrength.consensus,
    limitation:
        'This guidance specifically concerns adolescents. A menstrual pattern alone does not identify a condition or determine treatment.',
  ),
  CoachingEvidence(
    id: 'self-tracked-cycle-variation-2020',
    kinds: {'period-health'},
    title:
        'Characterizing physiological and symptomatic variation in menstrual cycles using self-tracked mobile-health data',
    authorBody: 'Li and colleagues',
    published: '2020',
    identifier: 'DOI 10.1038/s41746-020-0269-8',
    url: 'https://doi.org/10.1038/s41746-020-0269-8',
    takeaway:
        'Longitudinal self-tracking can reveal variation in cycle length and reported symptoms across cycles.',
    provenance: 'Peer-reviewed observational study of mobile-health data',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'li:2020:self-tracked-cycle-variation-v1',
    strength: CoachingEvidenceStrength.moderate,
    limitation:
        'The data were self-reported and from selected users aged 21 to 33 without hormonal contraception or an IUD. Engagement and selection bias limit generalization.',
  ),
  CoachingEvidence(
    id: 'athlete-heavy-bleeding-prevalence-2016',
    kinds: {'period-products'},
    title:
        'The Prevalence and Impact of Heavy Menstrual Bleeding (Menorrhagia) in Elite and Non-Elite Athletes',
    authorBody: 'Bruinvels and colleagues',
    published: '2016',
    identifier: 'DOI 10.1371/journal.pone.0149881',
    url: 'https://doi.org/10.1371/journal.pone.0149881',
    takeaway:
        'In this large exercising sample, frequent product changes were part of the heavy-bleeding screening definition, and heavy bleeding was associated with self-reported anemia and a perceived effect on training and performance.',
    provenance: 'Peer-reviewed cross-sectional athlete study',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'bruinvels:2016:athlete-heavy-bleeding-v1',
    strength: CoachingEvidenceStrength.moderate,
    limitation:
        'Bleeding burden, anemia, and performance impact were self-reported, the survey sample was self-selected, and a product-change count cannot diagnose heavy bleeding or anemia.',
  ),
  CoachingEvidence(
    id: 'rugby-menstruation-performance-2020',
    kinds: {'period-products'},
    title:
        'How the menstrual cycle and menstruation affect sporting performance: experiences and perceptions of elite female rugby players',
    authorBody: 'Findlay and colleagues',
    published: '2020',
    identifier: 'DOI 10.1136/bjsports-2019-101486',
    url: 'https://doi.org/10.1136/bjsports-2019-101486',
    takeaway:
        'Elite rugby players described flooding, reduced energy, and logistical concerns, while many perceived menstrual symptoms as affecting performance. Tracking product changes alongside symptoms can document these individual patterns.',
    provenance: 'Peer-reviewed qualitative elite-athlete study',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'findlay:2020:rugby-menstruation-performance-v1',
    strength: CoachingEvidenceStrength.limited,
    limitation:
        'The study had a small sport-specific sample and reports lived experience and perceived impact, not an objective training effect or a validated product-based bleeding threshold.',
  ),
  CoachingEvidence(
    id: 'athlete-menstrual-blood-loss-iron-2025',
    kinds: {'period-products'},
    title:
        'Menstrual blood loss as an initial trigger for adaptation of iron metabolism in eumenorrheic female athletes: an exploratory study',
    authorBody: 'Nolte and colleagues',
    published: '2025',
    identifier: 'DOI 10.14814/phy2.70522',
    url: 'https://doi.org/10.14814/phy2.70522',
    takeaway:
        'In ten female football players, greater estimated menstrual blood loss was associated with lower ferritin and signs of compensatory red-blood-cell production, supporting attention to bleeding patterns in athlete monitoring.',
    provenance: 'Peer-reviewed exploratory athlete study',
    reviewedOn: DateTime(2027, 1, 2),
    fingerprint: 'nolte:2025:athlete-menstrual-blood-loss-iron-v1',
    strength: CoachingEvidenceStrength.limited,
    limitation:
        'The study was small and exploratory, measured menstrual blood loss with a research pictorial chart rather than this app’s fullness estimates, and cannot establish clinical thresholds.',
  ),
];

List<CoachingEvidence> coachingEvidenceFor(String kind, {DateTime? now}) {
  final at = now ?? DateTime.now();
  return List.unmodifiable(
    coachingEvidenceCatalog.where(
      (e) => e.kinds.contains(kind) && e.isSafeAndCurrent(at),
    ),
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
  for (final kind in const {
    'load',
    'muscle',
    'balance',
    'up',
    'period-performance',
    'period-health',
    'period-products',
  }) {
    if (coachingEvidenceFor(kind, now: at).isEmpty) {
      issues.add('Missing evidence: $kind');
    }
  }
  return issues;
}
