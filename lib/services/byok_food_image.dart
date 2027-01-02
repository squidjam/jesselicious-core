import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'byok_ai_types.dart';

enum ByokFoodImageFailure { invalidImage, tooLarge }

final class ByokFoodImageException implements Exception {
  const ByokFoodImageException(this.failure);

  final ByokFoodImageFailure failure;
}

final class ByokFoodImageNormalizer {
  const ByokFoodImageNormalizer();

  static const int maxDimension = 1600;
  static const int maxSourceBytes = 32 * 1024 * 1024;

  ByokAttachment normalize(List<int> sourceBytes) {
    if (sourceBytes.isEmpty) {
      throw const ByokFoodImageException(ByokFoodImageFailure.invalidImage);
    }
    if (sourceBytes.length > maxSourceBytes) {
      throw const ByokFoodImageException(ByokFoodImageFailure.tooLarge);
    }

    final decoded = img.decodeImage(Uint8List.fromList(sourceBytes));
    if (decoded == null || decoded.width <= 0 || decoded.height <= 0) {
      throw const ByokFoodImageException(ByokFoodImageFailure.invalidImage);
    }

    final oriented = img.bakeOrientation(decoded);
    final scale = math.min(1.0, maxDimension / math.max(oriented.width, oriented.height));
    var candidate = img.copyResize(
      oriented,
      width: math.max(1, (oriented.width * scale).round()),
      height: math.max(1, (oriented.height * scale).round()),
    );
    var quality = 85;

    while (true) {
      final cleanPixels = _copyPixelsWithoutMetadata(candidate);
      final encoded = img.encodeJpg(cleanPixels, quality: quality);
      if (encoded.length <= byokMaxAttachmentBytes) {
        return ByokAttachment(name: 'food-source.jpg', mimeType: 'image/jpeg', bytes: encoded);
      }

      if (quality > 45) {
        quality -= 10;
        continue;
      }
      if (math.max(candidate.width, candidate.height) <= 256) {
        throw const ByokFoodImageException(ByokFoodImageFailure.tooLarge);
      }

      candidate = img.copyResize(
        candidate,
        width: math.max(1, (candidate.width * 0.8).round()),
        height: math.max(1, (candidate.height * 0.8).round()),
      );
      quality = 80;
    }
  }

  img.Image _copyPixelsWithoutMetadata(img.Image source) {
    final clean = img.Image(width: source.width, height: source.height, numChannels: 3);
    for (var y = 0; y < source.height; y++) {
      for (var x = 0; x < source.width; x++) {
        clean.setPixel(x, y, source.getPixel(x, y));
      }
    }
    return clean;
  }
}
