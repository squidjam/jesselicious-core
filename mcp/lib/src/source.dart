import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:sync/sync.dart';

class DataError implements Exception {
  DataError(this.message);

  final String message;

  @override
  String toString() => message;
}

Map<String, dynamic>? stateFromZip(Uint8List bytes) {
  try {
    final archive = ZipDecoder().decodeBytes(bytes);
    for (final file in archive.files) {
      final basename = file.name.split('/').last;
      if (!file.isFile || (basename != 'jesselicious.json' && basename != 'gymmane.json')) continue;
      final decoded = jsonDecode(utf8.decode(file.readBytes() ?? const []));
      return decoded is Map<String, dynamic> ? decoded : null;
    }
  } catch (_) {}
  return null;
}

enum SourceKind { sync, backup, state }

class DataSource {
  const DataSource(this.kind, this.path);

  final SourceKind kind;
  final String path;

  String get label => switch (kind) {
    SourceKind.sync => 'sync folder $path',
    SourceKind.backup => 'backup $path',
    SourceKind.state => 'server state $path',
  };

  Future<Map<String, dynamic>> load() async {
    switch (kind) {
      case SourceKind.state:
        final file = File(path);
        if (!await file.exists()) throw DataError('No file at $path');
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is! Map<String, dynamic>) throw DataError('$path is not a Jesselicious state');
        return decoded;
      case SourceKind.backup:
        final file = File(path);
        if (!await file.exists()) throw DataError('No file at $path');
        return stateFromZip(await file.readAsBytes()) ??
            (throw DataError('$path is not a Jesselicious backup'));
      case SourceKind.sync:
        return _folder();
    }
  }

  Future<Map<String, dynamic>> _folder() async {
    final directory = Directory(path);
    if (!await directory.exists()) throw DataError('No folder at $path');
    final files = <String, File>{};
    await for (final entry in directory.list()) {
      if (entry is File) files[entry.uri.pathSegments.last] = entry;
    }
    final newest = newestByDevice(files.keys, self: 'mcp').values.toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    var merged = <String, dynamic>{};
    for (final snapshot in newest) {
      final state = stateFromZip(await files[snapshot.name]!.readAsBytes());
      if (state != null) merged = mergeStates(merged, state, incomingNewer: true);
    }
    if (merged.isNotEmpty) return merged;
    File? latest;
    DateTime? latestAt;
    for (final entry in files.entries) {
      if (!entry.key.startsWith(syncPrefix) || !entry.key.toLowerCase().endsWith('.zip')) continue;
      final at = (await entry.value.stat()).modified;
      if (latestAt == null || at.isAfter(latestAt)) {
        latest = entry.value;
        latestAt = at;
      }
    }
    if (latest != null) {
      final state = stateFromZip(await latest.readAsBytes());
      if (state != null) return state;
    }
    throw DataError('No Jesselicious backups in $path. Turn on automatic backup to this folder in the app.');
  }
}
