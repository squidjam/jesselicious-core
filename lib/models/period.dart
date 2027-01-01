enum PeriodPhase { menstrual, follicular, ovulatory, luteal }

class PeriodEntry {
  const PeriodEntry({
    required this.id,
    required this.startDate,
    this.endDate,
    this.cycleLength,
    this.notes = '',
    this.symptoms = const [],
  });

  final String id;
  final DateTime startDate;
  final DateTime? endDate;
  final int? cycleLength;
  final String notes;
  final List<String> symptoms;

  int get duration => endDate == null ? 0 : endDate!.difference(startDate).inDays;

  Map<String, dynamic> toJson() => {
    'id': id,
    's': startDate.toIso8601String().substring(0, 10),
    if (endDate != null) 'e': endDate!.toIso8601String().substring(0, 10),
    if (cycleLength != null) 'c': cycleLength,
    if (notes.isNotEmpty) 'n': notes,
    if (symptoms.isNotEmpty) 'sy': symptoms,
  };

  factory PeriodEntry.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final start = json['s'] as String? ?? '';
    if (id.isEmpty || start.isEmpty) throw ArgumentError('Invalid period entry');
    return PeriodEntry(
      id: id,
      startDate: DateTime.parse(start),
      endDate: json['e'] == null ? null : DateTime.parse(json['e'] as String),
      cycleLength: (json['c'] as num?)?.toInt(),
      notes: json['n'] as String? ?? '',
      symptoms: (json['sy'] as List?)?.cast<String>() ?? const [],
    );
  }
}

enum PeriodFlow { spotting, light, medium, heavy }

enum PeriodClotLevel { none, small, medium, large }

enum PeriodCervicalMucus { dry, sticky, creamy, watery, eggWhite }

enum PeriodProduct { pad, tampon, cup, disc, other }

enum PeriodProductAbsorbency { light, regular, maxi, superPlus }

enum PeriodProductAction { checked, changed, stopped }

enum PeriodDayLogSource { local, healthConnect }

enum PeriodHealthRecordKind { flow, cervicalMucus }

class PeriodProductProfile {
  const PeriodProductProfile({
    required this.id,
    required this.product,
    required this.name,
    this.capacityMl,
    this.absorbency,
  });

  final String id;
  final PeriodProduct product;
  final String name;
  final int? capacityMl;
  final PeriodProductAbsorbency? absorbency;

  Map<String, dynamic> toJson() => {
    'id': id,
    'product': product.name,
    'name': name,
    if (capacityMl != null) 'capacityMl': capacityMl,
    if (absorbency != null) 'absorbency': absorbency!.name,
  };

  factory PeriodProductProfile.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final name = json['name'] as String? ?? '';
    final product = _periodEnum(PeriodProduct.values, json['product']);
    if (id.isEmpty || name.trim().isEmpty || product == null) {
      throw ArgumentError('Invalid period product profile');
    }
    return PeriodProductProfile(
      id: id,
      product: product,
      name: name,
      capacityMl: (json['capacityMl'] as num?)?.toInt(),
      absorbency: _periodEnum(PeriodProductAbsorbency.values, json['absorbency']),
    );
  }
}

class PeriodProductEvent {
  const PeriodProductEvent({
    required this.id,
    required this.at,
    required this.product,
    required this.action,
    this.profileId,
    this.profileName,
    this.capacityMl,
    this.absorbency,
    this.fullnessPercent,
  });

  final String id;
  final DateTime at;
  final PeriodProduct product;
  final PeriodProductAction action;
  final String? profileId;
  final String? profileName;
  final int? capacityMl;
  final PeriodProductAbsorbency? absorbency;
  final int? fullnessPercent;

  Map<String, dynamic> toJson() => {
    'id': id,
    'at': at.toIso8601String(),
    'product': product.name,
    'action': action.name,
    if (profileId != null) 'profileId': profileId,
    if (profileName != null) 'profileName': profileName,
    if (capacityMl != null) 'capacityMl': capacityMl,
    if (absorbency != null) 'absorbency': absorbency!.name,
    if (fullnessPercent != null) 'fullnessPercent': fullnessPercent,
  };

  factory PeriodProductEvent.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final at = json['at'] as String? ?? '';
    final product = _periodEnum(PeriodProduct.values, json['product']);
    final action = _periodEnum(PeriodProductAction.values, json['action']);
    if (id.isEmpty || at.isEmpty || product == null || action == null) {
      throw ArgumentError('Invalid period product event');
    }
    return PeriodProductEvent(
      id: id,
      at: DateTime.parse(at),
      product: product,
      action: action,
      profileId: json['profileId'] as String?,
      profileName: json['profileName'] as String?,
      capacityMl: (json['capacityMl'] as num?)?.toInt(),
      absorbency: _periodEnum(PeriodProductAbsorbency.values, json['absorbency']),
      fullnessPercent: (json['fullnessPercent'] as num?)?.toInt(),
    );
  }
}

class PeriodMethodObservation {
  const PeriodMethodObservation({
    required this.id,
    required this.eventId,
    required this.methodId,
    required this.methodVersion,
    this.inputs = const {},
  });

  final String id;
  final String eventId;
  final String methodId;
  final String methodVersion;
  final Map<String, Object?> inputs;

  Map<String, dynamic> toJson() => {
    'id': id,
    'eventId': eventId,
    'methodId': methodId,
    'methodVersion': methodVersion,
    if (inputs.isNotEmpty) 'inputs': inputs,
  };

  factory PeriodMethodObservation.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final eventId = json['eventId'] as String? ?? '';
    final methodId = json['methodId'] as String? ?? '';
    final methodVersion = json['methodVersion'] as String? ?? '';
    if (id.isEmpty || eventId.isEmpty || methodId.isEmpty || methodVersion.isEmpty) {
      throw ArgumentError('Invalid period method observation');
    }
    final inputs = <String, Object?>{};
    final rawInputs = json['inputs'];
    if (rawInputs is Map) {
      for (final entry in rawInputs.entries) {
        if (entry.key is String) inputs[entry.key as String] = entry.value;
      }
    }
    return PeriodMethodObservation(
      id: id,
      eventId: eventId,
      methodId: methodId,
      methodVersion: methodVersion,
      inputs: inputs,
    );
  }

  static PeriodMethodObservation? tryFromJson(Object? value) {
    if (value is! Map) return null;
    final json = <String, dynamic>{
      for (final entry in value.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
    if (json['id'] is! String ||
        json['eventId'] is! String ||
        json['methodId'] is! String ||
        json['methodVersion'] is! String) {
      return null;
    }
    if ((json['id'] as String).isEmpty ||
        (json['eventId'] as String).isEmpty ||
        (json['methodId'] as String).isEmpty ||
        (json['methodVersion'] as String).isEmpty) {
      return null;
    }
    return PeriodMethodObservation.fromJson(json);
  }
}

class PeriodDayLog {
  const PeriodDayLog({
    required this.id,
    required this.date,
    this.flow,
    this.estimatedBleedingMl,
    this.clotLevel,
    this.painLevel,
    this.energy,
    this.sleep,
    this.trainingReadiness,
    this.symptoms = const [],
    this.cervicalMucus,
    this.product,
    this.productEvents = const [],
    this.productObservations = const [],
    this.notes = '',
    this.source = PeriodDayLogSource.local,
    this.sourceRecordId,
    this.sourceRecordKind,
  });

  final String id;
  final DateTime date;
  final PeriodFlow? flow;
  final int? estimatedBleedingMl;
  final PeriodClotLevel? clotLevel;
  final int? painLevel;
  final int? energy;
  final int? sleep;
  final int? trainingReadiness;
  final List<String> symptoms;
  final PeriodCervicalMucus? cervicalMucus;
  final PeriodProduct? product;
  final List<PeriodProductEvent> productEvents;
  final List<PeriodMethodObservation> productObservations;
  final String notes;
  final PeriodDayLogSource source;
  final String? sourceRecordId;
  final PeriodHealthRecordKind? sourceRecordKind;

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String().substring(0, 10),
    if (flow != null) 'flow': flow!.name,
    if (estimatedBleedingMl != null) 'bleedMl': estimatedBleedingMl,
    if (clotLevel != null) 'clots': clotLevel!.name,
    if (painLevel != null) 'pain': painLevel,
    if (energy != null) 'energy': energy,
    if (sleep != null) 'sleep': sleep,
    if (source == PeriodDayLogSource.local && trainingReadiness != null)
      'trainingReadiness': trainingReadiness,
    if (symptoms.isNotEmpty) 'symptoms': symptoms,
    if (cervicalMucus != null) 'mucus': cervicalMucus!.name,
    if (product != null) 'product': product!.name,
    if (productEvents.isNotEmpty) 'productEvents': productEvents.map((event) => event.toJson()).toList(),
    if (source == PeriodDayLogSource.local && productObservations.isNotEmpty)
      'productObservations': productObservations.map((observation) => observation.toJson()).toList(),
    if (notes.isNotEmpty) 'notes': notes,
    if (source != PeriodDayLogSource.local) 'source': source.name,
    if (sourceRecordId != null) 'sourceRecordId': sourceRecordId,
    if (sourceRecordKind != null) 'sourceRecordKind': sourceRecordKind!.name,
  };

  factory PeriodDayLog.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final date = json['date'] as String? ?? '';
    if (id.isEmpty || date.isEmpty) throw ArgumentError('Invalid period day log');
    final source = _periodEnum(PeriodDayLogSource.values, json['source']) ?? PeriodDayLogSource.local;
    final rawProductObservations = json['productObservations'];
    return PeriodDayLog(
      id: id,
      date: DateTime.parse(date),
      flow: _periodEnum(PeriodFlow.values, json['flow']),
      estimatedBleedingMl: (json['bleedMl'] as num?)?.toInt(),
      clotLevel: _periodEnum(PeriodClotLevel.values, json['clots']),
      painLevel: (json['pain'] as num?)?.toInt(),
      energy: (json['energy'] as num?)?.toInt(),
      sleep: (json['sleep'] as num?)?.toInt(),
      trainingReadiness: source == PeriodDayLogSource.local
          ? (json['trainingReadiness'] as num?)?.toInt()
          : null,
      symptoms: (json['symptoms'] as List?)?.cast<String>() ?? const [],
      cervicalMucus: _periodEnum(PeriodCervicalMucus.values, json['mucus']),
      product: _periodEnum(PeriodProduct.values, json['product']),
      productEvents: [
        for (final event in (json['productEvents'] as List?) ?? const [])
          if (event is Map) PeriodProductEvent.fromJson(event.cast<String, dynamic>()),
      ],
      productObservations: source == PeriodDayLogSource.local && rawProductObservations is List
          ? [
              for (final observation in rawProductObservations)
                ?PeriodMethodObservation.tryFromJson(observation),
            ]
          : const [],
      notes: json['notes'] as String? ?? '',
      source: source,
      sourceRecordId: json['sourceRecordId'] as String?,
      sourceRecordKind: _periodEnum(PeriodHealthRecordKind.values, json['sourceRecordKind']),
    );
  }
}

T? _periodEnum<T extends Enum>(Iterable<T> values, Object? name) {
  if (name is! String) return null;
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}

PeriodPhase phaseForDay(int day, {int cycleLength = 28, int periodLength = 5}) {
  if (day <= 0 || day <= periodLength) return PeriodPhase.menstrual;
  final ovulationDay = (cycleLength / 2).round();
  if (day >= ovulationDay - 2 && day <= ovulationDay + 1) return PeriodPhase.ovulatory;
  if (day > ovulationDay + 1) return PeriodPhase.luteal;
  return PeriodPhase.follicular;
}
