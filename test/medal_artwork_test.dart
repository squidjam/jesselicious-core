import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/awards.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/widgets/medal.dart';

void main() {
  for (final id in AwardId.values.where((id) => id != AwardId.winter)) {
    for (final locked in [false, true]) {
      testWidgets('${id.name} ${locked ? 'locked' : 'unlocked'} artwork renders', (tester) async {
        final path = locked ? medalOffAsset(id) : medalAsset(id);
        await tester.runAsync(() async {
          final bytes = await rootBundle.load(path);
          final codec = await ui.instantiateImageCodec(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          );
          final frame = await codec.getNextFrame();
          expect(frame.image.width, greaterThan(0));
          expect(frame.image.height, greaterThan(0));
          frame.image.dispose();
          codec.dispose();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Medal(id: id, size: 72, locked: locked),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(Image), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
