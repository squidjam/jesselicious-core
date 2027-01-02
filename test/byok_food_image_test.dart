import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:jesselicious/services/byok_ai_types.dart';
import 'package:jesselicious/services/byok_food_image.dart';

void main() {
  const normalizer = ByokFoodImageNormalizer();

  test('normalizes orientation and removes EXIF metadata before creating an attachment', () {
    final source = img.encodeJpg(img.Image(width: 2, height: 1));
    final withExif = _addOrientationExif(source, 6);
    expect(_contains(withExif, [69, 120, 105, 102, 0, 0]), isTrue);

    final attachment = normalizer.normalize(withExif);
    final normalized = img.decodeImage(Uint8List.fromList(attachment.bytes));

    expect(attachment.name, 'food-source.jpg');
    expect(attachment.mimeType, 'image/jpeg');
    expect(attachment.bytes.length, lessThanOrEqualTo(byokMaxAttachmentBytes));
    expect(normalized?.width, 1);
    expect(normalized?.height, 2);
    expect(_contains(attachment.bytes, [69, 120, 105, 102, 0, 0]), isFalse);
  });

  test('resizes large images to the configured long-edge limit', () {
    final source = img.encodeJpg(img.Image(width: 1800, height: 900));

    final attachment = normalizer.normalize(source);
    final normalized = img.decodeImage(Uint8List.fromList(attachment.bytes));

    expect(normalized, isNotNull);
    expect(normalized!.width, 1600);
    expect(normalized.height, 800);
    expect(attachment.bytes.length, lessThanOrEqualTo(byokMaxAttachmentBytes));
  });

  test('rejects invalid image bytes instead of forwarding them', () {
    expect(() => normalizer.normalize([1, 2, 3]), throwsA(isA<ByokFoodImageException>()));
  });
}

Uint8List _addOrientationExif(List<int> jpeg, int orientation) {
  final payload = <int>[
    69,
    120,
    105,
    102,
    0,
    0,
    73,
    73,
    42,
    0,
    8,
    0,
    0,
    0,
    1,
    0,
    18,
    1,
    3,
    0,
    1,
    0,
    0,
    0,
    orientation,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
  ];
  final length = payload.length + 2;
  final segment = <int>[0xff, 0xe1, length >> 8, length & 0xff, ...payload];
  return Uint8List.fromList([...jpeg.take(2), ...segment, ...jpeg.skip(2)]);
}

bool _contains(List<int> bytes, List<int> sequence) {
  for (var start = 0; start <= bytes.length - sequence.length; start++) {
    var match = true;
    for (var offset = 0; offset < sequence.length; offset++) {
      if (bytes[start + offset] != sequence[offset]) {
        match = false;
        break;
      }
    }
    if (match) return true;
  }
  return false;
}
