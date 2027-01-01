import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/phase_clock.dart';

void main() {
  final start = DateTime(2026, 3, 1, 10);
  DateTime at(int seconds) => start.add(Duration(seconds: seconds));
  const plan = [('heat', 600), ('rest', 120), ('heat', 600)];

  test('elapsed time and bounded phases stop at the plan end', () {
    final clock = PhaseClock(plan: plan, startedAt: start);

    expect(clock.total, 1320);
    expect(clock.elapsedAt(at(650)), 650);
    expect(clock.phase(at(650)), (index: 1, left: 70, into: 50));
    expect(clock.elapsedAt(at(5000)), 1320);
    expect(clock.endedAt(at(1319)), isFalse);
    expect(clock.endedAt(at(1320)), isTrue);
    expect(clock.elapsedAt(start.subtract(const Duration(minutes: 1))), 0);
  });

  test('open-ended phases continue after their planned duration', () {
    final clock = PhaseClock(plan: const [('cold', 120)], startedAt: start, openEnd: true);

    expect(clock.elapsedAt(at(300)), 300);
    expect(clock.endedAt(at(300)), isFalse);
    expect(clock.phase(at(300)), (index: 1, left: 0, into: 180));
    expect(clock.end, at(120));
    expect(clock.countFrom, start);
  });

  test('pause, resume, and phase skip keep countdown origin consistent', () {
    final paused = PhaseClock(plan: plan, startedAt: start).pause(at(100));
    expect(paused.elapsedAt(at(400)), 100);
    expect(paused.end, isNull);
    expect(paused.countFrom, isNull);

    final resumed = paused.resume(at(400));
    expect(resumed.elapsedAt(at(450)), 150);
    expect(resumed.end, at(1320 + 300));
    expect(resumed.countFrom, at(300));

    final skipped = PhaseClock(plan: plan, startedAt: start).skip(at(100));
    expect(skipped.phase(at(100)), (index: 1, left: 120, into: 0));
    expect(skipped.end, at(820));
    expect(skipped.countFrom, at(-500));
  });

  test('phase boundaries move with pause and skip operations', () {
    final clock = PhaseClock(plan: plan, startedAt: start);
    expect(clock.endsAt(at(650)), [(at: at(720), index: 1), (at: at(1320), index: 2)]);
    expect(clock.endsAt(at(2000)), isEmpty);

    final moved = clock.pause(at(100)).resume(at(160)).skip(at(160));
    expect(moved.endsAt(at(160)), [(at: at(280), index: 1), (at: at(880), index: 2)]);
  });

  test('serialization ignores unknown fields and preserves clock state', () {
    final clock = PhaseClock(
      plan: plan,
      startedAt: start,
      openEnd: true,
    ).pause(at(90)).resume(at(95)).skip(at(100));
    final restored = PhaseClock.fromJson({...clock.toJson(), 'future': 1})!;

    expect(restored.plan, plan);
    expect(restored.startedAt, start);
    expect(restored.openEnd, isTrue);
    expect(restored.pausedMs, 5000);
    expect(restored.skipSec, clock.skipSec);
    expect(restored.elapsedAt(at(700)), clock.elapsedAt(at(700)));
    expect(PhaseClock.fromJson(clock.pause(at(300)).toJson())!.pausedAt, at(300));
  });

  test('invalid plan entries are filtered and optional pause fields are clamped', () {
    expect(PhaseClock.fromJson({}), isNull);
    expect(
      PhaseClock.fromJson({
        's': 'not a date',
        'p': [
          ['heat', 60],
        ],
      }),
      isNull,
    );
    expect(
      PhaseClock.fromJson({
        's': start.toIso8601String(),
        'p': [
          ['heat', 0],
          'unknown',
        ],
      }),
      isNull,
    );

    final tolerant = PhaseClock.fromJson({
      's': start.toIso8601String(),
      'p': [
        ['heat', 60],
        'unknown',
        ['cold', -5],
        ['rest', 90.9],
      ],
      'pm': -5,
      'pa': 3,
      'sk': -2,
    })!;
    expect(tolerant.plan, [('heat', 60), ('rest', 90)]);
    expect(tolerant.pausedMs, 0);
    expect(tolerant.paused, isFalse);
    expect(tolerant.skipSec, 0);
  });

  test('local persisted-data limits reject oversized plans and phase durations', () {
    final startIso = start.toIso8601String();
    expect(
      PhaseClock.fromJson({
        's': startIso,
        'p': List.generate(41, (_) => ['heat', 1]),
      }),
      isNull,
    );
    expect(
      PhaseClock.fromJson({
        's': startIso,
        'p': [
          ['heat', 86401],
        ],
      }),
      isNull,
    );
  });
}
