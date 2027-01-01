import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart' show compute, debugPrint;
import 'package:sync/sync.dart' as tracked_sync;

import '../features/sync/jesselicious_sync_adapter.dart';
import '../models/exercise.dart';
import '../models/nutrition.dart';
import '../models/note.dart';
import '../models/progress_shot.dart';
import '../state/fit_state.dart';
import 'alarm_store.dart';
import 'local_store.dart';
import 'media_store.dart';

const String kBackupJsonEntry = 'jesselicious.json';
const String kLegacyBackupJsonEntry = 'gymmane.json';
const String _imagesDir = 'media/images';
const String _videosDir = 'media/videos';
const String _notesDir = 'media/notes';
const String _timelineDir = 'timeline';
const String _momentsDir = 'moments';
const String _foodsDir = 'foods';
const String _passesDir = 'passes';
const String _alarmDir = 'alarm';
const int _maxBackupBytes = 512 * 1024 * 1024;
const int _maxArchiveEntries = 5000;
const int _maxArchiveFileBytes = 256 * 1024 * 1024;
const int _maxArchiveTotalBytes = 1024 * 1024 * 1024;
const int _maxBackupJsonBytes = 32 * 1024 * 1024;

class BackupPreflight {
  const BackupPreflight({
    required this.safe,
    required this.isZip,
    required this.files,
    required this.uncompressedBytes,
    required this.sessions,
    required this.routines,
    required this.notes,
    required this.media,
    required this.missingMedia,
    required this.issues,
  });

  final bool safe;
  final bool isZip;
  final int files;
  final int uncompressedBytes;
  final int? sessions;
  final int? routines;
  final int? notes;
  final int? media;
  final int missingMedia;
  final List<String> issues;
}

BackupPreflight inspectBackupBytes(Uint8List bytes) {
  if (bytes.isEmpty) return _invalidBackup('The selected file is empty.');
  if (bytes.length > _maxBackupBytes) return _invalidBackup('The selected backup is larger than 512 MiB.');
  if (!looksLikeZip(bytes)) return _inspectJsonBackup(bytes);
  return _inspectZip(InputMemoryStream(bytes));
}

BackupPreflight inspectBackupFile(String path) {
  final file = File(path);
  final length = file.lengthSync();
  if (length == 0) return _invalidBackup('The selected file is empty.');
  if (length > _maxBackupBytes) return _invalidBackup('The selected backup is larger than 512 MiB.');
  final input = InputFileStream(path);
  try {
    final header = input.readBytes(4).toUint8List();
    input.reset();
    if (!looksLikeZip(header)) {
      if (length > _maxBackupJsonBytes) return _invalidBackup('The backup data is larger than 32 MiB.');
      return _inspectJsonBackup(file.readAsBytesSync());
    }
    return _inspectZip(input);
  } finally {
    input.closeSync();
  }
}

BackupPreflight _inspectZip(InputStream input) {
  final seen = <String>{};
  var entries = 0;
  var total = 0;
  try {
    final archive = ZipDecoder().decodeStream(
      input,
      verify: true,
      callback: (entry) {
        entries++;
        final path = _safeArchivePath(entry.name, directory: entry.isDirectory);
        if (path == null) throw const FormatException('unsafe archive path');
        if (!seen.add(path.toLowerCase())) throw FormatException('duplicate archive path: $path');
        if (entry.isSymbolicLink || entry.isHardLink || entry.mode & 0xf000 == 0xa000) {
          throw FormatException('symbolic link entry: $path');
        }
        if (!entry.isFile) return;
        if (entries > _maxArchiveEntries) throw const FormatException('too many archive entries');
        if (entry.size > _maxArchiveFileBytes) throw FormatException('archive file too large: $path');
        total += entry.size;
        if (total > _maxArchiveTotalBytes) throw const FormatException('expanded archive is too large');
      },
    );
    for (final entry in archive.files) {
      if (!entry.isFile) continue;
      final output = SinkOutputStream(_DiscardSink());
      entry.writeContent(output);
      output.flush();
    }
    final jsonFile = _findJson(archive);
    if (jsonFile == null)
      return _invalidBackup(
        'No Jesselicious backup data was found in the archive.',
        files: entries,
        bytes: total,
      );
    if (jsonFile.size > _maxBackupJsonBytes) {
      return _invalidBackup('The backup data document is larger than 32 MiB.', files: entries, bytes: total);
    }
    final data = _decodeBackupJson(jsonFile.readBytes());
    if (data == null)
      return _invalidBackup('The backup data document is invalid.', files: entries, bytes: total);
    final files = {
      for (final file in archive.files)
        if (file.isFile) _safeArchivePath(file.name)!,
    };
    final missingMedia = _missingMedia(data, files);
    return BackupPreflight(
      safe: true,
      isZip: true,
      files: entries,
      uncompressedBytes: total,
      sessions: _listCount(data, 'sessions'),
      routines: _listCount(data, 'routines'),
      notes: _listCount(data, 'notes'),
      media: _mediaCount(data),
      missingMedia: missingMedia,
      issues: [
        if (missingMedia > 0) '$missingMedia referenced media file(s) are missing and will be skipped.',
      ],
    );
  } catch (error) {
    return _invalidBackup(
      error is FormatException ? error.message : 'The archive could not be verified.',
      files: entries,
      bytes: total,
    );
  }
}

class _DiscardSink implements Sink<List<int>> {
  @override
  void add(List<int> data) {}

  @override
  void close() {}
}

BackupPreflight _inspectJsonBackup(Uint8List bytes) {
  if (bytes.length > _maxBackupJsonBytes) return _invalidBackup('The backup data is larger than 32 MiB.');
  final data = _decodeBackupJson(bytes);
  if (data == null) return _invalidBackup('The selected JSON file is not a valid backup.');
  return BackupPreflight(
    safe: true,
    isZip: false,
    files: 1,
    uncompressedBytes: bytes.length,
    sessions: _listCount(data, 'sessions'),
    routines: _listCount(data, 'routines'),
    notes: _listCount(data, 'notes'),
    media: _mediaCount(data),
    missingMedia: 0,
    issues: const ['This is a legacy JSON backup, so no archive media can be previewed.'],
  );
}

BackupPreflight _invalidBackup(String issue, {int files = 0, int bytes = 0}) => BackupPreflight(
  safe: false,
  isZip: false,
  files: files,
  uncompressedBytes: bytes,
  sessions: null,
  routines: null,
  notes: null,
  media: null,
  missingMedia: 0,
  issues: [issue],
);

String? _safeArchivePath(String raw, {bool directory = false}) {
  var normalized = raw.replaceAll('\\', '/');
  if (directory && normalized.endsWith('/')) {
    normalized = normalized.substring(0, normalized.length - 1);
  }
  if (normalized.isEmpty || normalized.startsWith('/') || RegExp(r'^[A-Za-z]:').hasMatch(normalized)) {
    return null;
  }
  final parts = normalized.split('/');
  if (parts.any((part) => part == '..' || part.isEmpty || part == '.')) return null;
  return normalized;
}

Map<String, dynamic>? _decodeBackupJson(List<int>? bytes) {
  if (bytes == null) return null;
  try {
    final decoded = jsonDecode(utf8.decode(bytes));
    return decoded is Map<String, dynamic> ? decoded : null;
  } catch (_) {
    return null;
  }
}

int? _listCount(Map<String, dynamic> data, String key) {
  if (!data.containsKey(key)) return null;
  final value = data[key];
  return value is List ? value.length : null;
}

int? _mediaCount(Map<String, dynamic> data) {
  var count = 0;
  var found = false;
  for (final key in ['media', 'noteMedia', 'shotMedia', 'momentMedia', 'foodMedia', 'passMedia']) {
    final value = data[key];
    if (value is! Map) continue;
    found = true;
    count += value.length;
  }
  return found ? count : 0;
}

int _missingMedia(Map<String, dynamic> data, Set<String> files) {
  var missing = 0;
  for (final key in ['media', 'noteMedia', 'shotMedia', 'momentMedia', 'foodMedia', 'passMedia']) {
    final value = data[key];
    if (value is! Map) continue;
    for (final path in value.values) {
      if (path is String && !files.contains(path.replaceAll('\\', '/'))) missing++;
    }
  }
  return missing;
}

bool looksLikeZip(Uint8List b) =>
    b.length >= 4 && b[0] == 0x50 && b[1] == 0x4B && (b[2] == 0x03 || b[2] == 0x05 || b[2] == 0x07);

Map<String, dynamic> localSyncState() =>
    jsonDecode(jsonEncode(Store.finite(fit.toJson()))) as Map<String, dynamic>;

Future<Uint8List> buildBackupZip({bool gymManeCompatible = false, Map<String, dynamic>? ledger}) async {
  final data = fit.toJson();
  final archive = Archive();
  final used = <String>{};
  final paths = <String, String>{};

  for (final entry in fit.exerciseMedia.entries) {
    final bytes = await MediaStore.readBytes(entry.value);
    if (bytes == null || bytes.isEmpty) continue;
    final ex = fit.exerciseById(entry.key);
    final dir = MediaStore.isVideo(entry.value) ? _videosDir : _imagesDir;
    final name = _uniqueName(
      used,
      slugify(ex == null ? entry.key : exerciseName(ex)),
      MediaStore.extOf(entry.value),
    );
    archive.addFile(ArchiveFile.noCompress('$dir/$name', bytes.length, bytes));
    paths[entry.key] = '$dir/$name';
  }
  data['media'] = paths;

  final noteMedia = <String, String>{};
  for (final note in fit.notes) {
    for (final m in note.media) {
      if (noteMedia.containsKey(m)) continue;
      final bytes = await MediaStore.readBytes(m);
      if (bytes == null || bytes.isEmpty) continue;
      final name = _uniqueName(used, _noteSlug(note), MediaStore.extOf(m));
      archive.addFile(ArchiveFile.noCompress('$_notesDir/$name', bytes.length, bytes));
      noteMedia[m] = '$_notesDir/$name';
    }
  }
  data['noteMedia'] = noteMedia;

  final shotMedia = <String, String>{};
  for (final entry in fit.timelineAsc) {
    for (final pose in kPoses) {
      final name = entry.shot(pose);
      if (name == null || shotMedia.containsKey(name)) continue;
      final bytes = await MediaStore.readBytes(name);
      if (bytes == null || bytes.isEmpty) continue;
      final path = '$_timelineDir/${_day(entry.date)}/$pose.${MediaStore.extOf(name)}';
      used.add(path);
      archive.addFile(ArchiveFile.noCompress(path, bytes.length, bytes));
      shotMedia[name] = path;
    }
  }
  data['shotMedia'] = shotMedia;

  final momentMedia = <String, String>{};
  for (final moment in fit.moments) {
    if (momentMedia.containsKey(moment.file)) continue;
    final bytes = await MediaStore.readBytes(moment.file);
    if (bytes == null || bytes.isEmpty) continue;
    final path =
        '$_momentsDir/${_day(moment.date)}-${momentMedia.length + 1}'
        '.${MediaStore.extOf(moment.file)}';
    used.add(path);
    archive.addFile(ArchiveFile.noCompress(path, bytes.length, bytes));
    momentMedia[moment.file] = path;
  }
  data['momentMedia'] = momentMedia;

  final foodMedia = <String, String>{};
  for (final (photo, label) in [
    for (final f in fit.foods) (f.photo, f.name),
    for (final s in fit.supplements) (s.photo, s.name),
    for (final r in fit.recipes) (r.photo, r.name),
  ]) {
    if (photo.isEmpty || isAssetPhoto(photo) || foodMedia.containsKey(photo)) continue;
    final bytes = await MediaStore.readBytes(photo);
    if (bytes == null || bytes.isEmpty) continue;
    final name = _uniqueName(used, slugify(label), MediaStore.extOf(photo));
    archive.addFile(ArchiveFile.noCompress('$_foodsDir/$name', bytes.length, bytes));
    foodMedia[photo] = '$_foodsDir/$name';
  }
  data['foodMedia'] = foodMedia;

  final passMedia = <String, String>{};
  for (final pass in fit.gymPasses) {
    if (!pass.photo || passMedia.containsKey(pass.code)) continue;
    final bytes = await MediaStore.readBytes(pass.code);
    if (bytes == null || bytes.isEmpty) continue;
    final name = _uniqueName(used, slugify(pass.name), MediaStore.extOf(pass.code));
    archive.addFile(ArchiveFile.noCompress('$_passesDir/$name', bytes.length, bytes));
    passMedia[pass.code] = '$_passesDir/$name';
  }
  data['passMedia'] = passMedia;

  final alarm = fit.alarmSound;
  final alarmPath = alarm == null ? null : AlarmStore.pathFor(alarm);
  if (alarm != null && alarmPath != null) {
    try {
      final bytes = await File(alarmPath).readAsBytes();
      archive.addFile(ArchiveFile.noCompress('$_alarmDir/$alarm', bytes.length, bytes));
    } catch (_) {}
  }

  archive.addFile(
    ArchiveFile.string(
      gymManeCompatible ? kLegacyBackupJsonEntry : kBackupJsonEntry,
      const JsonEncoder.withIndent('  ').convert(Store.finite(data)),
    ),
  );
  if (ledger != null) {
    archive.addFile(ArchiveFile.string(tracked_sync.syncLedgerEntry, jsonEncode(ledger)));
  }
  return ZipEncoder().encodeBytes(archive);
}

bool looksLikeGymManeBackup(Uint8List bytes) {
  try {
    final isZip = looksLikeZip(bytes);
    final jsonBytes = isZip
        ? ZipDecoder().decodeBytes(bytes).findFile(kLegacyBackupJsonEntry)?.readBytes()
        : bytes;
    if (jsonBytes == null) return false;
    final data = jsonDecode(utf8.decode(jsonBytes));
    return data is Map<String, dynamic> &&
        (isZip || (data['profile'] is Map && (data['routines'] is List || data['sessions'] is List)));
  } on FormatException {
    return false;
  }
}

bool isValidBackupZip(Uint8List zipBytes) {
  final preflight = inspectBackupBytes(zipBytes);
  return preflight.isZip && preflight.safe;
}

Future<bool> restoreBackupZip(Uint8List zipBytes) async {
  if (!inspectBackupBytes(zipBytes).safe) return false;
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(zipBytes);
  } catch (_) {
    return false;
  }
  return _restoreBackupArchive(archive);
}

Future<bool> restoreBackupFile(String path) async {
  final preflight = await compute(inspectBackupFile, path);
  if (!preflight.safe || !preflight.isZip) return false;
  final input = InputFileStream(path);
  try {
    final archive = ZipDecoder().decodeStream(input, verify: true);
    final temp = await Directory.systemTemp.createTemp('jesselicious-restore-');
    try {
      return await _restoreBackupArchive(archive, temp: temp);
    } finally {
      await temp.delete(recursive: true);
    }
  } finally {
    input.closeSync();
  }
}

Future<bool> _restoreBackupArchive(Archive archive, {Directory? temp}) async {
  final jsonFile = _findJson(archive);
  if (jsonFile == null) return false;
  final Map<String, dynamic> data;
  try {
    final decoded = jsonDecode(utf8.decode(jsonFile.readBytes() ?? const []));
    if (decoded is! Map<String, dynamic>) return false;
    data = decoded;
  } catch (_) {
    return false;
  }

  final previous = MediaStore.names();
  final added = <String>{};
  Future<String?> saveMedia(String id, String path) async {
    final entry = archive.findFile(path);
    if (entry == null) return null;
    final String? base;
    if (temp == null) {
      final bytes = entry.readBytes();
      if (bytes == null) throw const FormatException('Could not read backup media.');
      base = await MediaStore.saveBytes(id, MediaStore.extOf(path), bytes);
    } else {
      final ext = MediaStore.extOf(path);
      if (!RegExp(r'^[a-zA-Z0-9]{1,16}$').hasMatch(ext))
        throw const FormatException('Invalid backup media extension.');
      final staged = File('${temp.path}/media.$ext');
      final output = OutputFileStream(staged.path);
      try {
        entry.writeContent(output);
      } finally {
        output.closeSync();
      }
      base = await MediaStore.importFor(id, staged.path);
    }
    if (base == null) throw const FileSystemException('Could not restore backup media.');
    added.add(base);
    return base;
  }

  var committed = false;
  try {
    final wanted = <String, String>{};
    ((data['media'] as Map?) ?? {}).forEach((k, v) {
      if (k is String && v is String && v.isNotEmpty) wanted[k] = v;
    });
    final restored = <String, String>{};
    for (final e in wanted.entries) {
      final base = await saveMedia(e.key, e.value);
      if (base != null) restored[e.key] = base;
    }

    final wantedNotes = <String, String>{};
    ((data['noteMedia'] as Map?) ?? {}).forEach((k, v) {
      if (k is String && v is String && v.isNotEmpty) wantedNotes[k] = v;
    });
    final restoredNotes = <String, String>{};
    for (final e in wantedNotes.entries) {
      final base = await saveMedia('note', e.value);
      if (base != null) restoredNotes[e.key] = base;
    }

    final wantedShots = <String, String>{};
    ((data['shotMedia'] as Map?) ?? {}).forEach((k, v) {
      if (k is String && v is String && v.isNotEmpty) wantedShots[k] = v;
    });
    final restoredShots = <String, String>{};
    for (final e in wantedShots.entries) {
      final base = await saveMedia('shot', e.value);
      if (base != null) restoredShots[e.key] = base;
    }

    final wantedMoments = <String, String>{};
    ((data['momentMedia'] as Map?) ?? {}).forEach((k, v) {
      if (k is String && v is String && v.isNotEmpty) wantedMoments[k] = v;
    });
    final restoredMoments = <String, String>{};
    for (final e in wantedMoments.entries) {
      final base = await saveMedia('moment', e.value);
      if (base != null) restoredMoments[e.key] = base;
    }

    final wantedFoods = <String, String>{};
    ((data['foodMedia'] as Map?) ?? {}).forEach((k, v) {
      if (k is String && v is String && v.isNotEmpty) wantedFoods[k] = v;
    });
    final restoredFoods = <String, String>{};
    for (final e in wantedFoods.entries) {
      final base = await saveMedia('food', e.value);
      if (base != null) restoredFoods[e.key] = base;
    }

    final wantedPasses = <String, String>{};
    ((data['passMedia'] as Map?) ?? {}).forEach((k, v) {
      if (k is String && v is String && v.isNotEmpty) wantedPasses[k] = v;
    });
    final restoredPasses = <String, String>{};
    for (final e in wantedPasses.entries) {
      final base = await saveMedia('pass', e.value);
      if (base != null) restoredPasses[e.key] = base;
    }

    final ok = fit.tryApplyBackup(
      data,
      restoredMedia: restored,
      restoredNoteMedia: restoredNotes,
      restoredShots: restoredShots,
      restoredMoments: restoredMoments,
      restoredFoods: restoredFoods,
      restoredPasses: restoredPasses,
    );
    if (!ok) {
      for (final name in added) {
        await MediaStore.delete(name);
      }
      return false;
    }
    committed = true;
    for (final name in previous) {
      if (!added.contains(name)) await MediaStore.delete(name);
    }

    final alarmName = data['alarmSound'] as String?;
    String? alarmBase;
    if (alarmName != null && alarmName.isNotEmpty) {
      final bytes = archive.findFile('$_alarmDir/$alarmName')?.readBytes();
      if (bytes != null) alarmBase = await AlarmStore.saveBytes(alarmName, bytes);
    }
    if (alarmBase != null) {
      fit.setAlarmSound(alarmBase, (data['alarmSoundName'] as String?) ?? alarmBase);
    } else {
      await fit.clearAlarmSound();
    }
    return true;
  } catch (error) {
    if (committed) rethrow;
    for (final name in added) {
      await MediaStore.delete(name);
    }
    debugPrint('Backup media restore failed: $error');
    return false;
  }
}

Future<bool?> mergeBackupZip(
  Uint8List zipBytes, {
  required bool incomingNewer,
  tracked_sync.SyncLedger? ledger,
}) async {
  final preflight = inspectBackupBytes(zipBytes);
  if (!preflight.isZip || !preflight.safe) return null;
  final Archive archive;
  final Map<String, dynamic> incoming;
  tracked_sync.SyncLedger? theirs;
  try {
    archive = ZipDecoder().decodeBytes(zipBytes);
    final jsonFile = _findJson(archive);
    if (jsonFile == null) return null;
    final decoded = jsonDecode(utf8.decode(jsonFile.readBytes() ?? const []));
    if (decoded is! Map<String, dynamic>) return null;
    incoming = decoded;
    final syncFile = archive.findFile(tracked_sync.syncLedgerEntry);
    if (ledger != null && syncFile != null) {
      theirs = tracked_sync.SyncLedger.fromJson(jsonDecode(utf8.decode(syncFile.readBytes() ?? const [])));
    }
  } catch (_) {
    return null;
  }
  fit.persistNow();
  final local = localSyncState();
  ledger?.observe(local, DateTime.now().millisecondsSinceEpoch);
  final have = MediaStore.names();
  final added = <String>[];

  final localEx = (local['media'] as Map?) ?? const {};
  final exMedia = <String, String>{};
  for (final e in ((incoming['media'] as Map?) ?? const {}).entries) {
    final id = e.key;
    final path = e.value;
    if (id is! String || path is! String || localEx.containsKey(id)) continue;
    final bytes = archive.findFile(path)?.readBytes();
    if (bytes == null) continue;
    final base = await MediaStore.saveBytes(id, MediaStore.extOf(path), bytes);
    if (base == null) continue;
    exMedia[id] = base;
    added.add(base);
  }
  incoming['media'] = exMedia;

  final files = <String, String>{};
  for (final g in mediaGroups) {
    final map = incoming[g];
    if (map is! Map) continue;
    map.forEach((k, v) {
      if (k is String && v is String && v.isNotEmpty) files[k] = v;
    });
  }

  final trackedMerge = ledger == null
      ? null
      : tracked_sync.mergeTracked(
          local,
          incoming,
          incomingNewer: incomingNewer,
          mine: ledger,
          theirs: theirs,
        );
  final merged = trackedMerge?.state ?? mergeStates(local, incoming, incomingNewer: incomingNewer);
  final unchanged = trackedMerge == null ? sameState(local, merged) : tracked_sync.sameState(local, merged);
  if (unchanged && added.isEmpty) {
    if (trackedMerge != null) ledger!.adopt(trackedMerge, tracked_sync.syncRecords(local));
    return false;
  }

  final used = stringsIn(merged);
  final renames = <String, String>{};
  for (final e in files.entries) {
    if (have.contains(e.key) || !used.contains(e.key)) continue;
    final bytes = archive.findFile(e.value)?.readBytes();
    if (bytes == null) continue;
    final base = await MediaStore.saveBytes('sync', MediaStore.extOf(e.value), bytes);
    if (base == null) continue;
    renames[e.key] = base;
    added.add(base);
  }
  final out = renameStrings(merged, renames) as Map<String, dynamic>;
  if (fit.tryApplyBackup(out)) {
    if (trackedMerge != null) ledger!.adopt(trackedMerge, tracked_sync.syncRecords(out));
    return true;
  }
  for (final name in added) {
    await MediaStore.delete(name);
  }
  return null;
}

ArchiveFile? _findJson(Archive a) {
  ArchiveFile? fallback;
  for (final f in a.files) {
    if (!f.isFile || !f.name.toLowerCase().endsWith('.json')) continue;
    if (f.name == kBackupJsonEntry) return f;
    if (f.name == kLegacyBackupJsonEntry) return f;
    fallback ??= f;
  }
  return fallback;
}

String _day(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

String _noteSlug(GymNote n) {
  final day = _day(n.date);
  final title = slugify(n.title);
  final short = title.length <= 28 ? title : title.substring(0, 28);
  return short.isEmpty ? day : '$day-$short';
}

String _two(int n) => n.toString().padLeft(2, '0');

String _uniqueName(Set<String> used, String slug, String ext) {
  final base = slug.isEmpty ? 'exercise' : slug;
  var name = '$base.$ext';
  var n = 2;
  while (!used.add(name)) {
    name = '$base-$n.$ext';
    n++;
  }
  return name;
}

const Map<String, String> _fold = {
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'â': 'a',
  'ã': 'a',
  'å': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'ê': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'î': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'õ': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'û': 'u',
  'ñ': 'n',
  'ç': 'c',
  'ß': 'ss',
};

String slugify(String name) {
  final buffer = StringBuffer();
  for (final ch in name.toLowerCase().split('')) {
    final folded = _fold[ch] ?? ch;
    if (RegExp(r'^[a-z0-9]+$').hasMatch(folded)) {
      buffer.write(folded);
    } else {
      buffer.write('-');
    }
  }
  return buffer.toString().replaceAll(RegExp('-+'), '-').replaceAll(RegExp(r'^-|-$'), '');
}
