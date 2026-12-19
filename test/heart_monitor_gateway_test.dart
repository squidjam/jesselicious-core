import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/native/heart_monitor_gateway.dart';
import 'package:jesselicious/services/heart_monitor.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('jesselicious/strap');
  const watchChannel = MethodChannel('jesselicious/heart');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    messenger.setMockMethodCallHandler(watchChannel, null);
  });

  test('checks the native protocol before reporting availability', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'version') return 1;
      if (call.method == 'canPair') return true;
      return null;
    });
    final result = await NativeHeartMonitorGateway().available();
    expect(result, isA<HeartMonitorSuccess<bool>>());
    expect((result as HeartMonitorSuccess<bool>).value, isTrue);

    messenger.setMockMethodCallHandler(channel, (call) async => call.method == 'version' ? 2 : true);
    final mismatch = await NativeHeartMonitorGateway().available();
    expect((mismatch as HeartMonitorFailure<bool>).error, HeartMonitorError.invalidResponse);
  });

  test('distinguishes permission denial, cancellation and a selected device', () async {
    Object? picked;
    var granted = false;
    messenger.setMockMethodCallHandler(channel, (call) async => switch (call.method) {
          'permission' => granted,
          'available' => true,
          'pair' => picked,
          _ => null,
        });
    final gateway = NativeHeartMonitorGateway();
    final denied = await gateway.pair();
    expect((denied as HeartMonitorFailure<HeartMonitorDevice>).error, HeartMonitorError.permissionDenied);

    granted = true;
    expect(await gateway.pair(), isA<HeartMonitorCancelled<HeartMonitorDevice>>());
    picked = {'id': 'AA:BB', 'name': 'Monitor'};
    final paired = await gateway.pair();
    expect((paired as HeartMonitorSuccess<HeartMonitorDevice>).value, (id: 'AA:BB', name: 'Monitor'));

    picked = {'id': '', 'name': 'Monitor'};
    final malformed = await gateway.pair();
    expect((malformed as HeartMonitorFailure<HeartMonitorDevice>).error, HeartMonitorError.invalidResponse);
  });

  test('watch checks its sensor and requests permission before starting', () async {
    var supported = false;
    var allowed = false;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(watchChannel, (call) async {
      calls.add(call.method);
      return switch (call.method) {
        'version' => 1,
        'available' => supported,
        'permission' => allowed,
        'start' => true,
        _ => null,
      };
    });
    final gateway = NativeHeartMonitorGateway.watch();
    expect((await gateway.available() as HeartMonitorSuccess<bool>).value, isFalse);
    expect((await gateway.connect('watch') as HeartMonitorFailure<void>).error, HeartMonitorError.unavailable);
    expect(calls, isNot(contains('permission')));

    supported = true;
    expect((await gateway.connect('watch') as HeartMonitorFailure<void>).error, HeartMonitorError.permissionDenied);
    expect(calls, isNot(contains('start')));
    allowed = true;
    expect(await gateway.connect('watch'), isA<HeartMonitorSuccess<void>>());
    expect(calls.last, 'start');
    expect(await gateway.stop(), isA<HeartMonitorSuccess<void>>());
  });
}
