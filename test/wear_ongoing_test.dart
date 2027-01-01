import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/native/wear_ongoing_gateway.dart';
import 'package:jesselicious/services/wear_ongoing.dart';

class _FakeGateway implements WearOngoingGateway {
  final calls = <String?>[];
  Completer<void>? wait;
  bool fail = false;

  @override
  Future<void> setTitle(String? title) async {
    calls.add(title);
    if (fail) throw StateError('unavailable');
    final pending = wait;
    if (pending != null) {
      wait = null;
      await pending.future;
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('publishes the initial state, changed titles and stop only once each', () async {
    final gateway = _FakeGateway();
    final controller = WearOngoing(gateway);
    await controller.sync(null);
    await controller.sync(null);
    await controller.sync('Leg day');
    await controller.sync('Leg day');
    await controller.sync(null);
    expect(gateway.calls, [null, 'Leg day', null]);
  });

  test('a stop requested during an in-flight start is sent after the start', () async {
    final gateway = _FakeGateway()..wait = Completer<void>();
    final wait = gateway.wait!;
    final controller = WearOngoing(gateway);
    final start = controller.sync('Training');
    final stop = controller.sync(null);
    expect(gateway.calls, ['Training']);
    wait.complete();
    await Future.wait([start, stop]);
    expect(gateway.calls, ['Training', null]);
  });

  test('a failed update is reported and retried on the next sync', () async {
    final gateway = _FakeGateway()..fail = true;
    final controller = WearOngoing(gateway);
    await expectLater(controller.sync('Training'), throwsStateError);
    gateway.fail = false;
    await controller.sync('Training');
    expect(gateway.calls, ['Training', 'Training']);
  });

  test('native gateway sends the versioned title and stop contract', () async {
    const channel = MethodChannel('jesselicious/wear_ongoing');
    final calls = <MethodCall>[];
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
    const gateway = NativeWearOngoingGateway();
    await gateway.setTitle('Training');
    await gateway.setTitle(null);
    expect(calls.map((call) => call.method), ['set', 'set']);
    expect(calls.map((call) => call.arguments), [
      {'version': 1, 'title': 'Training'},
      {'version': 1, 'title': null},
    ]);
  });
}
