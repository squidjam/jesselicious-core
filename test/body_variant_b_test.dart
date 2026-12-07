import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/body_variants.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/widgets/body_map.dart';
import 'package:jesselicious/widgets/svg_icon.dart';

void main() {
  test('selected variant drives body art and hit testing', () {
    final old = fit.profile.bodyVariant;
    addTearDown(() => fit.profile.bodyVariant = old);
    for (final (variant, art) in [('a', bodyVariantA), ('b', bodyVariantB), ('c', bodyVariantC), ('d', bodyVariantD)]) {
      fit.profile.bodyVariant = variant;
      expect(currentBody, same(art));
    }
    fit.profile.bodyVariant = 'b';
    expect(muscleAt(const Offset(100, 110)), 'chest');
    expect(muscleAt(const Offset(400, 210)), 'glutes');
  });

  test('hybrid variants use the requested shoulder and hip artwork', () {
    expect(bodyVariantB.upper, same(bodyVariantC));
    expect(bodyVariantB.lower, same(bodyVariantA));
    expect(bodyVariantD.upper, same(bodyVariantA));
    expect(bodyVariantD.lower, same(bodyVariantC));
  });

  test('hybrids select shoulder, chest, leg and back muscles', () {
    final old = fit.profile.bodyVariant;
    addTearDown(() => fit.profile.bodyVariant = old);
    for (final variant in ['b', 'd']) {
      fit.profile.bodyVariant = variant;
      for (final (point, muscle) in [
        (const Offset(100, 110), 'chest'),
        (const Offset(90, 260), 'quads'),
        (const Offset(400, 210), 'glutes'),
      ]) {
        expect(muscleAt(point), muscle, reason: '$variant at $point');
      }
    }
  });

  test('variant B has valid selectable artwork for both views', () {
    final art = bodyVariantB;
    expect(art.base, isNotEmpty);
    expect(art.fills.keys.toSet(), bodyVariantC.fills.keys.toSet());
    for (final path in [...art.base, ...art.lite, ...art.head, ...art.headInner]) {
      expect(svgPath(path).getBounds().isEmpty, isFalse);
    }
    for (final entry in art.fills.entries) {
      final hitPaths = entry.value.map(svgPath).toList();
      for (final pathData in entry.value) {
        final bounds = svgPath(pathData).getBounds();
        expect(bounds.isEmpty, isFalse, reason: entry.key);
        var found = false;
        for (var y = bounds.top; y <= bounds.bottom && !found; y++) {
          for (var x = bounds.left; x <= bounds.right; x++) {
            final point = Offset(x, y);
            if (hitPaths.any((path) => path.contains(point))) {
              found = true;
              break;
            }
          }
        }
        expect(found, isTrue, reason: '${entry.key} has no hit region');
      }
    }
  });
}
