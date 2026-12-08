import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jesselicious/services/food_scanner.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
  });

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
    expect(parseScannerServingAmount('100 g / 100 ml'), 100);
    expect(parseScannerServingAmount('30-40 g'), isNull);
    expect(parseScannerServingAmount('30 g or 40 ml'), isNull);
    expect(parseScannerServingAmount('per 100 g'), isNull);
    expect(parseScannerServingAmount('per 100g'), isNull);
    expect(parseScannerServingAmount('1 bottle (0,33 l)'), 330);
    expect(parseScannerServingAmount('1 bowl (250 milliliters)'), 250);
    expect(parseScannerServingAmount('1 porción (40 gramos)'), 40);
    expect(parseScannerServingIsLiquid('1 bottle (0.33 l)'), isTrue);
    expect(parseScannerServingIsLiquid('40 g'), isFalse);
  });

  test('requests product images only after separate image consent', () async {
    var lookupCount = 0;
    final cache = Directory.systemTemp.createTempSync('jesselicious_food_images');
    addTearDown(() {
      if (cache.existsSync()) cache.deleteSync(recursive: true);
    });
    final service = FoodScannerService(
      imageCacheDirectory: () async => cache,
      client: MockClient((request) async {
        if (request.url.host == 'world.openfoodfacts.org') {
          lookupCount++;
          final fields = request.url.queryParameters['fields']!;
          if (lookupCount == 1) {
            expect(fields, isNot(contains('image_front_small_url')));
          } else {
            expect(fields, contains('image_front_small_url'));
          }
          return http.Response(
            jsonEncode({
              'status': 1,
              'product': {
                'product_name_en': 'Product',
                'image_front_small_url': lookupCount == 1 ? '' : 'https://images.example/product.webp',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response.bytes(
          [0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50],
          200,
          headers: {'content-type': 'image/webp'},
        );
      }),
    );

    final withoutImage = await service.lookup('4006381333931', allowOnline: true, allowImages: false);
    expect(withoutImage.imageCache, isEmpty);
    expect(cache.listSync(), isEmpty);

    final withImage = await service.lookup('4006381333931', allowOnline: true, allowImages: true);
    expect(withImage.imageCache, endsWith('4006381333931.webp'));
    expect(File(withImage.imageCache).existsSync(), isTrue);
    expect(lookupCount, 2);
  });

  test('rejects oversized, redirected, and unsupported product images', () async {
    final cache = Directory.systemTemp.createTempSync('jesselicious_food_images');
    addTearDown(() {
      if (cache.existsSync()) cache.deleteSync(recursive: true);
    });
    final cases = <http.Response>[
      http.Response.bytes(
        List<int>.filled(2 * 1024 * 1024 + 1, 1),
        200,
        headers: {'content-type': 'image/jpeg'},
      ),
      http.Response.bytes(
        [1],
        302,
        headers: {'content-type': 'image/jpeg', 'location': 'http://insecure.example/image.jpg'},
      ),
      http.Response.bytes([1], 200, headers: {'content-type': 'image/svg+xml'}),
    ];

    for (var index = 0; index < cases.length; index++) {
      final service = FoodScannerService(
        imageCacheDirectory: () async => cache,
        client: MockClient((request) async {
          if (request.url.host == 'world.openfoodfacts.org') {
            return http.Response(
              jsonEncode({
                'status': 1,
                'product': {
                  'product_name': 'Product $index',
                  'image_front_small_url': 'https://images.example/product',
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return cases[index];
        }),
      );
      final product = await service.lookup(
        '4006381333931',
        allowOnline: true,
        allowImages: true,
        force: true,
      );
      expect(product.imageCache, isEmpty);
    }
    expect(cache.listSync(), isEmpty);
  });

  test('rejects image data whose bytes do not match its declared type', () async {
    final cache = Directory.systemTemp.createTempSync('jesselicious_food_images');
    addTearDown(() {
      if (cache.existsSync()) cache.deleteSync(recursive: true);
    });
    final service = FoodScannerService(
      imageCacheDirectory: () async => cache,
      client: MockClient((request) async {
        if (request.url.host == 'world.openfoodfacts.org') {
          return http.Response(
            jsonEncode({
              'status': 1,
              'product': {
                'product_name': 'Forged image',
                'image_front_small_url': 'https://images.example/product.jpg',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response.bytes(
          utf8.encode('<html>not an image</html>'),
          200,
          headers: {'content-type': 'image/jpeg'},
        );
      }),
    );

    final product = await service.lookup('4006381333931', allowOnline: true, allowImages: true, force: true);

    expect(product.imageCache, isEmpty);
    expect(cache.listSync(), isEmpty);
  });

  test('manual metric volumes remain marked as liquid', () {
    final product = FoodScannerService.instance.manual(
      barcode: '4006381333931',
      name: 'Milk',
      serving: '250 ml',
      grams: 250,
    );

    expect(product.liquid, isTrue);
    expect(product.toPick().liquid, isTrue);
  });

  test('image consent cannot bypass disabled online lookup', () async {
    final cache = Directory.systemTemp.createTempSync('jesselicious_food_images');
    addTearDown(() {
      if (cache.existsSync()) cache.deleteSync(recursive: true);
    });
    Store.instance.setNote(
      'food_scanner_history',
      jsonEncode([
        ScannerProduct(
          barcode: '4006381333931',
          name: 'Cached',
          imageUrl: 'https://images.example/product.jpg',
        ).toJson(),
      ]),
    );
    var requests = 0;
    final service = FoodScannerService(
      imageCacheDirectory: () async => cache,
      client: MockClient((request) async {
        requests++;
        return http.Response.bytes([1], 200, headers: {'content-type': 'image/jpeg'});
      }),
    );

    final product = await service.lookup('4006381333931', allowOnline: false, allowImages: true);

    expect(product.imageCache, isEmpty);
    expect(requests, 0);
    expect(cache.listSync(), isEmpty);
  });

  test('lookup reports timeout and network failures distinctly', () async {
    final timeoutService = FoodScannerService(
      client: MockClient((_) async => throw TimeoutException('timeout')),
    );
    await expectLater(
      timeoutService.lookup('4006381333931', allowOnline: true, force: true),
      throwsA(
        isA<ScannerLookupException>().having(
          (error) => error.failure,
          'failure',
          ScannerLookupFailure.timeout,
        ),
      ),
    );

    final networkService = FoodScannerService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    await expectLater(
      networkService.lookup('4006381333931', allowOnline: true, force: true),
      throwsA(
        isA<ScannerLookupException>().having(
          (error) => error.failure,
          'failure',
          ScannerLookupFailure.network,
        ),
      ),
    );
  });

  test('clear removes cached files and stale history references', () async {
    final root = Directory.systemTemp.createTempSync('jesselicious_food_images');
    final cache = Directory('${root.path}${Platform.pathSeparator}food-products')..createSync();
    addTearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    final service = FoodScannerService(
      imageCacheDirectory: () async => cache,
      client: MockClient((request) async {
        if (request.url.host == 'world.openfoodfacts.org') {
          return http.Response(
            jsonEncode({
              'status': 1,
              'product': {
                'product_name': 'Product',
                'image_front_small_url': 'https://images.example/product.jpg',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response.bytes([0xff, 0xd8, 0xff, 0xe0], 200, headers: {'content-type': 'image/jpeg'});
      }),
    );

    final product = await service.lookup('4006381333931', allowOnline: true, allowImages: true);
    expect(File(product.imageCache).existsSync(), isTrue);

    await service.clearImageCache();

    expect(cache.existsSync(), isFalse);
    expect(service.history().single.imageCache, isEmpty);
  });

  test('history repairs missing and unsafe cached image paths', () {
    final outside = File('${Directory.systemTemp.path}/outside-product.jpg')..writeAsBytesSync([1, 2, 3]);
    addTearDown(() {
      if (outside.existsSync()) outside.deleteSync();
    });
    Store.instance.setNote(
      'food_scanner_history',
      jsonEncode([
        ScannerProduct(
          barcode: '4006381333931',
          name: 'Missing',
          imageCache: '${Directory.systemTemp.path}/food-products/4006381333931.jpg',
        ).toJson(),
        ScannerProduct(barcode: '036000291452', name: 'Unsafe', imageCache: outside.path).toJson(),
      ]),
    );

    final products = FoodScannerService().history();

    expect(products.every((product) => product.imageCache.isEmpty), isTrue);
    expect(outside.existsSync(), isTrue);
    expect(
      (jsonDecode(Store.instance.note('food_scanner_history')!) as List).every(
        (item) => !(item as Map).containsKey('imageCache'),
      ),
      isTrue,
    );
  });

  test('history pruning removes the oldest cached image file', () async {
    final root = Directory.systemTemp.createTempSync('jesselicious_food_images');
    final cache = Directory('${root.path}${Platform.pathSeparator}food-products')..createSync();
    addTearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    final products = <ScannerProduct>[];
    for (var index = 0; index < 40; index++) {
      final barcode = '400638133${index.toString().padLeft(4, '0')}';
      final file = File('${cache.path}${Platform.pathSeparator}$barcode.jpg');
      await file.writeAsBytes([index]);
      products.add(
        ScannerProduct(barcode: barcode, name: 'Old $index', imageCache: file.path, fetchedAt: index),
      );
    }
    Store.instance.setNote(
      'food_scanner_history',
      jsonEncode([for (final product in products) product.toJson()]),
    );
    final service = FoodScannerService(imageCacheDirectory: () async => cache);

    service.manual(barcode: '4006381333931', name: 'Newest');
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(service.history(), hasLength(40));
    expect(File(products.first.imageCache).existsSync(), isFalse);
  });
}
