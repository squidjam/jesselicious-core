import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/features/workout_video_share/instagram_story.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Instagram Story shares sticker and video files through the app channel', () async {
    final directory = await Directory.systemTemp.createTemp('instagram-story-test-');
    addTearDown(() async => directory.delete(recursive: true));
    instagramPlatformForTests = true;
    addTearDown(() => instagramPlatformForTests = null);

    const story = MethodChannel('jesselicious/story');
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(paths, (_) async => directory.path);
    messenger.setMockMethodCallHandler(story, (call) async {
      calls.add(call);
      return true;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(paths, null);
      messenger.setMockMethodCallHandler(story, null);
    });

    expect(await instagramInstalled(), isTrue);
    final stickerBytes = Uint8List.fromList([1, 2, 3]);
    expect(await shareInstagramStory(stickerBytes, top: const Color(0xFF123456)), isTrue);
    final video = File('${directory.path}/source.mp4')..writeAsBytesSync([4, 5, 6]);
    expect(await shareInstagramStory(null, background: video), isTrue);

    expect(calls.map((call) => call.method), ['available', 'share', 'share']);
    final stickerArgs = calls[1].arguments as Map;
    expect(stickerArgs['top'], '#123456');
    expect(File(stickerArgs['sticker'] as String).readAsBytesSync(), stickerBytes);
    final videoArgs = calls[2].arguments as Map;
    expect(videoArgs['background'], endsWith('.mp4'));
    expect(File(videoArgs['background'] as String).readAsBytesSync(), [4, 5, 6]);
  });
}
