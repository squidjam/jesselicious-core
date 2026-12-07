part of 'fit_state.dart';

mixin PeriodState on FitCore {
  bool periodTrackingEnabled = false;
  final List<PeriodEntry> periodEntries = [];
  int _periodSeq = 0;

  void loadPeriod(Map<String, dynamic>? json) {
    periodTrackingEnabled = json?['on'] as bool? ?? false;
    periodEntries
      ..clear()
      ..addAll([
        for (final entry in (json?['log'] as List?) ?? const [])
          if (entry is Map) PeriodEntry.fromJson(entry.cast<String, dynamic>()),
      ])
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    _periodSeq = periodEntries.length;
  }

  Map<String, dynamic> periodJson() => {
    if (periodTrackingEnabled) 'on': true,
    if (periodEntries.isNotEmpty) 'log': periodEntries.map((entry) => entry.toJson()).toList(),
  };

  void setPeriodTrackingEnabled(bool on) {
    if (periodTrackingEnabled == on) return;
    periodTrackingEnabled = on;
    _persist();
    notifyListeners();
    syncPeriodReminder();
  }

  PeriodEntry addPeriodEntry({
    required DateTime startDate,
    DateTime? endDate,
    int? cycleLength,
    String notes = '',
    List<String> symptoms = const [],
  }) {
    final entry = PeriodEntry(
      id: 'p${startDate.microsecondsSinceEpoch}-${_periodSeq++}',
      startDate: startDate,
      endDate: endDate,
      cycleLength: cycleLength,
      notes: notes.trim(),
      symptoms: symptoms,
    );
    periodEntries
      ..add(entry)
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    _persist();
    notifyListeners();
    syncPeriodReminder();
    return entry;
  }

  void updatePeriodEntry(PeriodEntry entry) {
    final index = periodEntries.indexWhere((current) => current.id == entry.id);
    if (index < 0) return;
    periodEntries[index] = entry;
    _persist();
    notifyListeners();
    syncPeriodReminder();
  }

  void removePeriodEntry(String id) {
    periodEntries.removeWhere((entry) => entry.id == id);
    _persist();
    notifyListeners();
    syncPeriodReminder();
  }

  PeriodEntry? get lastPeriod => periodEntries.isEmpty ? null : periodEntries.last;

  PeriodEntry? get previousPeriod =>
      periodEntries.length < 2 ? null : periodEntries[periodEntries.length - 2];

  int? get avgCycleLength {
    if (periodEntries.length < 2) return null;
    final recent = periodEntries.length > 4 ? periodEntries.sublist(periodEntries.length - 4) : periodEntries;
    var total = 0;
    var count = 0;
    for (var index = 1; index < recent.length; index++) {
      final days = recent[index].startDate.difference(recent[index - 1].startDate).inDays;
      if (days > 0) {
        total += days;
        count++;
      }
    }
    return count == 0 ? null : (total / count).round();
  }

  int? get currentCycleDay {
    final last = lastPeriod;
    if (last == null) return null;
    final days = DateTime.now().difference(last.startDate).inDays;
    return days < 0 ? null : days + 1;
  }

  PeriodPhase? get currentPhase {
    final day = currentCycleDay;
    return day == null ? null : phaseForDay(day, cycleLength: avgCycleLength ?? 28);
  }

  DateTime? get nextExpectedPeriod {
    final last = lastPeriod;
    return last?.startDate.add(Duration(days: avgCycleLength ?? 28));
  }

  ({DateTime start, DateTime end})? get fertileWindow {
    final next = nextExpectedPeriod;
    if (next == null) return null;
    final cycle = avgCycleLength ?? 28;
    final ovulation = next.subtract(Duration(days: cycle - (cycle / 2).round()));
    return (start: ovulation.subtract(const Duration(days: 5)), end: ovulation.add(const Duration(days: 1)));
  }

  void syncPeriodReminder() {
    if (!periodTrackingEnabled) {
      TrackingReminder.instance.cancelPeriod();
      return;
    }
    final expected = nextExpectedPeriod;
    if (expected == null) return;
    final when = DateTime(expected.year, expected.month, expected.day - 2, 19);
    if (when.isAfter(DateTime.now())) TrackingReminder.instance.schedulePeriod(when);
  }

  bool isPeriodDay(DateTime date) => periodEntries.any((entry) {
    if (date.isBefore(entry.startDate)) return false;
    final end = entry.endDate;
    return end == null || !date.isAfter(end);
  });
}
