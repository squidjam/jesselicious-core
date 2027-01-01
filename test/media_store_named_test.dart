import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/media_store.dart';

void main() {
  test('saveNamed writes a flat file and refuses to overwrite an existing target', () async {
    final directory = await Directory.current.createTemp('media-store-named-');
    MediaStore.directory = directory.path;
    addTearDown(() async {
      MediaStore.directory = null;
      await directory.delete(recursive: true);
    });
    final bytes = Uint8List.fromList([1, 2, 3]);

    expect(await MediaStore.saveNamed('report.bin', bytes), 'report.bin');
    expect(await File('${directory.path}/report.bin').readAsBytes(), bytes);
    expect(await MediaStore.saveNamed('report.bin', Uint8List.fromList([9])), isNull);
    expect(await File('${directory.path}/report.bin').readAsBytes(), bytes);
  });

  test('saveNamed rejects traversal, separators, and invalid basenames', () async {
    final directory = await Directory.current.createTemp('media-store-named-');
    MediaStore.directory = directory.path;
    addTearDown(() async {
      MediaStore.directory = null;
      await directory.delete(recursive: true);
    });
    final bytes = Uint8List.fromList([1]);

    for (final name in [
      '',
      '../escape.bin',
      'folder/file.bin',
      r'folder\file.bin',
      'bad..name.bin',
      ' spaced.bin',
    ]) {
      expect(await MediaStore.saveNamed(name, bytes), isNull, reason: name);
    }
    expect(Directory(directory.path).listSync(), isEmpty);
  });
}