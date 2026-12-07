import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/food_scanner.dart';

void main() {
  group('barcode normalization', () {
    test('validates common EAN and UPC formats', () {
      expect(normalizeBarcode('4006381333931'), '4006381333931');
      expect(normalizeBarcode('96385074'), '96385074');
      expect(normalizeBarcode('036000291452'), '0036000291452');
      expect(normalizeBarcode('03600A291452'), isNull);
      expect(normalizeBarcode('4006381333932'), isNull);
    });

    test('expands UPC-E only when the scanner reports UPC-E format', () {
      expect(normalizeBarcode('04252614', upcE: true), '0042100005264');
      expect(normalizeBarcode('04252614'), isNull);
    });
  });

  test('parses localized names, serving size, and incomplete nutrition data', () {
    final product = parseOpenFoodFactsProduct(
      {
        'product_name': 'Plain yoghurt',
        'product_name_en': 'Plain yogurt',
        'brands': 'Example Foods',
        'serving_size': '30 g',
        'nutriments': {
          'energy-kj_100g': 418.4,
          'proteins_100g': 5.2,
          'carbohydrates_100g': 4.1,
          'fat_100g': 3.3,
        },
      },
      '4006381333931',
      language: 'en',
    );

    expect(product.name, 'Plain yogurt');
    expect(product.brand, 'Example Foods');
    expect(product.grams, 30);
    expect(product.per100.kcal, closeTo(100, 0.01));
    expect(product.per100.protein, 5.2);
    expect(product.per100.fiber, isNull);
    expect(product.toPick().food.per100, isTrue);
  });

  test('keeps scan history entries serializable and serving parsing metric-only', () {
    const product = ScannerProduct(
      barcode: '4006381333931',
      name: 'Oats',
      serving: '40 g',
      grams: 40,
      per100: ScannerNutrients(kcal: 370, protein: 13),
      fetchedAt: 123,
    );
    final restored = ScannerProduct.fromJson(product.toJson());

    expect(restored.barcode, product.barcode);
    expect(restored.per100.kcal, 370);
    expect(restored.per100.protein, 13);
    expect(parseScannerServingAmount('250 ml'), 250);
    expect(parseScannerServingAmount('1 cup'), isNull);
    expect(parseScannerServingAmount('1 pot (125 g)'), 125);
    expect(parseScannerServingAmount('2 tbsp (30g)'), 30);
    expect(parseScannerServingAmount('1 bottle 250 ml'), 250);
    expect(parseScannerServingAmount('½ bar (42,5 g)'), 42.5);
    expect(parseScannerServingAmount('1 cup'), isNull);
    expect(parseScannerServingAmount('1 slice'), isNull);
    expect(parseScannerServingAmount('1 cup (240 ml / 120 g)'), 120);
  });
}
