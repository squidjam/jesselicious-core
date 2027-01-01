import '../models/period.dart';

enum PeriodProductTimerStatus { none, active, overdue, stopped }

enum PeriodProductTimerSource { measured, fallback }

class PeriodProductTimerEstimate {
  const PeriodProductTimerEstimate({
    required this.status,
    this.startedAt,
    this.dueAt,
    this.source,
    this.fullnessPercent,
    this.ratePercentPerHour,
  });

  final PeriodProductTimerStatus status;
  final DateTime? startedAt;
  final DateTime? dueAt;
  final PeriodProductTimerSource? source;
  final int? fullnessPercent;
  final double? ratePercentPerHour;
}

class PeriodProductTimer {
  PeriodProductTimer._();

  static const targetFullnessPercent = 80.0;
  static const minimumMeasuredRates = 2;
  static const maximumProjection = Duration(hours: 24);

  static PeriodProductTimerEstimate estimate({
    required Iterable<PeriodDayLog> logs,
    required DateTime now,
    int? fallbackIntervalMinutes,
  }) {
    final events = <_IndexedProductEvent>[];
    var order = 0;
    for (final log in logs) {
      if (log.source != PeriodDayLogSource.local) continue;
      for (final event in log.productEvents) {
        if (!event.at.isAfter(now)) events.add(_IndexedProductEvent(event, order));
        order++;
      }
    }
    events.sort((a, b) {
      final byTime = a.event.at.compareTo(b.event.at);
      return byTime == 0 ? a.order.compareTo(b.order) : byTime;
    });

    final ratesByProfile = <String, List<double>>{};
    PeriodProductEvent? activeStart;
    String? activeProfile;
    var activeReadings = <_ProductReading>[];
    var stopped = false;

    void finishRun() {
      final profile = activeProfile;
      if (profile == null) return;
      final rates = ratesByProfile.putIfAbsent(profile, () => []);
      for (var index = 1; index < activeReadings.length; index++) {
        final previous = activeReadings[index - 1];
        final current = activeReadings[index];
        final elapsedHours = current.at.difference(previous.at).inMicroseconds / Duration.microsecondsPerHour;
        final increase = current.fullnessPercent - previous.fullnessPercent;
        if (elapsedHours > 0 && increase > 0) rates.add(increase / elapsedHours);
      }
    }

    void addReading(PeriodProductEvent event) {
      final fullness = event.fullnessPercent;
      if (activeStart == null ||
          _profileKey(event) != activeProfile ||
          fullness == null ||
          fullness < 0 ||
          fullness > 100 ||
          activeReadings.isNotEmpty && !event.at.isAfter(activeReadings.last.at)) {
        return;
      }
      activeReadings.add(_ProductReading(event.at, fullness.toDouble()));
    }

    for (final indexed in events) {
      final event = indexed.event;
      switch (event.action) {
        case PeriodProductAction.changed:
          if (activeStart != null) {
            addReading(event);
            finishRun();
          }
          activeStart = event;
          activeProfile = _profileKey(event);
          activeReadings = [_ProductReading(event.at, 0)];
          stopped = false;
        case PeriodProductAction.checked:
          addReading(event);
        case PeriodProductAction.stopped:
          if (activeStart != null) {
            addReading(event);
            finishRun();
          }
          activeStart = null;
          activeProfile = null;
          activeReadings = [];
          stopped = true;
      }
    }

    if (activeStart == null) {
      return PeriodProductTimerEstimate(
        status: stopped ? PeriodProductTimerStatus.stopped : PeriodProductTimerStatus.none,
      );
    }

    finishRun();
    final activeReadingsOnly = activeReadings
        .where((reading) => reading.at.isAfter(activeStart!.at))
        .toList();
    final latestReading = activeReadingsOnly.isEmpty ? null : activeReadingsOnly.last;
    final rates = ratesByProfile[activeProfile] ?? const <double>[];
    DateTime? dueAt;
    PeriodProductTimerSource? source;
    double? rate;
    int? fullnessPercent = latestReading?.fullnessPercent.round();

    if (activeProfile != null && rates.length >= minimumMeasuredRates) {
      final recentRates = rates.length > 5 ? rates.sublist(rates.length - 5) : rates;
      final sortedRates = [...recentRates]..sort();
      rate = sortedRates.length.isOdd
          ? sortedRates[sortedRates.length ~/ 2]
          : (sortedRates[sortedRates.length ~/ 2 - 1] + sortedRates[sortedRates.length ~/ 2]) / 2;
      final currentFullness = latestReading?.fullnessPercent ?? 0;
      final remaining = (targetFullnessPercent - currentFullness).clamp(0, targetFullnessPercent);
      final remainingMinutes = (remaining / rate * 60).round();
      final from = latestReading?.at ?? activeStart.at;
      final projected = from.add(Duration(minutes: remainingMinutes));
      final cap = activeStart.at.add(maximumProjection);
      dueAt = projected.isAfter(cap) ? cap : projected;
      source = PeriodProductTimerSource.measured;
    } else if (fallbackIntervalMinutes != null &&
        fallbackIntervalMinutes >= 60 &&
        fallbackIntervalMinutes <= 24 * 60) {
      dueAt = activeStart.at.add(Duration(minutes: fallbackIntervalMinutes));
      source = PeriodProductTimerSource.fallback;
      rate = null;
      fullnessPercent = latestReading?.fullnessPercent.round();
    }

    return PeriodProductTimerEstimate(
      status: dueAt == null || dueAt.isAfter(now)
          ? PeriodProductTimerStatus.active
          : PeriodProductTimerStatus.overdue,
      startedAt: activeStart.at,
      dueAt: dueAt,
      source: source,
      fullnessPercent: fullnessPercent,
      ratePercentPerHour: rate,
    );
  }

  static String? _profileKey(PeriodProductEvent event) {
    if (event.profileId == null && event.capacityMl == null && event.absorbency == null) return null;
    return '${event.product.name}|${event.profileId ?? ''}|${event.capacityMl ?? ''}|${event.absorbency?.name ?? ''}';
  }
}

enum PeriodProductReminderKind { lead, overdue }

class PeriodProductReminderPlan {
  const PeriodProductReminderPlan({required this.kind, required this.at});

  final PeriodProductReminderKind kind;
  final DateTime at;
}

List<PeriodProductReminderPlan> planPeriodProductReminders({
  required DateTime? dueAt,
  required DateTime now,
  required int leadMinutes,
  int overdueDelayMinutes = 60,
}) {
  if (dueAt == null) return const [];
  final plans = <PeriodProductReminderPlan>[];
  final leadAt = dueAt.subtract(Duration(minutes: leadMinutes.clamp(0, 24 * 60)));
  if (leadAt.isAfter(now)) {
    plans.add(PeriodProductReminderPlan(kind: PeriodProductReminderKind.lead, at: leadAt));
  }
  final overdueAt = dueAt.add(Duration(minutes: overdueDelayMinutes.clamp(1, 24 * 60)));
  if (overdueAt.isAfter(now)) {
    plans.add(PeriodProductReminderPlan(kind: PeriodProductReminderKind.overdue, at: overdueAt));
  }
  return plans;
}

class _IndexedProductEvent {
  const _IndexedProductEvent(this.event, this.order);

  final PeriodProductEvent event;
  final int order;
}

class _ProductReading {
  const _ProductReading(this.at, this.fullnessPercent);

  final DateTime at;
  final double fullnessPercent;
}
