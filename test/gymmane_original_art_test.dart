import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/exercise_catalog.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/exercise_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final pinnedSlugs = const LineSplitter()
      .convert(File('scripts/gymmane_sync_ledger.csv').readAsStringSync())
      .skip(1)
      .map((line) => line.split(','))
      .where((fields) => fields[1] != 'D' && fields[2].startsWith('assets/art/'))
      .map((fields) => fields[2].substring('assets/art/'.length, fields[2].length - 4));

  for (final slug in {
    ...pinnedSlugs,
    'active-hang',
    'adv-tuck-back-lever',
    'adv-tuck-front-lever',
    'adv-tuck-planche',
    'advanced-shrimp-squat',
    'arch-hang',
    'archer-pull-up',
    'archer-push-up',
    'arm-circles',
    'assisted-pistol-squat',
    'assisted-squat',
    'band-muscle-up',
    'banded-overhead-pull-apart',
    'bar-muscle-up',
    'bear-crawl',
    'bench-dip',
    'bicycle-crunch',
    'bird-dog',
    'bodyweight-cossack-squat',
    'bodyweight-romanian-deadlift',
    'bodyweight-single-leg-calf-raise',
    'bodyweight-single-leg-deadlift',
    'bodyweight-split-squat',
    'bodyweight-squat',
    'bodyweight-tricep-extension',
    'calf-raise',
    'chair-dip',
    'chin-up',
    'crab-walk',
    'cross-body-crunch',
    'curtsy-lunge',
    'dead-bug',
    'dead-hang',
    'decline-push-up',
    'deep-squat',
    'diamond-push-up',
    'donkey-kick',
    'dumbbell-around-pullover',
    'eccentric-pistol-squat',
    'explosive-push-up',
    'feet-elevated-pike-push-up',
    'freestanding-handstand',
    'frog-stand',
    'full-back-lever',
    'full-front-lever',
    'full-planche',
    'high-pull-up',
    'human-flag-hold',
    'kettlebell-arnold-press',
    'kettlebell-clean-and-press',
    'kettlebell-front-squat',
    'kettlebell-goblet-squat',
    'kettlebell-halo',
    'kettlebell-lunge-pass-through',
    'kettlebell-one-arm-military-press',
    'kettlebell-seated-military-press',
    'kettlebell-snatch',
    'kettlebell-turkish-get-up',
    'kettlebell-two-arm-military-press',
    'kettlebell-windmill',
    'narrow-stance-squat',
    'negative-dip',
    'negative-push-up',
    'neutral-grip-floor-press',
    'one-arm-push-up',
    'one-leg-front-lever',
    'outdoor-hike',
    'outdoor-run',
    'outdoor-walk',
    'parallel-bar-support-hold',
    'planche-lean',
    'pseudo-planche-push-up',
    'ring-ab-rollout',
    'ring-bicep-curl',
    'ring-chest-fly',
    'ring-chin-up',
    'ring-dip',
    'ring-face-pull',
    'ring-hamstring-curl',
    'ring-l-sit',
    'ring-muscle-up',
    'ring-pull-up',
    'ring-push-up',
    'ring-row',
    'ring-support-hold',
    'ring-tricep-extension',
    'scapula-dips',
    'tuck-back-lever',
    'tuck-front-lever',
    'tuck-human-flag',
    'tuck-planche',
    'wall-handstand-hold',
    'weighted-bench-dip',
    'weighted-inverted-row',
    'weighted-plank',
    'weighted-shrimp-squat',
  }) {
    testWidgets('$slug displays and animates its bundled artwork', (tester) async {
      final exercise = kExercises.firstWhere((exercise) => exercise.art == slug);
      final art = await tester.runAsync(() => loadExerciseArt(slug));
      expect(art!.frames, hasLength(3));
      expect(art.bounds.isEmpty, isFalse);

      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Center(
            child: RepaintBoundary(
              key: key,
              child: SizedBox(
                width: 220,
                child: ExerciseArt(slug: slug, exerciseId: exercise.id, live: true),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      Future<List<int>> pixels() => tester
          .runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final image = await boundary.toImage();
            final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
            image.dispose();
            return bytes!.buffer.asUint8List();
          })
          .then((value) => value!);

      final frameStep = Duration(milliseconds: art.frames.length == 2 ? 780 : 390);
      final first = await pixels();
      await tester.pump(frameStep);
      final second = await pixels();
      await tester.pump(frameStep);
      final third = await pixels();
      expect(listEquals(first, second), isFalse);
      expect(listEquals(second, third), isFalse);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Center(
            child: RepaintBoundary(
              key: key,
              child: SizedBox(
                width: 220,
                child: ExerciseArt(slug: slug, exerciseId: exercise.id),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final still = await pixels();
      var firstForeground = 0;
      var sharedForeground = 0;
      final background = first[(15 * 220 + 15) * 4];
      for (var i = 0; i < first.length; i += 4) {
        final firstPixel = first[i + 3] > 200 && first[i] - background > 40;
        final stillPixel = still[i + 3] > 200 && still[i] - background > 40;
        if (firstPixel) firstForeground++;
        if (firstPixel && stillPixel) sharedForeground++;
      }
      expect(firstForeground, greaterThan(500));
      expect(sharedForeground / firstForeground, greaterThan(0.75));
      await tester.pumpWidget(const SizedBox());
    });
  }
}
