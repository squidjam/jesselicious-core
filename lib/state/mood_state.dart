part of 'fit_state.dart';

mixin MoodState on FitCore {
  bool moodTrackingEnabled = false;
  final List<MoodEntry> moodEntries = [];
  int _moodSeq = 0;

  void loadMood(Map<String, dynamic>? json) {
    moodTrackingEnabled = json?['on'] as bool? ?? false;
    moodEntries
      ..clear()
      ..addAll([
        for (final entry in (json?['log'] as List?) ?? const [])
          if (entry is Map) MoodEntry.fromJson(entry.cast<String, dynamic>()),
      ])
      ..sort((a, b) => a.date.compareTo(b.date));
    _moodSeq = moodEntries.length;
  }

  Map<String, dynamic> moodJson() => {
    if (moodTrackingEnabled) 'on': true,
    if (moodEntries.isNotEmpty) 'log': moodEntries.map((entry) => entry.toJson()).toList(),
  };

  void setMoodTrackingEnabled(bool on) {
    if (moodTrackingEnabled == on) return;
    moodTrackingEnabled = on;
    _persist();
    notifyListeners();
    syncMoodReminder();
  }

  MoodEntry addMoodEntry({
    required DateTime date,
    required int mood,
    String notes = '',
    int? energy,
    int? stress,
    int? sleep,
    int? pain,
  }) {
    final existing = moodEntries.indexWhere((entry) => _sameDay(entry.date, date));
    final entry = MoodEntry(
      id: existing >= 0 ? moodEntries[existing].id : 'm${date.microsecondsSinceEpoch}-${_moodSeq++}',
      date: date,
      mood: mood.clamp(1, 5),
      notes: notes.trim(),
      energy: energy?.clamp(1, 5),
      stress: stress?.clamp(1, 5),
      sleep: sleep?.clamp(1, 5),
      pain: pain?.clamp(1, 5),
    );
    if (existing >= 0) {
      moodEntries[existing] = entry;
    } else {
      moodEntries.add(entry);
    }
    moodEntries.sort((a, b) => a.date.compareTo(b.date));
    _persist();
    notifyListeners();
    syncMoodReminder();
    return entry;
  }

  void removeMoodEntry(String id) {
    moodEntries.removeWhere((entry) => entry.id == id);
    _persist();
    notifyListeners();
  }

  MoodEntry? moodOn(DateTime date) => moodEntries.where((entry) => _sameDay(entry.date, date)).firstOrNull;

  MoodEntry? get todayMood => moodOn(DateTime.now());

  void syncMoodReminder() {
    if (!moodTrackingEnabled) {
      TrackingReminder.instance.cancelMood();
      return;
    }
    if (todayMood != null) {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      TrackingReminder.instance.scheduleMood(DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 19));
    } else {
      final now = DateTime.now();
      var when = DateTime(now.year, now.month, now.day, 19);
      if (!when.isAfter(now)) when = when.add(const Duration(days: 1));
      TrackingReminder.instance.scheduleMood(when);
    }
  }

  List<MoodEntry> moodForMonth(int year, int month) =>
      moodEntries.where((entry) => entry.date.year == year && entry.date.month == month).toList();

  double? get avgMoodWeek =>
      _averageMood(moodEntries.length > 7 ? moodEntries.sublist(moodEntries.length - 7) : moodEntries);

  static double? _averageMood(List<MoodEntry> entries) =>
      entries.isEmpty ? null : entries.fold(0, (sum, entry) => sum + entry.mood) / entries.length;

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}
