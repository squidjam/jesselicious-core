import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/gymkeeper_backup.dart';
import 'package:jesselicious/services/realm_reader.dart';
import 'package:jesselicious/services/workout_import.dart';

void main() {
  final file = File('test/fixtures/import/gymkeeper_diary.dbi');
  final missing = file.existsSync() ? null : 'needs the private GymKeeper sample in test/fixtures';
  final bytes = missing == null ? file.readAsBytesSync() : <int>[];

  test('detects a GymKeeper backup and rejects non-Realm files', () {
    expect(RealmDb.looksLikeRealm(bytes), isTrue);
    expect(RealmDb.looksLikeRealm([1, 2, 3]), isFalse);
    expect(parseGymKeeper([1, 2, 3]), isNull);
  }, skip: missing);

  test('reads days, exercises, and sets in order', () {
    final r = parseGymKeeper(bytes)!;
    expect(r.format, ImportFormat.gymkeeper);
    expect(r.sessions.length, 5);
    final last = r.sessions.last;
    expect((last.date.year, last.date.month, last.date.day), (2026, 12, 4));
    expect(last.durationSec, 36 * 60);
    expect(last.exercises.map((e) => e.name).toList(), ['Squat', 'Bulgarian Split Squat', 'Decline Push Up']);
    expect(last.exercises[1].sets.map((s) => s.reps).toList(), [30, 25, 20, 20, 18, 17]);
    expect(last.exercises[2].sets.last.note, '+');
    expect(last.exercises[2].sets.every((s) => s.weightKg == 0), isTrue);
    expect(last.exercises[0].muscle, 'quads');
  }, skip: missing);

  test('finds the backup inside a zip', () {
    final zip = ZipEncoder().encode(
      Archive()
        ..addFile(ArchiveFile('notes.txt', 2, [1, 2]))
        ..addFile(ArchiveFile('diary.dbi', bytes.length, bytes)),
    );
    expect(parseGymKeeperZip(zip)!.sessions.length, 5);
  }, skip: missing);

  test('rejects malformed Realm headers and archives', () {
    expect(RealmDb.open([1, 2, 3]), isNull);
    expect(RealmDb.open([for (var i = 0; i < 65; i++) i == 16 ? 0x54 : 0]), isNull);
    expect(parseGymKeeper([1, 2, 3]), isNull);
    expect(parseGymKeeperZip([1, 2, 3]), isNull);
    final emptyZip = ZipEncoder().encode(Archive()..addFile(ArchiveFile('notes.txt', 4, [1, 2, 3, 4])));
    expect(parseGymKeeperZip(emptyZip), isNull);
  });
}
