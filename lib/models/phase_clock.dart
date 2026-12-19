import 'dart:math' as math;

({int index, int left, int into}) phaseAt(List<(String, int)> plan, int elapsed) {
  var at = 0;
  for (var i = 0; i < plan.length; i++) {
    final length = plan[i].$2;
    if (elapsed < at + length) return (index: i, left: at + length - elapsed, into: elapsed - at);
    at += length;
  }
  return (index: plan.length, left: 0, into: elapsed - at);
}

class PhaseClock {
  const PhaseClock({
    required this.plan,
    required this.startedAt,
    this.openEnd = false,
    this.pausedMs = 0,
    this.pausedAt,
    this.skipSec = 0,
  });

  final List<(String, int)> plan;
  final DateTime startedAt;
  final bool openEnd;
  final int pausedMs;
  final DateTime? pausedAt;
  final int skipSec;

  bool get paused => pausedAt != null;
  int get total => plan.fold(0, (a, p) => a + p.$2);

  int elapsedAt(DateTime now) {
    final ms = (pausedAt ?? now).difference(startedAt).inMilliseconds - pausedMs;
    final seconds = math.max(0, ms ~/ 1000 + skipSec);
    return openEnd ? seconds : math.min(seconds, total);
  }

  ({int index, int left, int into}) phase(DateTime now) => phaseAt(plan, elapsedAt(now));
  bool endedAt(DateTime now) => !openEnd && elapsedAt(now) >= total;
  DateTime? get end =>
      paused ? null : startedAt.add(Duration(milliseconds: (total - skipSec) * 1000 + pausedMs));

  List<({DateTime at, int index})> endsAt(DateTime now) {
    if (paused) return const [];
    final ends = <({DateTime at, int index})>[];
    var seconds = 0;
    for (final (index, phase) in plan.indexed) {
      seconds += phase.$2;
      final at = startedAt.add(Duration(milliseconds: (seconds - skipSec) * 1000 + pausedMs));
      if (at.isAfter(now)) ends.add((at: at, index: index));
    }
    return ends;
  }

  PhaseClock pause(DateTime at) => paused ? this : _copy(pausedAt: at);

  PhaseClock resume(DateTime at) {
    final since = pausedAt;
    if (since == null) return this;
    return _copy(pausedMs: pausedMs + math.max(0, at.difference(since).inMilliseconds), resume: true);
  }

  PhaseClock skip(DateTime at) {
    final current = phase(at);
    return current.index >= plan.length ? this : _copy(skipSec: skipSec + current.left);
  }

  PhaseClock _copy({int? pausedMs, DateTime? pausedAt, bool resume = false, int? skipSec}) => PhaseClock(
    plan: plan,
    startedAt: startedAt,
    openEnd: openEnd,
    pausedMs: pausedMs ?? this.pausedMs,
    pausedAt: resume ? null : pausedAt ?? this.pausedAt,
    skipSec: skipSec ?? this.skipSec,
  );

  Map<String, dynamic> toJson() => {
    'p': [
      for (final (kind, seconds) in plan) [kind, seconds],
    ],
    's': startedAt.toIso8601String(),
    if (openEnd) 'o': true,
    if (pausedMs > 0) 'pm': pausedMs,
    if (pausedAt != null) 'pa': pausedAt!.toIso8601String(),
    if (skipSec > 0) 'sk': skipSec,
  };

  static PhaseClock? fromJson(Map<String, dynamic> json) {
    final started = DateTime.tryParse(json['s'] is String ? json['s'] as String : '');
    final rawPlan = json['p'];
    if (started == null || rawPlan is! List || rawPlan.isEmpty || rawPlan.length > 40) return null;
    final plan = <(String, int)>[];
    for (final item in rawPlan) {
      if (item is! List ||
          item.length != 2 ||
          item[0] is! String ||
          item[1] is! int ||
          (item[1] as int) <= 0 ||
          (item[1] as int) > 86400) {
        return null;
      }
      plan.add((item[0] as String, item[1] as int));
    }
    int count(Object? value) => value is num ? math.max(0, value.toInt()) : 0;
    final paused = json['pa'];
    if (paused != null && (paused is! String || DateTime.tryParse(paused) == null)) return null;
    return PhaseClock(
      plan: plan,
      startedAt: started,
      openEnd: json['o'] == true,
      pausedMs: count(json['pm']),
      pausedAt: paused == null ? null : DateTime.parse(paused as String),
      skipSec: count(json['sk']),
    );
  }
}
