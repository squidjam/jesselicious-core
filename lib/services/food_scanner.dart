import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'local_store.dart';
import 'meal_ai.dart';

const _historyKey = 'food_scanner_history';

enum ScannerLookupFailure { timeout, network, invalidData }

class ScannerLookupException implements Exception {
  const ScannerLookupException(this.failure);

  final ScannerLookupFailure failure;
}

class ScannerProduct {
  const ScannerProduct({
    required this.barcode,
    required this.name,
    this.brand = '',
    this.serving = '',
    this.grams,
    this.liquid = false,
    this.per100 = const ScannerNutrients(),
    this.fetchedAt = 0,
    this.imageUrl = '',
    this.imageCache = '',
  });

  final String barcode;
  final String name;
  final String brand;
  final String serving;
  final double? grams;
  final bool liquid;
  final ScannerNutrients per100;
  final int fetchedAt;
  final String imageUrl;
  final String imageCache;

  AiFoodPick toPick() => AiFoodPick(
    AiFood(
      name: brand.isEmpty ? name : '$brand $name',
      grams: grams,
      liquid: liquid,
      kcal: per100.kcal,
      protein: per100.protein,
      carbs: per100.carbs,
      fat: per100.fat,
      fiber: per100.fiber,
      sugar: per100.sugar,
      sodium: per100.sodium,
      sat: per100.sat,
      trans: per100.trans,
      mono: per100.mono,
      poly: per100.poly,
      iron: per100.iron,
      potassium: per100.potassium,
      per100: true,
    ),
    serving: serving,
    liquid: liquid,
  );

  Map<String, dynamic> toJson() => {
    'barcode': barcode,
    'name': name,
    'brand': brand,
    'serving': serving,
    'grams': ?grams,
    'liquid': liquid,
    'nutrients': per100.toJson(),
    'fetchedAt': fetchedAt,
    if (imageUrl.isNotEmpty) 'imageUrl': imageUrl,
    if (imageCache.isNotEmpty) 'imageCache': imageCache,
  };

  factory ScannerProduct.fromJson(Map<String, dynamic> json) => ScannerProduct(
    barcode: json['barcode'] as String? ?? '',
    name: json['name'] as String? ?? '',
    brand: json['brand'] as String? ?? '',
    serving: json['serving'] as String? ?? '',
    grams: _number(json['grams']),
    liquid: json['liquid'] as bool? ?? false,
    per100: ScannerNutrients.fromJson((json['nutrients'] as Map?)?.cast<String, dynamic>()),
    fetchedAt: (json['fetchedAt'] as num?)?.toInt() ?? 0,
    imageUrl: json['imageUrl'] as String? ?? '',
    imageCache: json['imageCache'] as String? ?? '',
  );
}

class ScannerNutrients {
  const ScannerNutrients({
    this.kcal,
    this.protein,
    this.carbs,
    this.fat,
    this.fiber,
    this.sugar,
    this.sodium,
    this.sat,
    this.trans,
    this.mono,
    this.poly,
    this.iron,
    this.potassium,
  });

  final double? kcal;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double? fiber;
  final double? sugar;
  final double? sodium;
  final double? sat;
  final double? trans;
  final double? mono;
  final double? poly;
  final double? iron;
  final double? potassium;

  bool get hasValues => [kcal, protein, carbs, fat, fiber, sugar, sodium].any((v) => v != null);

  Map<String, dynamic> toJson() => {
    'kcal': ?kcal,
    'protein': ?protein,
    'carbs': ?carbs,
    'fat': ?fat,
    'fiber': ?fiber,
    'sugar': ?sugar,
    'sodium': ?sodium,
    'sat': ?sat,
    'trans': ?trans,
    'mono': ?mono,
    'poly': ?poly,
    'iron': ?iron,
    'potassium': ?potassium,
  };

  factory ScannerNutrients.fromJson(Map<String, dynamic>? json) => ScannerNutrients(
    kcal: _number(json?['kcal']),
    protein: _number(json?['protein']),
    carbs: _number(json?['carbs']),
    fat: _number(json?['fat']),
    fiber: _number(json?['fiber']),
    sugar: _number(json?['sugar']),
    sodium: _number(json?['sodium']),
    sat: _number(json?['sat']),
    trans: _number(json?['trans']),
    mono: _number(json?['mono']),
    poly: _number(json?['poly']),
    iron: _number(json?['iron']),
    potassium: _number(json?['potassium']),
  );
}

class FoodScannerService {
  FoodScannerService({http.Client? client, Future<Directory> Function()? imageCacheDirectory})
    : _client = client ?? http.Client(),
      _imageCacheDirectory = imageCacheDirectory ?? _defaultImageCacheDirectory;

  static final instance = FoodScannerService();
  static const _maxImageBytes = 2 * 1024 * 1024;
  final http.Client _client;
  final Future<Directory> Function() _imageCacheDirectory;

  static Future<Directory> _defaultImageCacheDirectory() async {
    return Directory('${(await getApplicationCacheDirectory()).path}${Platform.pathSeparator}food-products');
  }

  List<ScannerProduct> history() {
    final raw = Store.instance.note(_historyKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final products = [
        for (final item in decoded)
          if (item is Map) ScannerProduct.fromJson(item.cast<String, dynamic>()),
      ]..sort((a, b) => b.fetchedAt.compareTo(a.fetchedAt));
      var changed = false;
      final repaired = <ScannerProduct>[];
      for (final product in products) {
        if (product.imageCache.isNotEmpty &&
            (!_looksLikeProductCachePath(product) || !File(product.imageCache).existsSync())) {
          changed = true;
          repaired.add(_withImageCache(product, ''));
        } else {
          repaired.add(product);
        }
      }
      if (changed) {
        Store.instance.setNote(_historyKey, jsonEncode([for (final product in repaired) product.toJson()]));
      }
      return repaired;
    } catch (_) {
      return const [];
    }
  }

  bool get hasCachedImages => history().any((product) => product.imageCache.isNotEmpty);

  Future<ScannerProduct> lookup(
    String input, {
    bool force = false,
    bool allowOnline = false,
    bool allowImages = false,
    String language = 'en',
  }) async {
    allowImages = allowImages && allowOnline;
    final barcode = normalizeBarcode(input);
    if (barcode == null) throw const FormatException('Enter a valid EAN or UPC barcode.');
    var cached = history().where((p) => p.barcode == barcode).firstOrNull;
    if (cached != null && !force) {
      if (!allowImages) return cached;
      final cacheExists =
          cached.imageCache.isNotEmpty && await (await _safeCacheFile(cached.imageCache)).exists();
      if (cacheExists) return cached;
      if (cached.imageCache.isNotEmpty) {
        cached = _withImageCache(cached, '');
        _save(cached);
      }
      if (cached.imageUrl.isNotEmpty) {
        final enriched = await _cacheImage(cached);
        if (enriched.imageCache.isNotEmpty) _save(enriched);
        return enriched;
      }
      if (!allowOnline) return cached;
    }
    if (!allowOnline) {
      if (cached != null) return cached;
      throw StateError('Online product lookup is disabled.');
    }
    language = language.replaceAll('_', '-').split('-').first;
    final uri = Uri.https('world.openfoodfacts.org', '/api/v2/product/$barcode.json', {
      'lc': language,
      'fields': [
        'code',
        'product_name',
        'product_name_$language',
        'brands',
        'serving_size',
        'serving_quantity',
        'nutrition_data_per',
        'nutriments',
        if (allowImages) 'image_front_small_url',
      ].join(','),
    });
    late final http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'User-Agent': 'Jesselicious/2.5 (offline-first nutrition tracker; product barcode lookup)',
            },
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ScannerLookupException(ScannerLookupFailure.timeout);
    } on http.ClientException {
      throw const ScannerLookupException(ScannerLookupFailure.network);
    } on SocketException {
      throw const ScannerLookupException(ScannerLookupFailure.network);
    }
    if (response.statusCode == 404) throw StateError('Product not found.');
    if (response.statusCode == 429) throw StateError('Too many requests. Try again in a minute.');
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('Open Food Facts is unavailable (HTTP ${response.statusCode}).');
    }
    if (response.bodyBytes.length > 2 * 1024 * 1024) {
      throw const FormatException('Product response is too large.');
    }
    Object? root;
    try {
      root = jsonDecode(response.body);
    } on FormatException {
      throw const ScannerLookupException(ScannerLookupFailure.invalidData);
    }
    if (root is! Map || root['status'] != 1 || root['product'] is! Map) {
      throw StateError('Product not found. You can enter it manually.');
    }
    final product = parseOpenFoodFactsProduct(
      (root['product'] as Map).cast<String, dynamic>(),
      barcode,
      language: language,
    );
    final withImage = allowImages ? await _cacheImage(product) : product;
    _save(withImage);
    return withImage;
  }

  Future<void> remove(String barcode) async {
    final product = history().where((p) => p.barcode == barcode).firstOrNull;
    if (product?.imageCache.isNotEmpty == true) {
      await _deleteCachedImage(product!.imageCache);
    }
    final next = history().where((p) => p.barcode != barcode).take(40).toList();
    Store.instance.setNote(_historyKey, jsonEncode([for (final p in next) p.toJson()]));
  }

  Future<void> clearHistory() async {
    Store.instance.setNote(_historyKey, '[]');
    await clearImageCache();
  }

  void _save(ScannerProduct product) {
    final previous = history();
    final next = [product, ...previous.where((p) => p.barcode != product.barcode)].take(40).toList();
    final retained = next.map((item) => item.barcode).toSet();
    for (final removed in previous.where((item) => !retained.contains(item.barcode))) {
      if (removed.imageCache.isNotEmpty) {
        unawaited(_deleteCachedImage(removed.imageCache));
      }
    }
    Store.instance.setNote(_historyKey, jsonEncode([for (final p in next) p.toJson()]));
  }

  Future<void> _deleteCachedImage(String path) async {
    File? file;
    try {
      file = await _safeCacheFile(path);
      final dir = file.parent;
      final name = file.uri.pathSegments.last;
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is File && entity.uri.pathSegments.last == name) {
          file = entity;
          await entity.delete();
          return;
        }
      }
    } on FileSystemException catch (error) {
      debugPrint('Unable to remove scanner image ${file?.path ?? path}: $error');
    }
  }

  ScannerProduct manual({
    required String barcode,
    required String name,
    String serving = '',
    double? grams,
    ScannerNutrients nutrients = const ScannerNutrients(),
  }) {
    final product = ScannerProduct(
      barcode: normalizeBarcode(barcode) ?? '',
      name: name.trim(),
      serving: serving.trim(),
      grams: grams,
      liquid: parseScannerServingIsLiquid(serving),
      per100: nutrients,
      fetchedAt: DateTime.now().millisecondsSinceEpoch,
    );
    _save(product);
    return product;
  }

  Future<ScannerProduct> _cacheImage(ScannerProduct product) async {
    final barcode = normalizeBarcode(product.barcode);
    final uri = Uri.tryParse(product.imageUrl);
    if (barcode == null ||
        barcode != product.barcode ||
        uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty) {
      return product;
    }
    try {
      final request = http.Request('GET', uri)..followRedirects = false;
      final response = await _client.send(request).timeout(const Duration(seconds: 15));
      final contentLength = response.contentLength;
      if (contentLength != null && contentLength > _maxImageBytes) return product;
      if (response.statusCode < 200 || response.statusCode >= 300) return product;
      final contentType = response.headers['content-type'] ?? '';
      final ext = _imageExtension(contentType);
      if (ext == null) return product;
      final bytes = <int>[];
      await for (final chunk in response.stream) {
        bytes.addAll(chunk);
        if (bytes.length > _maxImageBytes) return product;
      }
      if (!_hasValidImageSignature(bytes, ext)) return product;
      final dir = await _imageCacheDirectory();
      if (!await dir.exists()) await dir.create(recursive: true);
      await for (final entity in dir.list()) {
        if (entity is File && entity.uri.pathSegments.last.startsWith('$barcode.')) {
          await entity.delete();
        }
      }
      final file = File('${dir.path}${Platform.pathSeparator}${product.barcode}.$ext');
      await file.writeAsBytes(bytes, flush: true);
      return ScannerProduct(
        barcode: product.barcode,
        name: product.name,
        brand: product.brand,
        serving: product.serving,
        grams: product.grams,
        liquid: product.liquid,
        per100: product.per100,
        fetchedAt: product.fetchedAt,
        imageUrl: product.imageUrl,
        imageCache: file.path,
      );
    } on TimeoutException catch (error) {
      debugPrint('Scanner image request timed out: $error');
      return product;
    } on http.ClientException catch (error) {
      debugPrint('Scanner image request failed: $error');
      return product;
    } on SocketException catch (error) {
      debugPrint('Scanner image request failed: $error');
      return product;
    } on FileSystemException catch (error) {
      debugPrint('Scanner image cache write failed: $error');
      return product;
    }
  }

  Future<void> clearImageCache() async {
    _clearImagePaths();
    try {
      final dir = await _imageCacheDirectory();
      if (await dir.exists()) await dir.delete(recursive: true);
    } on MissingPluginException catch (error) {
      debugPrint('Scanner image cache is unavailable on this platform: $error');
    } on FlutterError catch (error) {
      debugPrint('Scanner image cache is unavailable before app initialization: $error');
    } on FileSystemException catch (error) {
      debugPrint('Unable to clear scanner image cache: $error');
      rethrow;
    }
  }

  void _clearImagePaths() {
    final next = [for (final product in history()) _withImageCache(product, '')];
    Store.instance.setNote(_historyKey, jsonEncode([for (final product in next) product.toJson()]));
  }

  Future<File> _safeCacheFile(String path) async {
    final dir = await _imageCacheDirectory();
    final file = File(path);
    String normalized(String value) => value.replaceAll('\\', '/').replaceFirst(RegExp(r'/+$'), '');
    if (normalized(file.parent.path) != normalized(dir.path)) {
      return File('${dir.path}${Platform.pathSeparator}.invalid');
    }
    return File('${dir.path}${Platform.pathSeparator}${file.uri.pathSegments.last}');
  }

  bool _looksLikeProductCachePath(ScannerProduct product) {
    final parts = product.imageCache.replaceAll('\\', '/').split('/');
    if (parts.length < 2 || parts[parts.length - 2] != 'food-products') return false;
    return parts.last.startsWith('${product.barcode}.');
  }

  ScannerProduct _withImageCache(ScannerProduct product, String imageCache) => ScannerProduct(
    barcode: product.barcode,
    name: product.name,
    brand: product.brand,
    serving: product.serving,
    grams: product.grams,
    liquid: product.liquid,
    per100: product.per100,
    fetchedAt: product.fetchedAt,
    imageUrl: product.imageUrl,
    imageCache: imageCache,
  );
}

String? _imageExtension(String contentType) {
  final mime = contentType.split(';').first.trim().toLowerCase();
  return switch (mime) {
    'image/jpeg' => 'jpg',
    'image/png' => 'png',
    'image/webp' => 'webp',
    'image/gif' => 'gif',
    _ => null,
  };
}

ScannerProduct parseOpenFoodFactsProduct(
  Map<String, dynamic> product,
  String barcode, {
  String language = 'en',
}) {
  final nutrients = (product['nutriments'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
  String text(String key) => (product[key] as String? ?? '').trim();
  final serving = text('serving_size');
  final grams = _number(product['serving_quantity']) ?? parseScannerServingAmount(serving);
  final name = text('product_name_$language').isNotEmpty
      ? text('product_name_$language')
      : text('product_name').isNotEmpty
      ? text('product_name')
      : 'Product $barcode';
  final unit = (nutrients['energy_unit'] as String? ?? '').toLowerCase();
  final kcal =
      _number(nutrients['energy-kcal_100g']) ??
      _number(nutrients['energy-kj_100g'])?.let((value) => value / 4.184) ??
      _number(nutrients['energy_100g'])?.let((value) => unit == 'kcal' ? value : value / 4.184);
  return ScannerProduct(
    barcode: barcode,
    name: name,
    brand: text('brands'),
    serving: serving,
    grams: grams,
    liquid: parseScannerServingIsLiquid(serving),
    imageUrl: text('image_front_small_url'),
    per100: ScannerNutrients(
      kcal: kcal,
      protein: _number(nutrients['proteins_100g']),
      carbs: _number(nutrients['carbohydrates_100g']),
      fat: _number(nutrients['fat_100g']),
      fiber: _number(nutrients['fiber_100g']),
      sugar: _number(nutrients['sugars_100g']),
      sodium: _number(nutrients['sodium_100g']),
      sat: _number(nutrients['saturated-fat_100g']),
      trans: _number(nutrients['trans-fat_100g']),
      mono: _number(nutrients['monounsaturated-fat_100g']),
      poly: _number(nutrients['polyunsaturated-fat_100g']),
      iron: _number(nutrients['iron_100g']),
      potassium: _number(nutrients['potassium_100g']),
    ),
    fetchedAt: DateTime.now().millisecondsSinceEpoch,
  );
}

String? normalizeBarcode(String value, {bool upcE = false}) {
  final cleaned = value.trim();
  if (RegExp(r'[^0-9\s-]').hasMatch(cleaned)) return null;
  var code = cleaned.replaceAll(RegExp(r'[\s-]'), '');
  if (upcE) {
    if (code.length != 8 || !'01'.contains(code[0])) return null;
    final digits = code.substring(1, 7);
    final body = switch (digits[5]) {
      '0' || '1' || '2' => '${code[0]}${digits.substring(0, 2)}${digits[5]}0000${digits.substring(2, 5)}',
      '3' => '${code[0]}${digits.substring(0, 3)}00000${digits.substring(3, 5)}',
      '4' => '${code[0]}${digits.substring(0, 4)}00000${digits[4]}',
      _ => '${code[0]}${digits.substring(0, 5)}0000${digits[5]}',
    };
    code = '$body${code[7]}';
    if (!_hasValidCheckDigit(code)) return null;
  } else {
    if (![8, 12, 13, 14].contains(code.length) || !_hasValidCheckDigit(code)) return null;
  }
  return code.length == 12 ? '0$code' : code;
}

bool _hasValidCheckDigit(String code) {
  var sum = 0;
  var weight = 3;
  for (var index = code.length - 2; index >= 0; index--) {
    sum += int.parse(code[index]) * weight;
    weight = weight == 3 ? 1 : 3;
  }
  return (10 - sum % 10) % 10 == int.parse(code[code.length - 1]);
}

double? _number(Object? value) {
  final number = value is num ? value.toDouble() : double.tryParse('$value'.replaceAll(',', '.'));
  return number != null && number.isFinite && number >= 0 ? number : null;
}

double? parseScannerServingAmount(String text) {
  final cleaned = text.replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();
  if (RegExp(r'\bper\s*100\s*(?:g|ml|l)\b').hasMatch(cleaned) ||
      RegExp(r'\b\d+(?:[.,]\d+)?\s*(?:-|–|to)\s*\d').hasMatch(cleaned) ||
      RegExp(r'\bor\b').hasMatch(cleaned)) {
    return null;
  }
  double? matchUnit(String units, [double factor = 1]) {
    final match = RegExp('(\\d+(?:[.,]\\d+)?)\\s*(?:$units)\\b').firstMatch(cleaned);
    final value = _number(match?.group(1));
    return value == null ? null : value * factor;
  }

  return matchUnit(r'g|gr|gram|grams|gramme|grammes|gramo|gramos|gramm') ??
      matchUnit(r'ml|milliliter|milliliters|millilitre|millilitres') ??
      matchUnit(r'cl|centiliter|centiliters|centilitre|centilitres', 10) ??
      matchUnit(r'l|liter|liters|litre|litres', 1000);
}

bool parseScannerServingIsLiquid(String text) => RegExp(
  r'(?<![a-z])(?:ml|cl|millil(?:iter|itre)s?|centil(?:iter|itre)s?|l|lit(?:er|re)s?)\b',
  caseSensitive: false,
).hasMatch(text);

bool _hasValidImageSignature(List<int> bytes, String extension) {
  bool beginsWith(List<int> prefix) =>
      bytes.length >= prefix.length && prefix.indexed.every((item) => bytes[item.$1] == item.$2);
  return switch (extension) {
    'jpg' => beginsWith(const [0xff, 0xd8, 0xff]),
    'png' => beginsWith(const [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    'gif' => beginsWith(const [0x47, 0x49, 0x46, 0x38]),
    'webp' =>
      bytes.length >= 12 &&
          beginsWith(const [0x52, 0x49, 0x46, 0x46]) &&
          bytes.sublist(8, 12).indexed.every((item) => item.$2 == const [0x57, 0x45, 0x42, 0x50][item.$1]),
    _ => false,
  };
}

extension<T> on T? {
  R? let<R>(R Function(T value) transform) => this == null ? null : transform(this as T);
}
