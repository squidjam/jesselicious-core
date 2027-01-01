import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

const _storyChannel = MethodChannel('jesselicious/story');

@visibleForTesting
bool? instagramForTests;

@visibleForTesting
bool? instagramPlatformForTests;

bool _instagramSupported() => instagramPlatformForTests ?? (!kIsWeb && Platform.isAndroid);

Future<bool> instagramInstalled() async {
  if (instagramForTests != null) return instagramForTests!;
  if (!_instagramSupported()) return false;
  try {
    return await _storyChannel.invokeMethod<bool>('available') ?? false;
  } catch (_) {
    return false;
  }
}

String _hex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

Future<bool> shareInstagramStory(Uint8List? sticker, {File? background, Color? top, Color? bottom}) async {
  if (!_instagramSupported() || (sticker == null && background == null)) return false;
  try {
    final root = await getTemporaryDirectory();
    final dir = Directory('${root.path}/stories/${DateTime.now().microsecondsSinceEpoch}');
    await dir.create(recursive: true);
    final stickerFile = sticker == null ? null : File('${dir.path}/sticker.png');
    if (sticker != null) await stickerFile!.writeAsBytes(sticker, flush: true);
    String? backgroundPath;
    if (background != null) {
      final lower = background.path.toLowerCase();
      final extension = lower.endsWith('.mp4')
          ? 'mp4'
          : lower.endsWith('.png')
          ? 'png'
          : 'jpg';
      backgroundPath = (await background.copy('${dir.path}/background.$extension')).path;
    }
    return await _storyChannel.invokeMethod<bool>('share', {
          'sticker': stickerFile?.path,
          'background': backgroundPath,
          'top': top == null ? null : _hex(top),
          'bottom': bottom == null ? null : _hex(bottom),
        }) ??
        false;
  } catch (_) {
    return false;
  }
}
