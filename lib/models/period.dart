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

PeriodPhase phaseForDay(int day, {int cycleLength = 28}) {
  if (day <= 0 || day <= 5) return PeriodPhase.menstrual;
  final ovulationDay = (cycleLength / 2).round();
  if (day >= ovulationDay - 2 && day <= ovulationDay + 1) return PeriodPhase.ovulatory;
  if (day > ovulationDay + 1) return PeriodPhase.luteal;
  return PeriodPhase.follicular;
}
