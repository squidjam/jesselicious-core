import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/exercise_catalog.dart';
import 'package:jesselicious/models/exercise.dart';
import 'package:jesselicious/models/note.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/backup_zip.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/media_store.dart';
import 'package:jesselicious/services/progress_reminder.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sync/sync.dart' as tracked_sync;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  final png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4]);
  final mp4 = Uint8List.fromList(List<int>.generate(64, (i) => i));

  final pushUp = kExercises.firstWhere((e) => e.equipment == 'Bodyweight');
  final bench = kExercises.firstWhere((e) => e.equipment == 'Barbell');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    tmp = await Directory.systemTemp.createTemp('jesselicious_media');
    MediaStore.directory = tmp.path;
    ProgressReminder.instance.enabled = false;
    fit.resetAllData();
  });

  tearDown(() async {
    MediaStore.directory = null;
    if (tmp.existsSync()) await tmp.delete(recursive: true);
  });

  Future<String> source(String name, Uint8List bytes) async {
    final f = File('${tmp.path}/$name');
    await f.writeAsBytes(bytes, flush: true);
    return f.path;
  }

  test('the zip keeps the data json and renames the media after the exercise', () async {
    await fit.attachExerciseMedia(pushUp.id, await source('IMG_1800.png', png));
    await fit.attachExerciseMedia(bench.id, await source('clip.mp4', mp4));

    final archive = ZipDecoder().decodeBytes(await buildBackupZip());
    final names = archive.files.map((f) => f.name).toList();

    expect(names, contains(kBackupJsonEntry));
    expect(names, contains('media/images/${slugify(exerciseName(pushUp))}.png'));
    expect(names, contains('media/videos/${slugify(exerciseName(bench))}.mp4'));
    expect(archive.findFile('media/images/${slugify(exerciseName(pushUp))}.png')!.readBytes(), png);

    final data =
        jsonDecode(utf8.decode(archive.findFile(kBackupJsonEntry)!.readBytes()!)) as Map<String, dynamic>;
    expect((data['media'] as Map)[pushUp.id], 'media/images/${slugify(exerciseName(pushUp))}.png');
  });

  test('only sync archives include the tracked change ledger', () async {
    final ordinary = ZipDecoder().decodeBytes(await buildBackupZip());
    final ledger = {'version': 1, 'device': 'device-a'};
    final synced = ZipDecoder().decodeBytes(await buildBackupZip(ledger: ledger));

    expect(ordinary.findFile(tracked_sync.syncLedgerEntry), isNull);
    expect(synced.findFile(tracked_sync.syncLedgerEntry), isNotNull);
    expect(jsonDecode(utf8.decode(synced.findFile(tracked_sync.syncLedgerEntry)!.readBytes()!)), ledger);
  });

  test('GymMane export uses its backup entry and preserves data and media', () async {
    fit.updateProfile(name: 'Alex');
    await fit.attachExerciseMedia(pushUp.id, await source('photo.png', png));
    final zip = await buildBackupZip(gymManeCompatible: true);
    final archive = ZipDecoder().decodeBytes(zip);
    expect(archive.findFile(kLegacyBackupJsonEntry), isNotNull);
    expect(archive.findFile(kBackupJsonEntry), isNull);
    final data = jsonDecode(utf8.decode(archive.findFile(kLegacyBackupJsonEntry)!.readBytes()!)) as Map;
    expect((data['profile'] as Map)['name'], 'Alex');
    final mediaPath = (data['media'] as Map)[pushUp.id] as String;
    expect(archive.findFile(mediaPath)!.readBytes(), png);
    expect(looksLikeGymManeBackup(zip), isTrue);
    fit.resetAllData();
    expect(await restoreBackupZip(zip), isTrue);
    expect(fit.profile.name, 'Alex');
    expect(await MediaStore.readBytes(fit.mediaFor(pushUp.id)), png);
  });

  test('detects legacy JSON backups without confusing other JSON or ZIP files', () async {
    final raw = Uint8List.fromList(utf8.encode(fit.exportJson()));
    expect(looksLikeGymManeBackup(raw), isTrue);
    expect(looksLikeGymManeBackup(Uint8List.fromList(utf8.encode('{"profile":{}}'))), isFalse);
    final oldArchive = Archive()..addFile(ArchiveFile.string('gymmane.json', '{"profile":{"name":"Alex"}}'));
    expect(looksLikeGymManeBackup(ZipEncoder().encodeBytes(oldArchive)), isTrue);
    expect(looksLikeGymManeBackup(await buildBackupZip()), isFalse);
    expect(looksLikeGymManeBackup(Uint8List.fromList([0x50, 0x4b, 3, 4, 0])), isFalse);
  });

  test('two exercises with the same name do not overwrite each other', () async {
    final id = fit.addCustomExercise(name: exerciseName(pushUp), primary: 'chest', equipment: 'Bodyweight');
    await fit.attachExerciseMedia(pushUp.id, await source('a.png', png));
    await fit.attachExerciseMedia(id, await source('b.png', png));

    final slug = slugify(exerciseName(pushUp));
    final names = ZipDecoder().decodeBytes(await buildBackupZip()).files.map((f) => f.name);
    expect(names, contains('media/images/$slug.png'));
    expect(names, contains('media/images/$slug-2.png'));
  });

  test('importing the zip brings back the data and the media files', () async {
    fit.updateProfile(name: 'Alex');
    fit.toggleRepsOnly(bench.id);
    await fit.attachExerciseMedia(pushUp.id, await source('IMG_1800.png', png));
    final zip = await buildBackupZip();

    fit.resetAllData();
    expect(fit.mediaFor(pushUp.id), '');

    expect(await restoreBackupZip(zip), true);
    expect(fit.profile.name, 'Alex');
    expect(fit.isRepsOnly(bench.id), true);

    final restored = fit.mediaFor(pushUp.id);
    expect(restored, isNotEmpty);
    expect(await MediaStore.readBytes(restored), png);
  });

  test('a zip without media still restores, and a broken file is rejected', () async {
    fit.updateProfile(name: 'Alex');
    final zip = await buildBackupZip();
    fit.resetAllData();

    expect(await restoreBackupZip(zip), true);
    expect(fit.profile.name, 'Alex');
    expect(fit.exerciseMedia, isEmpty);
    expect(await restoreBackupZip(Uint8List.fromList([1, 2, 3, 4, 5])), false);
  });

  test('a json backup from 1.0 still imports, media included', () async {
    await fit.attachExerciseMedia(pushUp.id, await source('IMG_1800.png', png));
    final legacy = fit.exportJson();
    final basename = fit.mediaFor(pushUp.id);

    fit.exerciseMedia.clear();
    expect(fit.importJson(legacy), true);
    expect(fit.mediaFor(pushUp.id), basename);
  });

  test('the zip carries the photos hanging off a note and brings them back', () async {
    fit.saveNote(
      exerciseId: pushUp.id,
      date: DateTime(2026, 9, 3),
      kind: NoteKind.done,
      text: 'Primera dominada limpia',
      media: [(await MediaStore.importFor('note', await source('shot.png', png)))!],
    );

    final zip = await buildBackupZip();
    final archive = ZipDecoder().decodeBytes(zip);
    expect(archive.files.map((f) => f.name), contains('media/notes/2026-09-03-primera-dominada-limpia.png'));

    fit.resetAllData();
    expect(await restoreBackupZip(zip), true);

    final note = fit.notes.single;
    expect(note.text, 'Primera dominada limpia');
    expect(note.media, hasLength(1));
    expect(await MediaStore.readBytes(note.media.single), png);
  });

  test('a 1.0 backup with the old per-exercise notes lands in the journal', () {
    expect(
      fit.importJson(
        jsonEncode({
          'profile': {'name': 'Alex'},
          'exNotes': {
            pushUp.id: [
              {'d': '2026-07-16T17:12:08.558090', 't': 'Subir a 82.5 la próxima.'},
            ],
          },
        }),
      ),
      true,
    );

    final note = fit.notesFor(pushUp.id).single;
    expect(note.text, 'Subir a 82.5 la próxima.');
    expect(note.kind, NoteKind.note);
    expect(note.date, DateTime(2026, 7, 16));
  });

  test('a note whose file is gone does not sink the backup', () async {
    fit.saveNote(
      exerciseId: pushUp.id,
      date: DateTime(2026, 9, 3),
      kind: NoteKind.note,
      text: 'sin foto',
      media: const ['note-desaparecida.png'],
    );

    final zip = await buildBackupZip();
    fit.resetAllData();
    expect(await restoreBackupZip(zip), true);
    expect(fit.notes.single.media, isEmpty);
  });

  test('the progress photos travel in the zip named by day and pose', () async {
    await fit.attachShot(DateTime(2026, 2, 1), 'front', await source('f.png', png));
    await fit.attachShot(DateTime(2026, 2, 1), 'back', await source('b.png', png));
    fit.setPhotoInterval(15);

    final zip = await buildBackupZip();
    final names = ZipDecoder().decodeBytes(zip).files.map((f) => f.name);
    expect(names, contains('timeline/2026-02-01/front.png'));
    expect(names, contains('timeline/2026-02-01/back.png'));

    fit.resetAllData();
    expect(await restoreBackupZip(zip), true);

    final entry = fit.timeline.single;
    expect(entry.date, DateTime(2026, 2, 1));
    expect(entry.shots.keys, containsAll(['front', 'back']));
    expect(await MediaStore.readBytes(entry.shot('front')!), png);
    expect(fit.photoIntervalDays, 15);
  });

  test('a day whose photos are missing from the zip is dropped, not left broken', () async {
    await fit.attachShot(DateTime(2026, 2, 1), 'front', await source('f.png', png));
    final zip = await buildBackupZip();
    final stripped = Archive();
    for (final f in ZipDecoder().decodeBytes(zip).files) {
      if (f.name.startsWith('timeline/')) continue;
      final bytes = f.readBytes()!;
      stripped.addFile(ArchiveFile.noCompress(f.name, bytes.length, bytes));
    }

    fit.resetAllData();
    expect(await restoreBackupZip(ZipEncoder().encodeBytes(stripped)), true);
    expect(fit.timeline, isEmpty);
  });

  test('slugs are file-safe and keep the exercise readable', () {
    expect(slugify('Flexiones'), 'flexiones');
    expect(slugify('Press de banca — inclinado'), 'press-de-banca-inclinado');
    expect(slugify('Curl 21s / bíceps'), 'curl-21s-biceps');
    expect(slugify('...'), '');
  });

  test('looksLikeZip only accepts a real zip header', () {
    expect(looksLikeZip(Uint8List.fromList([0x50, 0x4B, 0x03, 0x04, 0])), true);
    expect(looksLikeZip(Uint8List.fromList(utf8.encode('{"profile":{}}'))), false);
  });

  test('preflight reports contents and missing media without restoring', () {
    fit.sessions.add(LoggedSession(DateTime(2026, 12, 1), 3600, const []));
    final data = fit.toJson()..['media'] = {'exercise': 'media/images/missing.jpg'};
    final archive = Archive()..addFile(ArchiveFile.string(kBackupJsonEntry, jsonEncode(data)));

    final preflight = inspectBackupBytes(ZipEncoder().encodeBytes(archive));

    expect(preflight.safe, isTrue);
    expect(preflight.sessions, 1);
    expect(preflight.media, 1);
    expect(preflight.missingMedia, 1);
    expect(fit.sessions, hasLength(1));
  });

  test('preflight rejects unsafe paths and duplicate normalized entries', () {
    final unsafe = Archive()..addFile(ArchiveFile.string('../outside.json', jsonEncode({'profile': {}})));
    expect(inspectBackupBytes(ZipEncoder().encodeBytes(unsafe)).safe, isFalse);

    final duplicate = Archive()
      ..addFile(ArchiveFile.string(kBackupJsonEntry, jsonEncode({'profile': {}})))
      ..addFile(ArchiveFile.string(kBackupJsonEntry, 'duplicate'));
    expect(inspectBackupBytes(ZipEncoder().encodeBytes(duplicate)).safe, isFalse);
  });

  test('preflight accepts legacy JSON and distinguishes missing counts', () {
    final preflight = inspectBackupBytes(
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'profile': {'name': 'Alex'},
            'routines': [],
          }),
        ),
      ),
    );

    expect(preflight.safe, isTrue);
    expect(preflight.isZip, isFalse);
    expect(preflight.routines, 0);
    expect(preflight.sessions, isNull);
  });

  test('file-backed legacy GymMane backup restores video and data', () async {
    final backupDir = await Directory.systemTemp.createTemp('jesselicious_backup_test');
    addTearDown(() => backupDir.delete(recursive: true));
    final video = Uint8List.fromList(List.generate(8 * 1024 * 1024, (i) => i % 251));
    final data = fit.toJson()
      ..['profile'] = {'name': 'GymMane'}
      ..['media'] = {pushUp.id: 'media/videos/clip.mp4'};
    final archive = Archive()
      ..addFile(ArchiveFile.string(kLegacyBackupJsonEntry, jsonEncode(data)))
      ..addFile(ArchiveFile.noCompress('media/videos/clip.mp4', video.length, video));
    final file = File('${backupDir.path}/backup.zip');
    await file.writeAsBytes(ZipEncoder().encodeBytes(archive));

    final preflight = inspectBackupFile(file.path);
    expect(preflight.safe, isTrue);
    expect(preflight.missingMedia, 0);
    expect(await restoreBackupFile(file.path), isTrue);
    expect(fit.profile.name, 'GymMane');
    expect(await MediaStore.readBytes(fit.mediaFor(pushUp.id)), video);
  });

  test('file-backed preflight rejects corrupted media before replacing data', () async {
    final backupDir = await Directory.systemTemp.createTemp('jesselicious_backup_test');
    addTearDown(() => backupDir.delete(recursive: true));
    final content = Uint8List.fromList(List.generate(64, (i) => i + 32));
    final archive = Archive()
      ..addFile(ArchiveFile.string(kLegacyBackupJsonEntry, jsonEncode(fit.toJson())))
      ..addFile(ArchiveFile.noCompress('media/videos/clip.mp4', content.length, content));
    final bytes = ZipEncoder().encodeBytes(archive);
    final offset = List.generate(bytes.length - content.length + 1, (i) => i).firstWhere(
      (i) =>
          bytes[i] == content.first && bytes.sublist(i, i + content.length).toString() == content.toString(),
    );
    expect(bytes.sublist(offset, offset + content.length), content);
    bytes[offset + 8] ^= 0xff;
    final file = File('${backupDir.path}/corrupt.zip');
    await file.writeAsBytes(bytes);
    fit.updateProfile(name: 'Keep existing');

    expect(inspectBackupFile(file.path).safe, isFalse);
    expect(await restoreBackupFile(file.path), isFalse);
    expect(fit.profile.name, 'Keep existing');
  });

  test('file-backed restore leaves existing data intact when media cannot be saved', () async {
    final backupDir = await Directory.systemTemp.createTemp('jesselicious_backup_test');
    addTearDown(() => backupDir.delete(recursive: true));
    final data = fit.toJson()..['media'] = {pushUp.id: 'media/images/photo.png'};
    final archive = Archive()
      ..addFile(ArchiveFile.string(kLegacyBackupJsonEntry, jsonEncode(data)))
      ..addFile(ArchiveFile.noCompress('media/images/photo.png', png.length, png));
    final file = File('${backupDir.path}/backup.zip');
    await file.writeAsBytes(ZipEncoder().encodeBytes(archive));
    fit.updateProfile(name: 'Keep existing');
    MediaStore.directory = null;

    expect(await restoreBackupFile(file.path), isFalse);
    expect(fit.profile.name, 'Keep existing');
  });

  test('la foto propia de un suplemento entra en la copia y vuelve al restaurar', () async {
    final photo = await MediaStore.saveBytes('food', 'png', png);
    fit.addSupplement('Creatina', photo: photo!);
    final zip = await buildBackupZip();
    final names = ZipDecoder().decodeBytes(zip).files.map((f) => f.name).toList();
    expect(names, contains('foods/creatina.png'));
    fit.resetAllData();
    expect(await restoreBackupZip(zip), isTrue);
    final back = fit.supplements.single.photo;
    expect(back, isNotEmpty);
    expect(await MediaStore.readBytes(back), png);
  });
}
