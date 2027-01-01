import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/body_variants.dart';
import 'package:jesselicious/catalog/exercise_catalog.dart';

const assetRoot = 'assets/data/exercise_3d_pilot';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const revision = 'af19398b6309c9985e064c4cedbbab2cdc6414cc';
  late Map<String, dynamic> manifest;
  late Map<String, dynamic> exercise;
  late Map<String, dynamic> variants;

  setUpAll(() {
    manifest = jsonDecode(File('$assetRoot/manifest.json').readAsStringSync()) as Map<String, dynamic>;
    exercise = (manifest['exercises'] as List).single as Map<String, dynamic>;
    variants = exercise['variants'] as Map<String, dynamic>;
  });

  group('offline 3D exercise pilot', () {
    test('pins the source and maps one reviewed catalog exercise', () {
      expect(manifest['schemaVersion'], 1);
      expect(manifest['runtimeNetworkRequired'], isFalse);
      expect(manifest['mappingPolicy'], 'reviewed-exact-match-v1');
      expect(manifest['source']['revision'], revision);
      expect(manifest['source']['license'], 'MIT');
      expect(exercise['jesseliciousId'], 'qXTaZnJ');
      expect(kExercises.where((item) => item.id == exercise['jesseliciousId']), hasLength(1));
      expect(exercise['upstreamId'], 'barbell-squat');
      expect(exercise['modelSource'], 'body-grip-male muscle-only rig');
      expect(exercise['breastTissueIncluded'], isFalse);
    });

    test('defines the four profile shoulder and hip combinations', () {
      expect(variants.keys.toSet(), {'a', 'b', 'c', 'd'});
      expect(variants['a']['shoulderWidth'], 'narrow');
      expect(variants['a']['hipWidth'], 'wide');
      expect(variants['b']['shoulderWidth'], 'wide');
      expect(variants['b']['hipWidth'], 'wide');
      expect(variants['c']['shoulderWidth'], 'wide');
      expect(variants['c']['hipWidth'], 'narrow');
      expect(variants['d']['shoulderWidth'], 'narrow');
      expect(variants['d']['hipWidth'], 'narrow');
      expect(variants.values.map((variant) => variant['rigSha256']).toSet(), hasLength(4));
      for (final variant in variants.keys) {
        expect(bodyArtForVariant(variant).id, variant);
      }
    });

    test('retargets both arm chains inward for narrow-shoulder models', () {
      final narrowLeft = _jointTranslation(variants['a'] as Map<String, dynamic>, 'upperL');
      final wideLeft = _jointTranslation(variants['b'] as Map<String, dynamic>, 'upperL');
      final narrowRight = _jointTranslation(variants['a'] as Map<String, dynamic>, 'upperR');
      final wideRight = _jointTranslation(variants['b'] as Map<String, dynamic>, 'upperR');

      expect(narrowLeft - wideLeft, closeTo(0.08, 0.00001));
      expect(wideRight - narrowRight, closeTo(0.08, 0.00001));
    });

    test('every local variant clip matches its bundled rig hash and forms', () {
      final expectedForms = {'good', 'knees', 'lean', 'half'};
      for (final entry in variants.entries) {
        final variant = entry.value as Map<String, dynamic>;
        final clip = _readClip(File('$assetRoot/${variant['clip']}').readAsBytesSync());
        expect(clip['rig'], variant['rigName'], reason: entry.key);
        expect(clip['rigHash'], variant['rigSha256'], reason: entry.key);
        expect(
          sha256.convert(File('$assetRoot/${variant['rigBinary']}').readAsBytesSync()).toString(),
          clip['rigHash'],
        );
        expect((clip['paths'] as Map).keys.toSet(), expectedForms, reason: entry.key);
        expect(File('$assetRoot/${variant['rigMetadata']}').existsSync(), isTrue);
      }
    });

    test('includes all referenced player, equipment, skin, and MIT notice assets locally', () {
      final shared = manifest['sharedAssets'] as Map<String, dynamic>;
      final paths = <String>[
        shared['catalog'] as String,
        shared['skin'] as String,
        'LICENSE',
        'UPSTREAM-NOTICE.md',
      ];
      for (final equipment in shared['equipment'] as List) {
        paths.add(equipment['metadata'] as String);
        paths.add(equipment['binary'] as String);
      }
      for (final variant in variants.values) {
        paths.add(variant['clip'] as String);
        paths.add(variant['rigBinary'] as String);
        paths.add(variant['rigMetadata'] as String);
      }
      for (final path in paths) {
        expect(path.startsWith('/') || path.contains('..'), isFalse, reason: path);
        expect(File('$assetRoot/$path').existsSync(), isTrue, reason: path);
      }
    });

    test('keeps the pilot bundle below 10 MB', () {
      final bytes = Directory(
        assetRoot,
      ).listSync(recursive: true).whereType<File>().fold<int>(0, (total, file) => total + file.lengthSync());
      expect(bytes, lessThan(10 * 1024 * 1024));
    });

    test('exposes correct form and every mistake supplied by the source clip', () {
      final forms = (exercise['forms'] as List).cast<Map<String, dynamic>>();
      expect(forms.map((form) => form['id']).toSet(), {'good', 'knees', 'lean', 'half'});
      expect(forms.where((form) => form['kind'] == 'correct').single['id'], 'good');
      expect(forms.where((form) => form['kind'] == 'mistake'), hasLength(3));
    });
  });
}

Map<String, dynamic> _readClip(Uint8List bytes) {
  expect(bytes.sublist(0, 4), [0x54, 0x54, 0x46, 0x31]);
  final data = ByteData.sublistView(bytes);
  final headerStart = data.getUint32(4, Endian.little);
  expect(headerStart, greaterThanOrEqualTo(16));
  expect(headerStart % 16, 0);
  final header = utf8.decode(bytes.sublist(8, headerStart)).trimRight();
  return jsonDecode(header) as Map<String, dynamic>;
}

double _jointTranslation(Map<String, dynamic> variant, String joint) {
  final bytes = File('$assetRoot/${variant['clip']}').readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  final headerStart = data.getUint32(4, Endian.little);
  final header = _readClip(bytes);
  final rig =
      jsonDecode(File('$assetRoot/${variant['rigMetadata']}').readAsStringSync()) as Map<String, dynamic>;
  final jointIndex = (rig['joints'] as List).indexOf(joint);
  final path = (header['paths'] as Map<String, dynamic>)['good'] as String;
  final sectionOffset = (header['layout'][path] as List).first as int;
  return data.getFloat32(headerStart + sectionOffset + 4 * (12 * jointIndex + 3), Endian.little);
}
