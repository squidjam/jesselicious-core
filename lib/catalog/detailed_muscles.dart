import 'package:sync/detailed_muscles.dart' as sync;

import '../l10n/l10n.dart';
import 'gymmane_detailed_muscles.dart' as gymmane;
import 'merged_exercises.dart';

const String detailedMusclesKey = sync.detailedMusclesKey;
const String detailedMuscleFiltersKey = 'detailedMuscleFilters';

typedef DetailedMuscleStats = ({
  int explicitlyTagged,
  int groupClassifiedOnly,
  int unclassified,
  Map<String, int> exact,
});

String normalizeDetailedMuscleLabel(String label) => sync.normalizeDetailedLabel(label);

Map<String, String> detailedCustomLabelNames(Map<String, String> labels) {
  if (labels.isEmpty) return labels;
  String key(String label) => normalizeDetailedMuscleLabel(label).toLowerCase();

  final counts = <String, int>{};
  final stock = {
    for (final target in gymmane.DetailedTarget.values) key(target.label),
    for (final target in detailedMuscleTargets) key(target.name),
  };
  for (final label in labels.values) {
    counts.update(key(label), (count) => count + 1, ifAbsent: () => 1);
  }
  if (counts.length == labels.length && !counts.keys.any(stock.contains)) return labels;

  final used = {...stock, ...counts.keys};
  final next = <String, int>{};
  final names = Map<String, String>.of(labels);
  for (final id in labels.keys.toList()..sort()) {
    final label = labels[id]!;
    final normalized = key(label);
    final collidesWithStock = stock.contains(normalized);
    final base = collidesWithStock ? t.detailCustomName(label) : label;
    if (counts[normalized] == 1 && used.add(key(base))) {
      names[id] = base;
      continue;
    }
    var index = next[normalized] ?? 1;
    String name;
    do {
      name = t.detailDuplicateName(base, groupedInt(index));
      index++;
    } while (!used.add(key(name)));
    next[normalized] = index;
    names[id] = name;
  }
  return names;
}

String detailedTargetLabel(String id, Map<String, String> labels) =>
    gymmane.DetailedTarget.byId[id]?.label ?? labels[id] ?? t.detailUnavailable;

class DetailedMuscleTarget {
  const DetailedMuscleTarget(this.id, this.name, this._region);

  final String id;
  final String name;
  final String _region;

  String get localizedName => gymmane.DetailedTarget.byId[id]?.label ?? name;

  String get region => gymmane.DetailedTarget.byId[id]?.region.label ?? _region;
}

const detailedMuscleTargets = <DetailedMuscleTarget>[
  DetailedMuscleTarget('muscle:pectoralis-major', 'Pectoralis Major', 'Chest'),
  DetailedMuscleTarget('muscle:pectoralis-major-clavicular', 'Pectoralis Major (Clavicular)', 'Chest'),
  DetailedMuscleTarget('muscle:pectoralis-major-sternocostal', 'Pectoralis Major (Sternocostal)', 'Chest'),
  DetailedMuscleTarget('muscle:pectoralis-major-abdominal', 'Pectoralis Major (Abdominal)', 'Chest'),
  DetailedMuscleTarget('muscle:pectoralis-minor', 'Pectoralis Minor', 'Chest'),
  DetailedMuscleTarget('muscle:deltoid-anterior', 'Anterior Deltoid', 'Shoulders'),
  DetailedMuscleTarget('muscle:deltoid-lateral', 'Lateral Deltoid', 'Shoulders'),
  DetailedMuscleTarget('muscle:deltoid-posterior', 'Posterior Deltoid', 'Shoulders'),
  DetailedMuscleTarget('muscle:trapezius-upper', 'Upper Trapezius', 'Shoulders'),
  DetailedMuscleTarget('muscle:trapezius-middle', 'Middle Trapezius', 'Shoulders'),
  DetailedMuscleTarget('muscle:trapezius-lower', 'Lower Trapezius', 'Shoulders'),
  DetailedMuscleTarget('muscle:serratus-anterior', 'Serratus Anterior', 'Shoulders'),
  DetailedMuscleTarget('group:rhomboids', 'Rhomboids', 'Shoulders'),
  DetailedMuscleTarget('muscle:latissimus-dorsi', 'Latissimus Dorsi', 'Shoulders'),
  DetailedMuscleTarget('muscle:biceps-brachii', 'Biceps Brachii', 'Arms'),
  DetailedMuscleTarget('muscle:biceps-brachii-long', 'Biceps Brachii (Long Head)', 'Arms'),
  DetailedMuscleTarget('muscle:biceps-brachii-short', 'Biceps Brachii (Short Head)', 'Arms'),
  DetailedMuscleTarget('muscle:brachialis', 'Brachialis', 'Arms'),
  DetailedMuscleTarget('muscle:triceps-brachii', 'Triceps Brachii', 'Arms'),
  DetailedMuscleTarget('muscle:triceps-brachii-long', 'Triceps Brachii (Long Head)', 'Arms'),
  DetailedMuscleTarget('muscle:triceps-brachii-lateral', 'Triceps Brachii (Lateral Head)', 'Arms'),
  DetailedMuscleTarget('muscle:triceps-brachii-medial', 'Triceps Brachii (Medial Head)', 'Arms'),
  DetailedMuscleTarget('muscle:rectus-abdominis', 'Rectus Abdominis', 'Trunk'),
  DetailedMuscleTarget('group:abdominal-obliques', 'Abdominal Obliques', 'Trunk'),
  DetailedMuscleTarget('group:erector-spinae', 'Erector Spinae', 'Trunk'),
  DetailedMuscleTarget('muscle:quadratus-lumborum', 'Quadratus Lumborum', 'Trunk'),
  DetailedMuscleTarget('group:quadriceps', 'Quadriceps', 'Legs'),
  DetailedMuscleTarget('group:vasti', 'Vasti', 'Legs'),
  DetailedMuscleTarget('muscle:rectus-femoris', 'Rectus Femoris', 'Legs'),
  DetailedMuscleTarget('muscle:vastus-lateralis', 'Vastus Lateralis', 'Legs'),
  DetailedMuscleTarget('muscle:vastus-medialis', 'Vastus Medialis', 'Legs'),
  DetailedMuscleTarget('muscle:vastus-intermedius', 'Vastus Intermedius', 'Legs'),
  DetailedMuscleTarget('group:hip-extending-hamstrings', 'Hip-Extending Hamstrings', 'Legs'),
  DetailedMuscleTarget('group:knee-flexing-hamstrings', 'Knee-Flexing Hamstrings', 'Legs'),
  DetailedMuscleTarget('muscle:gluteus-maximus', 'Gluteus Maximus', 'Legs'),
  DetailedMuscleTarget('muscle:gluteus-medius', 'Gluteus Medius', 'Hip'),
  DetailedMuscleTarget('muscle:gluteus-minimus', 'Gluteus Minimus', 'Hip'),
  DetailedMuscleTarget('group:triceps-surae', 'Triceps Surae', 'Legs'),
  DetailedMuscleTarget('muscle:gastrocnemius', 'Gastrocnemius', 'Legs'),
  DetailedMuscleTarget('muscle:gastrocnemius-medial', 'Gastrocnemius (Medial)', 'Legs'),
  DetailedMuscleTarget('muscle:gastrocnemius-lateral', 'Gastrocnemius (Lateral)', 'Legs'),
  DetailedMuscleTarget('muscle:soleus', 'Soleus', 'Legs'),
  DetailedMuscleTarget('group:hip-flexors', 'Hip Flexors', 'Hip'),
  DetailedMuscleTarget('group:hip-adductors', 'Hip Adductors', 'Hip'),
  DetailedMuscleTarget('group:deep-hip-rotators', 'Deep Hip Rotators', 'Hip'),
  DetailedMuscleTarget('muscle:tibialis-anterior', 'Tibialis Anterior', 'Foot'),
  DetailedMuscleTarget('group:extrinsic-finger-flexors', 'Extrinsic Finger Flexors', 'Arms'),
  DetailedMuscleTarget('muscle:rhomboid-major', 'Rhomboid Major', 'Shoulders'),
  DetailedMuscleTarget('muscle:rhomboid-minor', 'Rhomboid Minor', 'Shoulders'),
  DetailedMuscleTarget('muscle:levator-scapulae', 'Levator Scapulae', 'Shoulders'),
  DetailedMuscleTarget('muscle:teres-major', 'Teres Major', 'Shoulders'),
  DetailedMuscleTarget('muscle:supraspinatus', 'Supraspinatus', 'Shoulders'),
  DetailedMuscleTarget('muscle:infraspinatus', 'Infraspinatus', 'Shoulders'),
  DetailedMuscleTarget('muscle:teres-minor', 'Teres Minor', 'Shoulders'),
  DetailedMuscleTarget('muscle:subscapularis', 'Subscapularis', 'Shoulders'),
  DetailedMuscleTarget('muscle:brachioradialis', 'Brachioradialis', 'Arms'),
  DetailedMuscleTarget('muscle:anconeus', 'Anconeus', 'Arms'),
  DetailedMuscleTarget('group:forearm-pronators', 'Forearm Pronators', 'Arms'),
  DetailedMuscleTarget('muscle:pronator-teres', 'Pronator Teres', 'Arms'),
  DetailedMuscleTarget('muscle:pronator-quadratus', 'Pronator Quadratus', 'Arms'),
  DetailedMuscleTarget('group:forearm-supinators', 'Forearm Supinators', 'Arms'),
  DetailedMuscleTarget('muscle:supinator', 'Supinator', 'Arms'),
  DetailedMuscleTarget('group:wrist-flexors', 'Wrist Flexors', 'Arms'),
  DetailedMuscleTarget('muscle:flexor-carpi-radialis', 'Flexor Carpi Radialis', 'Arms'),
  DetailedMuscleTarget('muscle:flexor-carpi-ulnaris', 'Flexor Carpi Ulnaris', 'Arms'),
  DetailedMuscleTarget('muscle:palmaris-longus', 'Palmaris Longus', 'Arms'),
  DetailedMuscleTarget('group:wrist-extensors', 'Wrist Extensors', 'Arms'),
  DetailedMuscleTarget('muscle:extensor-carpi-radialis-longus', 'Extensor Carpi Radialis Longus', 'Arms'),
  DetailedMuscleTarget('muscle:extensor-carpi-radialis-brevis', 'Extensor Carpi Radialis Brevis', 'Arms'),
  DetailedMuscleTarget('muscle:extensor-carpi-ulnaris', 'Extensor Carpi Ulnaris', 'Arms'),
  DetailedMuscleTarget('muscle:flexor-digitorum-superficialis', 'Flexor Digitorum Superficialis', 'Arms'),
  DetailedMuscleTarget('muscle:flexor-digitorum-profundus', 'Flexor Digitorum Profundus', 'Arms'),
  DetailedMuscleTarget('muscle:flexor-pollicis-longus', 'Flexor Pollicis Longus', 'Arms'),
  DetailedMuscleTarget('group:extrinsic-finger-extensors', 'Extrinsic Finger Extensors', 'Arms'),
  DetailedMuscleTarget('muscle:extensor-digitorum', 'Extensor Digitorum', 'Arms'),
  DetailedMuscleTarget('muscle:extensor-indicis', 'Extensor Indicis', 'Arms'),
  DetailedMuscleTarget('muscle:extensor-digiti-minimi', 'Extensor Digiti Minimi', 'Arms'),
  DetailedMuscleTarget('muscle:extensor-pollicis-longus', 'Extensor Pollicis Longus', 'Arms'),
  DetailedMuscleTarget('muscle:extensor-pollicis-brevis', 'Extensor Pollicis Brevis', 'Arms'),
  DetailedMuscleTarget('group:thenar-muscles', 'Thenar Muscles', 'Arms'),
  DetailedMuscleTarget('group:hypothenar-muscles', 'Hypothenar Muscles', 'Arms'),
  DetailedMuscleTarget('group:hand-interossei', 'Hand Interossei', 'Arms'),
  DetailedMuscleTarget('group:hand-lumbricals', 'Hand Lumbricals', 'Arms'),
  DetailedMuscleTarget('muscle:adductor-pollicis', 'Adductor Pollicis', 'Arms'),
  DetailedMuscleTarget('muscle:external-oblique', 'External Oblique', 'Trunk'),
  DetailedMuscleTarget('muscle:internal-oblique', 'Internal Oblique', 'Trunk'),
  DetailedMuscleTarget('muscle:transversus-abdominis', 'Transversus Abdominis', 'Trunk'),
  DetailedMuscleTarget('muscle:iliocostalis', 'Iliocostalis', 'Trunk'),
  DetailedMuscleTarget('muscle:longissimus', 'Longissimus', 'Trunk'),
  DetailedMuscleTarget('muscle:spinalis', 'Spinalis', 'Trunk'),
  DetailedMuscleTarget('muscle:lumbar-multifidus', 'Lumbar Multifidus', 'Trunk'),
  DetailedMuscleTarget('muscle:semispinalis-thoracis', 'Semispinalis Thoracis', 'Trunk'),
  DetailedMuscleTarget('muscle:biceps-femoris-long', 'Biceps Femoris (Long Head)', 'Legs'),
  DetailedMuscleTarget('muscle:biceps-femoris-short', 'Biceps Femoris (Short Head)', 'Legs'),
  DetailedMuscleTarget('muscle:semitendinosus', 'Semitendinosus', 'Legs'),
  DetailedMuscleTarget('muscle:semimembranosus', 'Semimembranosus', 'Legs'),
  DetailedMuscleTarget('group:gluteal-abductors', 'Gluteal Abductors', 'Legs'),
  DetailedMuscleTarget('group:neck-flexors', 'Neck Flexors', 'Neck'),
  DetailedMuscleTarget('group:neck-extensors', 'Neck Extensors', 'Neck'),
  DetailedMuscleTarget('group:neck-lateral-flexors', 'Neck Lateral Flexors', 'Neck'),
  DetailedMuscleTarget('muscle:sternocleidomastoid', 'Sternocleidomastoid', 'Neck'),
  DetailedMuscleTarget('muscle:scalene-anterior', 'Anterior Scalene', 'Neck'),
  DetailedMuscleTarget('muscle:scalene-middle', 'Middle Scalene', 'Neck'),
  DetailedMuscleTarget('muscle:scalene-posterior', 'Posterior Scalene', 'Neck'),
  DetailedMuscleTarget('muscle:longus-colli', 'Longus Colli', 'Neck'),
  DetailedMuscleTarget('muscle:longus-capitis', 'Longus Capitis', 'Neck'),
  DetailedMuscleTarget('muscle:splenius-capitis', 'Splenius Capitis', 'Neck'),
  DetailedMuscleTarget('muscle:splenius-cervicis', 'Splenius Cervicis', 'Neck'),
  DetailedMuscleTarget('muscle:semispinalis-capitis', 'Semispinalis Capitis', 'Neck'),
  DetailedMuscleTarget('muscle:semispinalis-cervicis', 'Semispinalis Cervicis', 'Neck'),
  DetailedMuscleTarget('muscle:cervical-multifidus', 'Cervical Multifidus', 'Neck'),
  DetailedMuscleTarget('muscle:adductor-magnus', 'Adductor Magnus', 'Hip'),
  DetailedMuscleTarget('muscle:adductor-magnus-adductor', 'Adductor Magnus (Adductor Part)', 'Hip'),
  DetailedMuscleTarget(
    'muscle:adductor-magnus-ischiocondylar',
    'Adductor Magnus (Ischiocondylar Part)',
    'Hip',
  ),
  DetailedMuscleTarget('muscle:adductor-longus', 'Adductor Longus', 'Hip'),
  DetailedMuscleTarget('muscle:adductor-brevis', 'Adductor Brevis', 'Hip'),
  DetailedMuscleTarget('muscle:gracilis', 'Gracilis', 'Hip'),
  DetailedMuscleTarget('muscle:pectineus', 'Pectineus', 'Hip'),
  DetailedMuscleTarget('group:iliopsoas', 'Iliopsoas', 'Hip'),
  DetailedMuscleTarget('muscle:iliacus', 'Iliacus', 'Hip'),
  DetailedMuscleTarget('muscle:psoas-major', 'Psoas Major', 'Hip'),
  DetailedMuscleTarget('muscle:sartorius', 'Sartorius', 'Hip'),
  DetailedMuscleTarget('muscle:tensor-fasciae-latae', 'Tensor Fasciae Latae', 'Hip'),
  DetailedMuscleTarget('muscle:piriformis', 'Piriformis', 'Hip'),
  DetailedMuscleTarget('muscle:obturator-internus', 'Obturator Internus', 'Hip'),
  DetailedMuscleTarget('muscle:obturator-externus', 'Obturator Externus', 'Hip'),
  DetailedMuscleTarget('muscle:gemellus-superior', 'Gemellus Superior', 'Hip'),
  DetailedMuscleTarget('muscle:gemellus-inferior', 'Gemellus Inferior', 'Hip'),
  DetailedMuscleTarget('muscle:quadratus-femoris', 'Quadratus Femoris', 'Hip'),
  DetailedMuscleTarget('group:ankle-dorsiflexors', 'Ankle Dorsiflexors', 'Foot'),
  DetailedMuscleTarget('group:lateral-fibularis', 'Lateral Fibularis', 'Foot'),
  DetailedMuscleTarget('muscle:tibialis-posterior', 'Tibialis Posterior', 'Foot'),
  DetailedMuscleTarget('muscle:fibularis-longus', 'Fibularis Longus', 'Foot'),
  DetailedMuscleTarget('muscle:fibularis-brevis', 'Fibularis Brevis', 'Foot'),
  DetailedMuscleTarget('muscle:fibularis-tertius', 'Fibularis Tertius', 'Foot'),
  DetailedMuscleTarget('group:extrinsic-toe-flexors', 'Extrinsic Toe Flexors', 'Foot'),
  DetailedMuscleTarget('group:extrinsic-toe-extensors', 'Extrinsic Toe Extensors', 'Foot'),
  DetailedMuscleTarget('muscle:flexor-hallucis-longus', 'Flexor Hallucis Longus', 'Foot'),
  DetailedMuscleTarget('muscle:flexor-digitorum-longus', 'Flexor Digitorum Longus', 'Foot'),
  DetailedMuscleTarget('muscle:extensor-hallucis-longus', 'Extensor Hallucis Longus', 'Foot'),
  DetailedMuscleTarget('muscle:extensor-digitorum-longus', 'Extensor Digitorum Longus', 'Foot'),
  DetailedMuscleTarget('group:intrinsic-foot-muscles', 'Intrinsic Foot Muscles', 'Foot'),
  DetailedMuscleTarget('muscle:abductor-hallucis', 'Abductor Hallucis', 'Foot'),
  DetailedMuscleTarget('muscle:flexor-hallucis-brevis', 'Flexor Hallucis Brevis', 'Foot'),
  DetailedMuscleTarget('muscle:adductor-hallucis', 'Adductor Hallucis', 'Foot'),
  DetailedMuscleTarget('muscle:abductor-digiti-minimi-foot', 'Abductor Digiti Minimi (Foot)', 'Foot'),
  DetailedMuscleTarget(
    'muscle:flexor-digiti-minimi-brevis-foot',
    'Flexor Digiti Minimi Brevis (Foot)',
    'Foot',
  ),
  DetailedMuscleTarget('muscle:flexor-digitorum-brevis', 'Flexor Digitorum Brevis', 'Foot'),
  DetailedMuscleTarget('muscle:quadratus-plantae', 'Quadratus Plantae', 'Foot'),
  DetailedMuscleTarget('group:foot-lumbricals', 'Foot Lumbricals', 'Foot'),
  DetailedMuscleTarget('group:plantar-interossei', 'Plantar Interossei', 'Foot'),
  DetailedMuscleTarget('group:dorsal-foot-interossei', 'Dorsal Foot Interossei', 'Foot'),
  DetailedMuscleTarget('muscle:extensor-digitorum-brevis', 'Extensor Digitorum Brevis', 'Foot'),
  DetailedMuscleTarget('muscle:extensor-hallucis-brevis', 'Extensor Hallucis Brevis', 'Foot'),
];

final _detailedDefaults = <String, List<String>>{
  for (final entry in gymmane.kDetailedDefaults.entries)
    entry.key: List.unmodifiable(entry.value.map((target) => target.id)),
};

class DetailedMuscleData {
  Map<String, dynamic> _data = {};

  bool get isNotEmpty => _data.isNotEmpty;

  Map<String, String> get labels {
    final raw = _data['labels'];
    if (raw is! List) return const {};
    return {
      for (final item in raw)
        if (item is Map && item['id'] is String && item['name'] is String)
          item['id'] as String: item['name'] as String,
    };
  }

  void load(Object? raw) => _data = sync.normalizeDetailedMuscles(raw);

  bool isDeleted(String id) =>
      ((_data['deletedLabels'] as List?) ?? const []).any((item) => item is Map && item['id'] == id);

  bool resolves(String id) => detailedMuscleTargetById.containsKey(id) || labels.containsKey(id);

  List<String> targetsFor(String exerciseId) {
    final assignment = _assignment(exerciseId);
    if (assignment == null || assignment['inherit'] == true) {
      final canonicalId = kMergedExercises[exerciseId] ?? exerciseId;
      return _detailedDefaults[exerciseId] ?? _detailedDefaults[canonicalId] ?? const [];
    }
    return List.unmodifiable((assignment['targets'] as List? ?? const []).whereType<String>());
  }

  bool inherits(String exerciseId) {
    final assignment = _assignment(exerciseId);
    return assignment == null || assignment['inherit'] == true;
  }

  String labelFor(String id) {
    final custom = detailedCustomLabelNames(labels)[id];
    if (custom != null) return custom;
    return detailedTargetLabel(id, labels);
  }

  void setTargets(
    String exerciseId,
    List<String> targets, {
    bool inherit = false,
    Map<String, String> labels = const {},
  }) {
    final storedLabels = Map<String, String>.of(this.labels);
    for (final entry in labels.entries) {
      final name = normalizeDetailedMuscleLabel(entry.value);
      if (entry.key.startsWith('custom:') && name.isNotEmpty && !isDeleted(entry.key)) {
        storedLabels[entry.key] = name;
      }
    }
    final assignments = [
      for (final item in (_data['assignments'] as List? ?? const []))
        if (item is Map && item['id'] != exerciseId) item,
      {'id': exerciseId, if (inherit) 'inherit': true else 'targets': targets.toSet().toList()},
    ];
    _data = sync.normalizeDetailedMuscles({
      ..._data,
      'assignments': assignments,
      if (storedLabels.isNotEmpty)
        'labels': [
          for (final entry in storedLabels.entries) {'id': entry.key, 'name': entry.value},
        ],
    });
  }

  bool renameLabel(String id, String name) {
    final normalized = normalizeDetailedMuscleLabel(name);
    final existing = labels[id];
    if (existing == null || normalized.isEmpty || existing == normalized) return false;
    setLabel(id, normalized);
    return true;
  }

  void setLabel(String id, String name) {
    final normalized = normalizeDetailedMuscleLabel(name);
    if (!id.startsWith('custom:') || normalized.isEmpty || isDeleted(id)) return;
    final next = Map<String, String>.of(labels)..[id] = normalized;
    _data = sync.normalizeDetailedMuscles({
      ..._data,
      'labels': [
        for (final entry in next.entries) {'id': entry.key, 'name': entry.value},
      ],
    });
  }

  bool deleteLabel(String id) {
    if (!labels.containsKey(id)) return false;
    final nextLabels = Map<String, String>.of(labels)..remove(id);
    final deleted = {
      for (final item in (_data['deletedLabels'] as List? ?? const []))
        if (item is Map && item['id'] is String) item['id'] as String,
      id,
    };
    _data = sync.normalizeDetailedMuscles({
      ..._data,
      if (nextLabels.isNotEmpty)
        'labels': [
          for (final entry in nextLabels.entries) {'id': entry.key, 'name': entry.value},
        ],
      'deletedLabels': [
        for (final value in deleted) {'id': value},
      ],
    });
    return true;
  }

  void reset(String exerciseId) {
    final assignments = [
      for (final item in (_data['assignments'] as List? ?? const []))
        if (item is Map && item['id'] != exerciseId) item,
    ];
    _data = sync.normalizeDetailedMuscles({..._data, 'assignments': assignments});
  }

  Map<String, dynamic> toJson() => sync.normalizeDetailedMuscles(_data);

  Map? _assignment(String exerciseId) {
    for (final item in (_data['assignments'] as List? ?? const [])) {
      if (item is Map && item['id'] == exerciseId) return item;
    }
    return null;
  }
}

final detailedMuscleTargetById = {for (final target in detailedMuscleTargets) target.id: target};

class DetailedMuscleFilters {
  final Set<String> pinned = {};

  void load(Object? raw) {
    final values = raw is Map ? raw['pinned'] : null;
    pinned
      ..clear()
      ..addAll(
        (values is List ? values : const []).whereType<String>().where(detailedMuscleTargetById.containsKey),
      );
  }

  bool isPinned(String id) => pinned.contains(id);

  void togglePin(String id) {
    if (!detailedMuscleTargetById.containsKey(id)) return;
    if (!pinned.remove(id)) pinned.add(id);
  }

  Map<String, dynamic> toJson() => {'pinned': pinned.toList()..sort()};
}
