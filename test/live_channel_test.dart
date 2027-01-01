import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/live_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('takes pending actions once and still delivers immediate actions', () async {
    const name = 'test/live_recovery_channel';
    final calls = <MethodCall>[];
    final live = LiveChannel(name);
    final pending = <Map<String, dynamic>>[];
    final actions = <String>[];
    final channel = MethodChannel(name);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return call.method == 'takePending'
          ? {
              'session': 'session-1',
              'ids': ['pause'],
              'at': [7],
            }
          : null;
    });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    await live.listen(actions.add, pending.add);
    await live.listen(actions.add, pending.add);

    expect(calls.where((call) => call.method == 'takePending'), hasLength(1));
    expect(pending.single['ids'], ['pause']);
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
      name,
      const StandardMethodCodec().encodeMethodCall(const MethodCall('action', 'skip')),
      (_) {},
    );
    expect(actions, ['skip']);
  });

  test('pending tap parser preserves timestamps and accepts missing timestamps', () {
    expect(
      LiveChannel.taps({
        'ids': ['pause', 'done'],
        'at': [5],
      }),
      [(id: 'pause', at: DateTime.fromMillisecondsSinceEpoch(5)), (id: 'done', at: null)],
    );
    expect(LiveChannel.taps({}), isEmpty);
  });

  test('skips unchanged content and resends after forgetting it', () {
    final live = LiveChannel('test/live_recovery_changes');

    expect(live.changed('a'), isTrue);
    expect(live.changed('a'), isFalse);
    live.forget();
    expect(live.changed('a'), isTrue);
  });

  test('forget reports whether content was shown', () {
    final live = LiveChannel('test/live_recovery_forget');
    expect(live.forget(), isFalse);
    live.changed('a');
    expect(live.forget(), isTrue);
    expect(live.forget(), isFalse);
  });

  test('listen treats an unimplemented channel as unavailable', () async {
    final live = LiveChannel('test/live_recovery_missing');
    await expectLater(live.listen((_) {}, (_) {}), completes);
  });

  test('coalesces updates that arrive while a push is running', () async {
    final live = LiveChannel('test/live_recovery_run');
    var pushes = 0;
    Future<void> push() async {
      pushes++;
      await Future<void>.delayed(Duration.zero);
    }

    final first = live.run(push);
    await live.run(push);
    await live.run(push);
    await first;

    expect(pushes, 2);
  });

  test('ends once until content is shown again', () async {
    const name = 'test/live_recovery_end';
    final calls = <MethodCall>[];
    final channel = MethodChannel(name);
    final live = LiveChannel(name);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return null;
    });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    await live.end();
    await live.end();
    expect(calls.where((call) => call.method == 'end'), hasLength(1));
    live.changed('x');
    await live.end();
    expect(calls.where((call) => call.method == 'end'), hasLength(2));
    var cleared = 0;
    live.changed('y');
    await live.end(() async {
      cleared++;
    });
    expect(cleared, 1);
  });
}
