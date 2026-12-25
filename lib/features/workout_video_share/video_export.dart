import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _videoChannel = MethodChannel('gymmane/video');

bool get videoExportAvailable => !kIsWeb && Platform.isAndroid;

class VideoFrame {
  const VideoFrame(this.rgba, this.stride);

  final Uint8List rgba;
  final int stride;
}

class WorkoutVideoExporter {
  const WorkoutVideoExporter();

  Future<String> render({
    required String path,
    required int width,
    required int height,
    required int fps,
    required int frameCount,
    required Future<VideoFrame> Function(int frame, int total) captureFrame,
    void Function(double progress)? onProgress,
    bool Function()? isCancelled,
  }) async {
    if (width < 2 || height < 2 || fps < 1 || frameCount < 1) {
      throw ArgumentError('Video dimensions, frame rate, and frame count must be positive.');
    }

    final videoWidth = width & ~1;
    final videoHeight = height & ~1;
    final writer = await VideoWriter.start(path, width: videoWidth, height: videoHeight, fps: fps);
    try {
      for (var i = 0; i < frameCount; i++) {
        if (isCancelled?.call() == true) throw StateError('Video export cancelled.');
        final frame = await captureFrame(i, frameCount);
        await writer.frame(frame.rgba, frame.stride);
        onProgress?.call((i + 1) / frameCount);
      }
      if (isCancelled?.call() == true) throw StateError('Video export cancelled.');
      return await writer.finish();
    } catch (_) {
      await writer.cancel();
      rethrow;
    }
  }
}

class VideoWriter {
  VideoWriter._(this.path);

  final String path;
  bool _open = true;

  static Future<VideoWriter> start(String path, {int width = 1080, int height = 1920, int fps = 30}) async {
    await _videoChannel.invokeMethod<void>('start', {
      'path': path,
      'width': width,
      'height': height,
      'fps': fps,
    });
    return VideoWriter._(path);
  }

  Future<void> frame(Uint8List rgba, int stride) async {
    if (!_open) throw StateError('Video writer is closed.');
    await _videoChannel.invokeMethod<void>('frame', {'rgba': rgba, 'stride': stride});
  }

  Future<String> finish() async {
    if (!_open) throw StateError('Video writer is closed.');
    try {
      final path = await _videoChannel.invokeMethod<String>('finish') ?? this.path;
      _open = false;
      return path;
    } catch (_) {
      await cancel();
      rethrow;
    }
  }

  Future<void> cancel() async {
    if (!_open) return;
    _open = false;
    try {
      await _videoChannel.invokeMethod<void>('cancel');
    } catch (_) {}
  }
}

Future<bool> saveVideoToGallery(String path, String name) async {
  try {
    return await _videoChannel.invokeMethod<bool>('save', {'path': path, 'name': name}) ?? false;
  } catch (_) {
    return false;
  }
}
