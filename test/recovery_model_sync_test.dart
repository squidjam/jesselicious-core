import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/recovery.dart';

void main() {
  test('recovery model exports helpers and updates entry reviews', () {
    setAppLanguage('en');
    final entry = RecoveryEntry(
      id: 'r1',
      kind: 'sauna',
      date: DateTime(2026, 12, 30),
      sec: 60,
      restSec: 10,
      feel: 2,
      note: 'before',
      holds: const [30],
    );
    final reviewed = entry.withReview(feel: 5, note: 'after');

    expect(reviewed.feel, 5);
    expect(reviewed.note, 'after');
    expect(reviewed.restSec, 10);
    expect(reviewed.holds, [30]);
    expect(clockOf(65), '1:05');
    expect(recoveryKindName('sauna'), t.recoveryKindSauna);
    expect(recoveryPhaseName('heat'), t.recoveryHeat);
    expect(phaseAt([('heat', 60), ('rest', 10)], 60), (index: 1, left: 10, into: 0));
    expect(
      recoverySummary((heat: 60, cold: 30, rest: 0, rounds: 2)),
      '${t.recoveryHeat} 1:00 · ${t.recoveryCold} 0:30 · ${t.recoveryRoundsCount(2)}',
    );
  });

  test('active recovery JSON preserves notes/skips and rejects invalid skip values', () {
    final start = DateTime(2026, 12, 30, 12);
    final session = RecoverySession.start('sauna', [('heat', 60)], start, note: 'steady');
    final skipped = session.withClock(session.clock, skipped: const {0: 10});
    final restored = RecoverySession.fromJson(skipped.toJson())!;

    expect(restored.note, 'steady');
    expect(restored.skipped, {0: 10});
    expect(restored.withClock(restored.clock).skipped, {0: 10});
    expect(restored.doneAt(start.add(const Duration(seconds: 30))).heat, 20);

    final legacy = Map<String, dynamic>.from(skipped.toJson())
      ..remove('n')
      ..remove('skips');
    expect(RecoverySession.fromJson(legacy)!.note, isEmpty);
    expect(RecoverySession.fromJson(legacy)!.skipped, isEmpty);

    final invalid = Map<String, dynamic>.from(skipped.toJson())..['skips'] = {'0': 61};
    expect(RecoverySession.fromJson(invalid), isNull);
  });
}
