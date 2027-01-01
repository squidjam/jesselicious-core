const int kMaxDayCutoff = 6;

int dayCutoffHour = 0;

int _cutoff(int? value) => (value ?? dayCutoffHour).clamp(0, 23).toInt();

bool _isDayValue(DateTime time) =>
    time.hour == 0 && time.minute == 0 && time.second == 0 && time.millisecond == 0 && time.microsecond == 0;

DateTime logicalDayOf(DateTime time, {int? cutoffHour}) {
  final cutoff = _cutoff(cutoffHour);
  final early = cutoff > 0 && time.hour < cutoff && !_isDayValue(time);
  return DateTime(time.year, time.month, early ? time.day - 1 : time.day);
}

DateTime logicalDayOfInstant(DateTime time, {int? cutoffHour}) {
  final cutoff = _cutoff(cutoffHour);
  final early = cutoff > 0 && time.hour < cutoff;
  return DateTime(time.year, time.month, early ? time.day - 1 : time.day);
}

DateTime logicalAtClock(DateTime day, int hour, int minute, {int? cutoffHour}) {
  final base = DateTime(day.year, day.month, day.day);
  final normalizedHour = hour.clamp(0, 23).toInt();
  final normalizedMinute = minute.clamp(0, 59).toInt();
  final nextDay = _cutoff(cutoffHour) > 0 && normalizedHour < _cutoff(cutoffHour);
  return DateTime(base.year, base.month, base.day + (nextDay ? 1 : 0), normalizedHour, normalizedMinute);
}

DateTime dayOf(DateTime time) => logicalDayOf(time);

DateTime todayDate() => dayOf(DateTime.now());

DateTime atClock(DateTime day, int hour, int minute) => logicalAtClock(day, hour, minute);