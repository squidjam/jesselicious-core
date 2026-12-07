import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/body_variants.dart';
import 'package:jesselicious/widgets/body_map.dart';

void main() {
  testWidgets('render body variant comparison', (tester) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawColor(const Color(0xff17191e), BlendMode.src);
    final variants = [bodyVariantA, bodyVariantB, bodyVariantC, bodyVariantD];
    for (var index = 0; index < variants.length; index++) {
      canvas.save();
      canvas.translate(index * 535.0, 0);
      paintBodyBase(canvas, variants[index], const Color(0xff414449), const Color(0xff53565b));
      paintBodyMuscles(canvas, variants[index], (_) => const Color(0xff70c9b8));
      canvas.restore();
    }
    final picture = recorder.endRecording();
    await tester.runAsync(() async {
      final image = await picture.toImage(2140, 462);
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      int pixel(int variant, int x, int y) => bytes.getUint32((y * 2140 + variant * 535 + x) * 4);
      for (final (x, y) in [(75, 100), (155, 110), (45, 200), (185, 200), (380, 110)]) {
        expect(pixel(1, x, y), pixel(2, x, y));
        expect(pixel(3, x, y), pixel(0, x, y));
      }
      for (final (x, y) in [(90, 260), (140, 300), (95, 360), (390, 240)]) {
        expect(pixel(1, x, y), pixel(0, x, y));
        expect(pixel(3, x, y), pixel(2, x, y));
      }
    });
  });
}