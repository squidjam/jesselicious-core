import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/features/workout_video_share/video_export.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('gymmane/video');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('video exporter sends frames in order and reports progress', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      if (call.method == 'finish') return 'clip.mp4';
      return null;
    });
    final progress = <double>[];
    var captured = 0;

    final path = await const WorkoutVideoExporter().render(
      path: 'clip.mp4',
      width: 721,
      height: 1281,
      fps: 15,
      frameCount: 3,
      captureFrame: (frame, total) async {
        expect(frame, captured++);
        expect(total, 3);
        return VideoFrame(Uint8List(8), 2);
      },
      onProgress: progress.add,
    );

    expect(path, 'clip.mp4');
    expect(calls.map((call) => call.method), ['start', 'frame', 'frame', 'frame', 'finish']);
    expect(calls.first.arguments, {'path': 'clip.mp4', 'width': 720, 'height': 1280, 'fps': 15});
    expect(progress, [1 / 3, 2 / 3, 1]);
  });

  test('video exporter cancels native writer when frame capture fails', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return null;
    });

    await expectLater(
      const WorkoutVideoExporter().render(
        path: 'clip.mp4',
        width: 720,
        height: 1280,
        fps: 15,
        frameCount: 2,
        captureFrame: (_, _) => throw StateError('capture failed'),
      ),
      throwsStateError,
    );

    expect(calls.map((call) => call.method), ['start', 'cancel']);
  });

  test('video exporter stops promptly when the user requests cancellation', () async {
    final calls = <MethodCall>[];
    var cancelled = false;
    var captured = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return null;
    });

    await expectLater(
      const WorkoutVideoExporter().render(
        path: 'clip.mp4',
        width: 720,
        height: 1280,
        fps: 15,
        frameCount: 3,
        isCancelled: () => cancelled,
        captureFrame: (_, _) async {
          captured++;
          cancelled = true;
          return VideoFrame(Uint8List(8), 2);
        },
      ),
      throwsStateError,
    );

    expect(captured, 1);
    expect(calls.map((call) => call.method), ['start', 'frame', 'cancel']);
  });
}
