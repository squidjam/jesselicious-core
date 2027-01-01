import 'dart:math' as math;

enum ProgressKind { manual, linear, double, volume, amrap, wave }

enum SetScheme { straight, topSet, pyramid }

class ProgressRule {
  const ProgressRule({
    this.kind = ProgressKind.linear,
    this.low = 8,
    this.high = 12,
    this.sets = 3,
    this.maxSets = 5,
    this.fails = 3,
    this.deloadPct = 10,
    this.maxRpe = 0,
    this.scheme = SetScheme.straight,
    this.dropPct = 10,
    this.tm = 0,
    this.since = 0,
    this.extra = 0,
  });

  final ProgressKind kind;
  final int low;
  final int high;
  final int sets;
  final int maxSets;
  final int fails;
  final int deloadPct;
  final double maxRpe;
  final SetScheme scheme;
  final int dropPct;
  final double tm;
  final int since;
  final int extra;

  bool get usesRange => kind == ProgressKind.double || kind == ProgressKind.volume;

  bool get allowsScheme => kind == ProgressKind.linear || kind == ProgressKind.double;

  SetScheme get activeScheme => allowsScheme ? scheme : SetScheme.straight;

  ProgressRule copyWith({
    ProgressKind? kind,
    int? low,
    int? high,
    int? sets,
    int? maxSets,
    int? fails,
    int? deloadPct,
    double? maxRpe,
    SetScheme? scheme,
    int? dropPct,
    double? tm,
    int? since,
    int? extra,
  }) {
    final lo = (low ?? this.low).clamp(1, 50).toInt();
    final hi = (high ?? this.high).clamp(lo + 1, 60).toInt();
    final base = (sets ?? this.sets).clamp(1, 10).toInt();
    return ProgressRule(
      kind: kind ?? this.kind,
      low: lo,
      high: hi,
      sets: base,
      maxSets: (maxSets ?? this.maxSets).clamp(base + 1, 12).toInt(),
      fails: (fails ?? this.fails).clamp(1, 6).toInt(),
      deloadPct: (deloadPct ?? this.deloadPct).clamp(5, 30).toInt(),
      maxRpe: _snapRpe(maxRpe ?? this.maxRpe),
      scheme: scheme ?? this.scheme,
      dropPct: (dropPct ?? this.dropPct).clamp(5, 25).toInt(),
      tm: math.max(0.0, tm ?? this.tm).toDouble(),
      since: since ?? this.since,
      extra: (extra ?? this.extra).clamp(0, 5).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'k': kind.index,
        'lo': low,
        'hi': high,
        's': sets,
        'ms': maxSets,
        'f': fails,
        'd': deloadPct,
        if (maxRpe > 0) 'r': maxRpe,
        if (scheme != SetScheme.straight) 'sc': scheme.index,
        if (dropPct != 10) 'dp': dropPct,
        if (tm > 0) 'tm': tm,
        if (since > 0) 'ws': since,
        if (extra > 0) 'x': extra,
      };

  factory ProgressRule.fromJson(Map<String, dynamic> json) {
    final kind = (json['k'] as num?)?.toInt() ?? ProgressKind.linear.index;
    final scheme = (json['sc'] as num?)?.toInt() ?? SetScheme.straight.index;
    return const ProgressRule().copyWith(
      kind: ProgressKind.values[kind.clamp(0, ProgressKind.values.length - 1).toInt()],
      low: (json['lo'] as num?)?.toInt(),
      high: (json['hi'] as num?)?.toInt(),
      sets: (json['s'] as num?)?.toInt(),
      maxSets: (json['ms'] as num?)?.toInt(),
      fails: (json['f'] as num?)?.toInt(),
      deloadPct: (json['d'] as num?)?.toInt(),
      maxRpe: (json['r'] as num?)?.toDouble(),
      scheme: SetScheme.values[scheme.clamp(0, SetScheme.values.length - 1).toInt()],
      dropPct: (json['dp'] as num?)?.toInt(),
      tm: (json['tm'] as num?)?.toDouble(),
      since: (json['ws'] as num?)?.toInt(),
      extra: (json['x'] as num?)?.toInt(),
    );
  }
}

const double kMinRpeCap = 7;
const double kMaxRpeCap = 9.5;

double _snapRpe(double value) {
  if (value < kMinRpeCap) return 0;
  return ((value * 2).round() / 2).clamp(kMinRpeCap, kMaxRpeCap).toDouble();
}

enum NextMove { up, reps, addSet, hold, deload, tough, wave }

class ProgressionTarget {
  const ProgressionTarget(this.reps, this.weight, {this.amrap = false});

  final int reps;
  final double weight;
  final bool amrap;
}

List<ProgressionTarget> progressionScheme({
  required ProgressRule rule,
  required double topWeight,
  required int reps,
  required int count,
  required double Function(double top, int percent) lighterBy,
}) {
  final sets = count.clamp(1, 12).toInt();
  return [
    for (var i = 0; i < sets; i++)
      if (i == 0 || rule.activeScheme == SetScheme.straight)
        ProgressionTarget(reps, topWeight)
      else if (rule.activeScheme == SetScheme.topSet)
        ProgressionTarget(reps, lighterBy(topWeight, rule.dropPct))
      else
        ProgressionTarget(reps + 2 * i, lighterBy(topWeight, math.min(rule.dropPct * i, 60).toInt())),
  ];
}

const kWavePct = [
  [65, 75, 85],
  [70, 80, 90],
  [75, 85, 95],
  [40, 50, 60],
];

const kWaveReps = [
  [5, 5, 5],
  [3, 3, 3],
  [5, 3, 1],
  [5, 5, 5],
];

List<ProgressionTarget> waveTargets({
  required int week,
  required double trainingMax,
  required int extra,
  required double Function(double weight) roundWeight,
}) {
  final index = week.clamp(0, 3).toInt();
  final light = index == 3;
  return [
    for (var i = 0; i < 3; i++)
      ProgressionTarget(
        kWaveReps[index][i],
        roundWeight(trainingMax * kWavePct[index][i] / 100),
        amrap: !light && i == 2,
      ),
    if (!light)
      for (var i = 0; i < extra.clamp(0, 5); i++)
        ProgressionTarget(
          kWaveReps[index][0],
          roundWeight(trainingMax * kWavePct[index][0] / 100),
        ),
  ];
}

class WaveHistoryEntry {
  const WaveHistoryEntry(this.dateMillis, this.workingReps);

  final int dateMillis;
  final List<int> workingReps;
}

class WaveCycleState {
  const WaveCycleState({required this.trainingMax, required this.since, required this.week, required this.rolled});

  final double trainingMax;
  final int since;
  final int week;
  final bool rolled;
}

WaveCycleState? calculateWaveCycle({
  required ProgressRule rule,
  required Iterable<WaveHistoryEntry> history,
  required double step,
  required double suggestedTrainingMax,
  required double Function(double weight) roundDeload,
}) {
  if (rule.kind != ProgressKind.wave) return null;
  var trainingMax = rule.tm > 0 ? rule.tm : suggestedTrainingMax;
  if (trainingMax <= 0) return null;

  var since = rule.since;
  var done = history.where((entry) => entry.dateMillis > since).toList()..sort((a, b) => a.dateMillis.compareTo(b.dateMillis));
  var rolled = false;
  while (done.length >= kWaveCycleWeeks) {
    var passed = true;
    for (var week = 0; week < 3; week++) {
      final reps = done[week].workingReps;
      final topReps = reps.length >= 3 ? reps[2] : (reps.isEmpty ? null : reps.last);
      if (topReps == null || topReps < kWaveReps[week][2]) passed = false;
    }
    trainingMax = passed
        ? trainingMax + math.max(0.0, step).toDouble()
        : roundDeload(trainingMax * (100 - rule.deloadPct) / 100);
    since = done[3].dateMillis;
    done = done.sublist(4);
    rolled = true;
  }
  return WaveCycleState(trainingMax: trainingMax, since: since, week: done.length, rolled: rolled);
}

const int kWaveCycleWeeks = 4; // Four weeks complete one wave cycle.
// Wave history is consumed in complete cycle groups.
