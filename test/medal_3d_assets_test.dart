import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/awards.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/widgets/medal.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('3D medal shader is registered and compiles', () async {
    final program = await ui.FragmentProgram.fromAsset('assets/shaders/medal3d.frag');
    program.fragmentShader().dispose();
  });

  test('each available 3D medal has a complete set of texture maps', () async {
    var supportedAwards = 0;
    for (final id in AwardId.values) {
      final availableMaps = <bool>[];
      for (final map in medal3dMaps) {
        try {
          await rootBundle.load(medal3dAsset(id, map));
          availableMaps.add(true);
        } on FlutterError {
          availableMaps.add(false);
        }
      }
      expect(availableMaps.toSet(), hasLength(1), reason: 'Incomplete 3D textures for $id');
      if (!availableMaps.first) continue;

      supportedAwards++;
    }
    expect(supportedAwards, 40);
  });

  testWidgets('a supported award can render its interactive 3D medal', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: MedalSpin(id: AwardId.workouts50, size: 120, faceFront: true)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(MedalSpin), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a supported award can be prepared before its medal sheet opens', (tester) async {
    unawaited(prepareMedalSpin(AwardId.workouts50));
    await tester.pumpWidget(
      const MaterialApp(home: MedalSpin(id: AwardId.workouts50, size: 120, faceFront: true)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
  });
}
