class MoodEntry {
  const MoodEntry({
    required this.id,
    required this.date,
    required this.mood,
    this.notes = '',
    this.energy,
    this.stress,
    this.sleep,
    this.pain,
  });

  final String id;
  final DateTime date;
  final int mood;
  final String notes;
  final int? energy;
  final int? stress;
  final int? sleep;
  final int? pain;

  Map<String, dynamic> toJson() => {
    'id': id,
    'd': date.toIso8601String().substring(0, 10),
    'm': mood,
    if (notes.isNotEmpty) 'n': notes,
    if (energy != null) 'e': energy,
    if (stress != null) 's': stress,
    if (sleep != null) 'sl': sleep,
    if (pain != null) 'p': pain,
  };

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final date = DateTime.tryParse(json['d'] as String? ?? '');
    if (id.isEmpty || date == null) throw const FormatException('Invalid mood entry');
    return MoodEntry(
      id: id,
      date: date,
      mood: _score(json['m']) ?? 3,
      notes: json['n'] as String? ?? '',
      energy: _score(json['e']),
      stress: _score(json['s']),
      sleep: _score(json['sl']),
      pain: _score(json['p']),
    );
  }

  static int? _score(Object? value) => value is num ? value.toInt().clamp(1, 5) : null;
}

String moodEmoji(int score) => switch (score) {
  1 => '😢',
  2 => '😕',
  3 => '😐',
  4 => '🙂',
  5 => '😊',
  _ => '😐',
};
