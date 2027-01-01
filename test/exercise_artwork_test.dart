import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/exercise_catalog.dart';
import 'package:jesselicious/services/exercise_artwork.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('exercise artwork manifest', () {
    late Map<String, dynamic> json;
    late ExerciseArtworkManifest manifest;

    setUpAll(() {
      final raw = File(ExerciseArtworkManifest.assetPath).readAsStringSync();
      json = jsonDecode(raw) as Map<String, dynamic>;
      manifest = ExerciseArtworkManifest.parse(raw);
    });

    test('inventories all 515 exercises and all four providers', () {
      final exercises = json['exercises'] as Map<String, dynamic>;
      expect(manifest.exerciseCount, 515);
      expect(exercises, hasLength(515));
      expect(exercises.keys.toSet(), kExercises.map((exercise) => exercise.id).toSet());
      expect(json['summary']['original'], {'matched': 498, 'unmatched': 17});
      for (final exercise in exercises.values) {
        final providers = (exercise as Map)['providers'] as Map;
        expect(providers.keys.toSet(), equals({'original', 'still', 'webp', 'flow'}));
      }
    });

    test('uses only approved exact matches and rejects ambiguous entries', () {
      final exercises = json['exercises'] as Map<String, dynamic>;
      for (final exercise in exercises.values) {
        final providers = ((exercise as Map)['providers'] as Map);
        for (final provider in {'still', 'webp', 'flow'}) {
          final mapping = providers[provider] as Map;
          if (mapping['status'] == 'ambiguous') {
            expect(mapping, isNot(contains('asset')));
            expect(mapping, isNot(contains('assets')));
          }
          if (mapping['status'] == 'mapped') {
            expect(mapping['approval'], 'deterministic-exact-match-v1');
            expect(mapping['sourceRevision'], isNotEmpty);
          }
        }
      }

      expect(manifest.mappingFor('martial-arts', ExerciseArtworkProvider.still), isNull);
      expect(manifest.mappingFor('7jGOBF3', ExerciseArtworkProvider.webp), isNull);
    });

    test('every activated mapping exists locally', () {
      final exercises = json['exercises'] as Map<String, dynamic>;
      for (final exercise in exercises.values) {
        final providers = ((exercise as Map)['providers'] as Map);
        for (final provider in {'still', 'webp', 'flow'}) {
          final mapping = providers[provider] as Map;
          if (mapping['status'] != 'mapped') continue;
          final assets = [
            if (mapping['asset'] case final String asset) asset,
            ...((mapping['assets'] as List?) ?? const []).whereType<String>(),
          ];
          expect(assets, isNotEmpty);
          for (final asset in assets) {
            expect(File(asset).existsSync(), isTrue, reason: asset);
          }
        }
      }
    });

    test('external providers are pinned and explicitly local-only', () {
      expect(json['policy']['runtimeNetworkRequired'], isFalse);
      expect(json['policy']['allowAmbiguousAutomaticMatches'], isFalse);
      expect(json['sources']['original']['revision'], isNotEmpty);
      expect(json['sources']['still']['revision'], isNotEmpty);
      expect(json['sources']['webp']['revision'], isNotEmpty);
      expect(json['sources']['flow']['revision'], isNotEmpty);
      expect(json['sources']['still']['mediaLicense'], 'CC-BY-SA-4.0');
      expect(json['sources']['webp']['mediaLicense'], 'CC0-1.0');
      expect(json['sources']['flow']['mediaLicense'], 'CC0-1.0');
    });
  });

  group('exercise artwork preferences', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
    });

    test('defaults to Original and persists global and per-exercise choices', () {
      expect(fit.artworkProvider, ExerciseArtworkProvider.original);
      fit.setArtworkProvider('webp');
      fit.setExerciseArtworkProvider('EIeI8Vf', 'flow');
      fit.persistNow();
      fit.loadFromStore();

      expect(fit.artworkProvider, ExerciseArtworkProvider.webp);
      expect(fit.artworkProviderFor('EIeI8Vf'), ExerciseArtworkProvider.flow);
      expect(fit.artworkProviderFor('SpYC0Kp'), ExerciseArtworkProvider.webp);
    });

    test('a per-exercise choice equal to the default clears the override', () {
      fit.setArtworkProvider('still');
      fit.setExerciseArtworkProvider('EIeI8Vf', 'webp');
      expect(fit.hasArtworkProviderOverride('EIeI8Vf'), isTrue);

      fit.setExerciseArtworkProvider('EIeI8Vf', 'still');
      expect(fit.hasArtworkProviderOverride('EIeI8Vf'), isFalse);
      expect(fit.artworkProviderFor('EIeI8Vf'), ExerciseArtworkProvider.still);
    });

    test('backup import restores artwork choices and tolerates older backups', () {
      fit.setArtworkProvider('webp');
      fit.applyBackup({
        'artProvider': 'flow',
        'artOverrides': {'EIeI8Vf': 'still'},
      });
      expect(fit.artworkProvider, ExerciseArtworkProvider.flow);
      expect(fit.artworkProviderFor('EIeI8Vf'), ExerciseArtworkProvider.still);

      fit.applyBackup({});
      expect(fit.artworkProvider, ExerciseArtworkProvider.flow);
      expect(fit.artworkProviderFor('EIeI8Vf'), ExerciseArtworkProvider.still);
    });

    test('reset clears all artwork provider preferences', () {
      fit.setArtworkProvider('flow');
      fit.setExerciseArtworkProvider('EIeI8Vf', 'still');
      fit.resetAllData();

      expect(fit.artworkProvider, ExerciseArtworkProvider.original);
      expect(fit.artworkProviderOverrides, isEmpty);
    });
  });
}
