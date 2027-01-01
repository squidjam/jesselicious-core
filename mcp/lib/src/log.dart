const _lbPerKg = 2.2046226218;
const _warmup = 1;

class Lift {
  Lift(this.reps, this.kg, {this.kind = 0, this.rpe, this.sec, this.km});

  final int reps;
  final double kg;
  final int kind;
  final double? rpe;
  final int? sec;
  final double? km;

  bool get warmup => kind == _warmup;
  double get e1rm =>
      reps <= 0 || kg <= 0 ? 0 : (reps == 1 ? kg : kg * (1 + reps / 30));

  static Lift fromJson(Map json) => Lift(
    (json['r'] as num?)?.toInt() ?? 0,
    (json['w'] as num?)?.toDouble() ?? 0,
    kind: (json['k'] as num?)?.toInt() ?? 0,
    rpe: (json['e'] as num?)?.toDouble(),
    sec: (json['t'] as num?)?.toInt(),
    km: (json['km'] as num?)?.toDouble(),
  );
}

class Move {
  Move(this.name, this.muscle, this.sets);

  final String name;
  final String muscle;
  final List<Lift> sets;

  List<Lift> get work => [
    for (final set in sets)
      if (!set.warmup) set,
  ];
  double get volume =>
      work.fold(0.0, (total, set) => total + set.reps * set.kg);

  static Move fromJson(Map json) =>
      Move('${json['n'] ?? json['id'] ?? '?'}', '${json['p'] ?? ''}', [
        for (final set in (json['s'] as List?) ?? const [])
          if (set is Map) Lift.fromJson(set),
      ]);
}

class Workout {
  Workout(
    this.date,
    this.seconds,
    this.moves, {
    this.name,
    this.sleep,
    this.energy,
    this.stars,
    this.hrAvg,
  });

  final DateTime date;
  final int seconds;
  final List<Move> moves;
  final String? name;
  final int? sleep;
  final int? energy;
  final int? stars;
  final int? hrAvg;

  int get sets => moves.fold(0, (total, move) => total + move.work.length);
  double get volume => moves.fold(0.0, (total, move) => total + move.volume);

  static Workout? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final date = DateTime.tryParse('${raw['d']}');
    if (date == null) return null;
    return Workout(
      date,
      (raw['dur'] as num?)?.toInt() ?? 0,
      [
        for (final move in (raw['ex'] as List?) ?? const [])
          if (move is Map) Move.fromJson(move),
      ],
      name: raw['n'] as String?,
      sleep: (raw['sl'] as num?)?.toInt(),
      energy: (raw['en'] as num?)?.toInt(),
      stars: (raw['stars'] as num?)?.toInt(),
      hrAvg: (raw['hra'] as num?)?.toInt(),
    );
  }
}

class TrainingLog {
  TrainingLog(Map<String, dynamic> state, {DateTime? now})
    : now = now ?? DateTime.now(),
      lb = state['units'] == 'lb',
      profile = (state['profile'] as Map?) ?? const {},
      weekStart =
          const [
            DateTime.monday,
            DateTime.saturday,
            DateTime.sunday,
          ].contains(state['weekStart'])
          ? state['weekStart'] as int
          : DateTime.monday,
      workouts = [
        for (final session in (state['sessions'] as List?) ?? const [])
          ?Workout.fromJson(session),
      ]..sort((a, b) => b.date.compareTo(a.date)),
      weights = [
        for (final item in (state['bodyweight'] as List?) ?? const [])
          if (item is Map &&
              DateTime.tryParse('${item['d']}') != null &&
              item['kg'] is num)
            (DateTime.parse('${item['d']}'), (item['kg'] as num).toDouble()),
      ]..sort((a, b) => a.$1.compareTo(b.$1));

  final DateTime now;
  final bool lb;
  final Map profile;
  final int weekStart;
  final List<Workout> workouts;
  final List<(DateTime, double)> weights;

  String get unit => lb ? 'lb' : 'kg';
  String mass(double kg) => _num(lb ? kg * _lbPerKg : kg);
  int get weeklyGoal => (profile['goal'] as num?)?.toInt() ?? 4;

  DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);

  DateTime weekOf(DateTime date) {
    final day = _day(date);
    return day.subtract(Duration(days: (day.weekday - weekStart + 7) % 7));
  }

  List<Workout> since(int days) {
    final from = _day(now).subtract(Duration(days: days - 1));
    return [
      for (final workout in workouts)
        if (!workout.date.isBefore(from)) workout,
    ];
  }

  int get goalStreak {
    var week = weekOf(now);
    final counts = <DateTime, int>{};
    for (final workout in workouts) {
      final key = weekOf(workout.date);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    var streak = 0;
    if ((counts[week] ?? 0) < weeklyGoal) {
      week = week.subtract(const Duration(days: 7));
    }
    while ((counts[week] ?? 0) >= weeklyGoal) {
      streak++;
      week = week.subtract(const Duration(days: 7));
    }
    return streak;
  }

  String overview() {
    final out = StringBuffer();
    final name = profile['name'];
    final birthday = DateTime.tryParse('${profile['bday'] ?? ''}');
    final age = birthday != null
        ? now.year -
              birthday.year -
              (now.month < birthday.month ||
                      (now.month == birthday.month && now.day < birthday.day)
                  ? 1
                  : 0)
        : profile['born'] is num
        ? now.year - (profile['born'] as num).toInt()
        : (profile['age'] as num?)?.toInt();
    final weight = weights.isNotEmpty
        ? weights.last.$2
        : (profile['w'] as num?)?.toDouble();
    out.writeln(
      [
        if (name is String && name.isNotEmpty) 'Name: $name',
        if (profile['sex'] is String) 'Sex: ${profile['sex']}',
        if (age != null) 'Age: $age',
        if (profile['h'] is num)
          'Height: ${_num((profile['h'] as num).toDouble())} cm',
        if (weight != null) 'Body weight: ${mass(weight)} $unit',
      ].join(' · '),
    );
    out.writeln('Units: $unit · Weekly goal: $weeklyGoal workouts');
    final thisWeek = workouts
        .where((workout) => !workout.date.isBefore(weekOf(now)))
        .length;
    out.writeln(
      'Workouts: ${workouts.length} in total, ${since(7).length} in the last 7 days, '
      '${since(30).length} in the last 30 days, $thisWeek this week',
    );
    out.writeln('Weeks in a row reaching the goal: $goalStreak');
    if (workouts.isNotEmpty) {
      final last = workouts.first;
      final ago = _day(now).difference(_day(last.date)).inDays;
      out.writeln(
        'Last workout: ${_date(last.date)} (${ago == 0
            ? 'today'
            : ago == 1
            ? 'yesterday'
            : '$ago days ago'})'
        '${last.name == null ? '' : ' · ${last.name}'}',
      );
    }
    return out.toString().trim();
  }

  String listWorkouts({int days = 7, int limit = 20}) {
    final picked = since(days).take(limit).toList();
    if (picked.isEmpty) return 'No workouts in the last $days days.';
    return [for (final workout in picked) _workout(workout)].join('\n\n');
  }

  String _workout(Workout workout) {
    final head = [
      '${_date(workout.date)} ${_clock(workout.date)}',
      if (workout.name != null && workout.name!.isNotEmpty) workout.name!,
      if (workout.seconds > 0) '${(workout.seconds / 60).round()} min',
      _count(workout.sets, 'set'),
      if (workout.volume > 0) 'volume ${mass(workout.volume)} $unit',
      if (workout.hrAvg != null) 'avg HR ${workout.hrAvg}',
      if (workout.sleep != null) 'sleep ${workout.sleep}/5',
      if (workout.energy != null) 'energy ${workout.energy}/5',
      if (workout.stars != null) 'rating ${workout.stars}/5',
    ].join(' · ');
    return [
      head,
      for (final move in workout.moves) '  ${move.name}: ${_sets(move.sets)}',
    ].join('\n');
  }

  String _sets(List<Lift> sets) => sets.map(_set).join(', ');

  String _set(Lift set) {
    final parts = <String>[];
    if (set.km != null && set.km! > 0) {
      parts.add(
        '${_num(lb ? set.km! / 1.609344 : set.km!)} ${lb ? 'mi' : 'km'}',
      );
    }
    if (set.sec != null && set.sec! > 0) parts.add(_duration(set.sec!));
    if (set.reps > 0) {
      parts.add(
        set.kg > 0 ? '${set.reps}×${mass(set.kg)}' : '${set.reps} reps',
      );
    }
    var text = parts.isEmpty ? '-' : parts.join(' in ');
    if (set.rpe != null) text += ' @RPE ${_num(set.rpe!)}';
    if (set.warmup) text += ' (warm-up)';
    return text;
  }

  List<String> exerciseNames() {
    final seen = <String>{};
    for (final workout in workouts) {
      for (final move in workout.moves) {
        seen.add(move.name);
      }
    }
    return seen.toList();
  }

  String exerciseHistory(String query, {int limit = 20}) {
    final normalized = query.trim().toLowerCase();
    final names = exerciseNames();
    final exact = names
        .where((name) => name.toLowerCase() == normalized)
        .toList();
    final hits = exact.isNotEmpty
        ? exact
        : names
              .where((name) => name.toLowerCase().contains(normalized))
              .toList();
    if (hits.isEmpty) return 'No logged exercise matches "$query".';
    if (hits.length > 1) {
      return 'Several exercises match "$query": ${hits.join(', ')}. Ask again with one of these names.';
    }
    final name = hits.single;
    final rows = <String>[];
    for (final workout in workouts) {
      for (final move in workout.moves) {
        if (move.name != name) continue;
        final best = move.work.fold<Lift?>(
          null,
          (a, set) => a == null || set.e1rm > a.e1rm ? set : a,
        );
        rows.add(
          [
            _date(workout.date),
            _sets(move.sets),
            if (best != null && best.e1rm > 0)
              'est. 1RM ${mass(best.e1rm)} $unit',
            if (move.volume > 0) 'volume ${mass(move.volume)} $unit',
          ].join(' · '),
        );
      }
      if (rows.length >= limit) break;
    }
    return '$name, newest first:\n${rows.join('\n')}';
  }

  String records({int limit = 30}) {
    final best =
        <
          String,
          ({Lift top, DateTime topAt, Lift e1, DateTime e1At, DateTime last})
        >{};
    for (final workout in workouts) {
      for (final move in workout.moves) {
        for (final set in move.work) {
          if (set.kg <= 0 || set.reps <= 0) continue;
          final current = best[move.name];
          if (current == null) {
            best[move.name] = (
              top: set,
              topAt: workout.date,
              e1: set,
              e1At: workout.date,
              last: workout.date,
            );
            continue;
          }
          best[move.name] = (
            top: set.kg > current.top.kg ? set : current.top,
            topAt: set.kg > current.top.kg ? workout.date : current.topAt,
            e1: set.e1rm > current.e1.e1rm ? set : current.e1,
            e1At: set.e1rm > current.e1.e1rm ? workout.date : current.e1At,
            last: current.last,
          );
        }
      }
    }
    if (best.isEmpty) return 'No weighted sets logged yet.';
    final rows = best.entries.toList()
      ..sort((a, b) => b.value.last.compareTo(a.value.last));
    return [
      for (final entry in rows.take(limit))
        '${entry.key}: heaviest ${entry.value.top.reps}×${mass(entry.value.top.kg)} $unit (${_date(entry.value.topAt)}), '
            'best est. 1RM ${mass(entry.value.e1.e1rm)} $unit from '
            '${entry.value.e1.reps}×${mass(entry.value.e1.kg)} (${_date(entry.value.e1At)})',
    ].join('\n');
  }

  String weeks({int count = 8}) {
    final first = weekOf(now).subtract(Duration(days: 7 * (count - 1)));
    final rows = <String>[];
    for (var i = count - 1; i >= 0; i--) {
      final start = first.add(Duration(days: 7 * i));
      final end = start.add(const Duration(days: 7));
      final inWeek = [
        for (final workout in workouts)
          if (!workout.date.isBefore(start) && workout.date.isBefore(end))
            workout,
      ];
      final muscles = <String, int>{};
      for (final workout in inWeek) {
        for (final move in workout.moves) {
          if (move.muscle.isEmpty || move.work.isEmpty) continue;
          muscles[move.muscle] = (muscles[move.muscle] ?? 0) + move.work.length;
        }
      }
      final top =
          (muscles.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
              .take(4);
      rows.add(
        [
          'Week of ${_date(start)}',
          _count(inWeek.length, 'workout'),
          '${(inWeek.fold(0, (a, workout) => a + workout.seconds) / 60).round()} min',
          _count(inWeek.fold(0, (a, workout) => a + workout.sets), 'set'),
          'volume ${mass(inWeek.fold(0.0, (a, workout) => a + workout.volume))} $unit',
          if (top.isNotEmpty)
            'most sets: ${top.map((entry) => '${entry.key} ${entry.value}').join(', ')}',
        ].join(' · '),
      );
    }
    return rows.join('\n');
  }

  String bodyWeight({int days = 90}) {
    final from = _day(now).subtract(Duration(days: days - 1));
    final picked = [
      for (final entry in weights)
        if (!entry.$1.isBefore(from)) entry,
    ];
    if (picked.isEmpty) return 'No body weight logged in the last $days days.';
    final change = picked.last.$2 - picked.first.$2;
    return [
      for (final entry in picked) '${_date(entry.$1)}: ${mass(entry.$2)} $unit',
      if (picked.length > 1)
        'Change: ${change >= 0 ? '+' : '-'}${mass(change.abs())} $unit',
    ].join('\n');
  }

  static String _count(int value, String word) =>
      '$value $word${value == 1 ? '' : 's'}';
  static String _two(int value) => value.toString().padLeft(2, '0');
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static String _date(DateTime date) =>
      '${date.year}-${_two(date.month)}-${_two(date.day)} ${_days[date.weekday - 1]}';
  static String _clock(DateTime date) =>
      '${_two(date.hour)}:${_two(date.minute)}';

  static String _duration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = seconds % 3600 ~/ 60;
    final remainder = seconds % 60;
    return hours > 0
        ? '$hours:${_two(minutes)}:${_two(remainder)}'
        : '$minutes:${_two(remainder)}';
  }

  static String _num(double value) {
    final rounded = (value * 10).round() / 10;
    return rounded == rounded.roundToDouble()
        ? '${rounded.round()}'
        : rounded.toStringAsFixed(1);
  }
}
