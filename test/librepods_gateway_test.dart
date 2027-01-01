import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/native/librepods_gateway.dart';
import 'package:jesselicious/services/heart_monitor.dart';
import 'package:jesselicious/services/librepods_monitor.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const control = MethodChannel('jesselicious/librepods');
  const health = MethodChannel('jesselicious/health');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(control, null);
    messenger.setMockMethodCallHandler(health, null);
  });

  test('validates control responses and reads timestamped Health Connect samples', () async {
    messenger.setMockMethodCallHandler(
      control,
      (call) async => switch (call.method) {
        'version' => 1,
        'installed' => true,
        'request' => true,
        'release' => false,
        _ => null,
      },
    );
    final now = DateTime(2026, 1, 1);
    messenger.setMockMethodCallHandler(health, (call) async {
      expect(call.method, 'readMetric');
      expect(call.arguments['metric'], 'workoutHr');
      return [
        [now.millisecondsSinceEpoch, 123],
      ];
    });
    final gateway = NativeLibrePodsGateway();
    expect((await gateway.installed() as HeartMonitorSuccess<bool>).value, isTrue);
    expect(await gateway.request(), isA<HeartMonitorSuccess<void>>());
    expect((await gateway.release() as HeartMonitorFailure<void>).error, HeartMonitorError.unavailable);
    final result = await gateway.readings(now.subtract(const Duration(seconds: 20)), now);
    expect((result as HeartMonitorSuccess<List<TimedHeartReading>>).value, [(time: now, bpm: 123)]);

    messenger.setMockMethodCallHandler(
      health,
      (_) async => [
        ['bad', 123],
      ],
    );
    final malformed = await gateway.readings(now.subtract(const Duration(seconds: 20)), now);
    expect(
      (malformed as HeartMonitorFailure<List<TimedHeartReading>>).error,
      HeartMonitorError.invalidResponse,
    );
  });

  test('converts native platform exceptions into typed failures', () async {
    messenger.setMockMethodCallHandler(control, (call) async => throw PlatformException(code: 'boom'));
    final result = await NativeLibrePodsGateway().request();

    expect(result, isA<HeartMonitorFailure<void>>());
    expect((result as HeartMonitorFailure<void>).error, HeartMonitorError.platform);
  });
}
