import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/heart_monitor.dart';

class FakeHeartMonitorGateway implements HeartMonitorGateway {
  final controller = StreamController<HeartMonitorEvent>.broadcast(sync: true);
  final Completer<HeartMonitorResult<void>>? pendingConnect;
  final List<Future<HeartMonitorResult<void>>> connectReplies = [];
  final List<String> connections = [];
  HeartMonitorResult<void> stopResult = const HeartMonitorSuccess(null);
  int stops = 0;

  FakeHeartMonitorGateway({this.pendingConnect});

  @override
  Stream<HeartMonitorEvent> get events => controller.stream;

  @override
  Future<HeartMonitorResult<bool>> available() async => const HeartMonitorSuccess(true);

  @override
  Future<HeartMonitorResult<HeartMonitorDevice>> pair() async => const HeartMonitorCancelled();

  @override
  Future<HeartMonitorResult<void>> connect(String id) {
    connections.add(id);
    if (connectReplies.isNotEmpty) return connectReplies.removeAt(0);
    return pendingConnect?.future ?? Future.value(const HeartMonitorSuccess(null));
  }

  @override
  Future<HeartMonitorResult<void>> stop() async {
    stops++;
    return stopResult;
  }

  @override
  Future<HeartMonitorResult<void>> forget(String id) async => const HeartMonitorSuccess(null);
}

void main() {
  test('tracks valid workout samples and resets for a new session', () async {
    final gateway = FakeHeartMonitorGateway();
    final monitor = HeartMonitorController(gateway);
    addTearDown(() async {
      monitor.dispose();
      await gateway.controller.close();
    });

    final session = Object();
    monitor.sync(owner: session, live: true, deviceId: 'strap');
    await Future<void>.delayed(Duration.zero);
    gateway.controller.add(const HeartMonitorReading(29));
    gateway.controller.add(const HeartMonitorReading(80));
    gateway.controller.add(const HeartMonitorReading(100));
    gateway.controller.add(const HeartMonitorReading(120));
    gateway.controller.add(const HeartMonitorReading(241));
    expect(monitor.stats, (avg: 100, max: 120));
    expect(monitor.bpm, 120);

    monitor.sync(owner: session, live: false, deviceId: 'strap');
    gateway.controller.add(const HeartMonitorReading(200));
    expect(monitor.bpm, isNull);
    expect(monitor.stats, (avg: 100, max: 120));

    monitor.sync(owner: Object(), live: true, deviceId: 'strap');
    expect(monitor.stats, isNull);
    await Future<void>.delayed(Duration.zero);
  });

  test('stops a connection that completes after the workout ends', () async {
    final pending = Completer<HeartMonitorResult<void>>();
    final gateway = FakeHeartMonitorGateway(pendingConnect: pending);
    final monitor = HeartMonitorController(gateway);
    addTearDown(() async {
      monitor.dispose();
      await gateway.controller.close();
    });

    final session = Object();
    monitor.sync(owner: session, live: true, deviceId: 'strap');
    monitor.sync(owner: session, live: false, deviceId: 'strap');
    pending.complete(const HeartMonitorSuccess(null));
    await Future<void>.delayed(Duration.zero);
    expect(gateway.stops, 1);
    expect(monitor.bpm, isNull);
  });

  test('honors a retry requested while a connection is still pending', () async {
    final pending = Completer<HeartMonitorResult<void>>();
    final gateway = FakeHeartMonitorGateway();
    gateway.connectReplies.add(pending.future);
    final monitor = HeartMonitorController(gateway);
    addTearDown(() async {
      monitor.dispose();
      await gateway.controller.close();
    });

    monitor.sync(owner: Object(), live: true, deviceId: 'strap');
    monitor.retry();
    pending.complete(const HeartMonitorFailure(HeartMonitorError.unavailable));
    await Future<void>.delayed(Duration.zero);

    expect(gateway.connections, ['strap', 'strap']);
    expect(monitor.error, isNull);
    gateway.controller.add(const HeartMonitorReading(90));
    expect(monitor.bpm, 90);
  });

  test('surfaces stop failures and clears errors when readings recover', () async {
    final gateway = FakeHeartMonitorGateway();
    final monitor = HeartMonitorController(gateway);
    addTearDown(() async {
      monitor.dispose();
      await gateway.controller.close();
    });

    final session = Object();
    monitor.sync(owner: session, live: true, deviceId: 'strap');
    await Future<void>.delayed(Duration.zero);
    gateway.controller.addError(StateError('notification failed'));
    expect(monitor.error, HeartMonitorError.platform);
    expect(monitor.canRetry, isTrue);
    gateway.controller.add(const HeartMonitorReading(100));
    expect(monitor.error, isNull);

    gateway.stopResult = const HeartMonitorFailure(HeartMonitorError.platform);
    monitor.retry();
    await Future<void>.delayed(Duration.zero);
    expect(monitor.error, HeartMonitorError.platform);
    expect(monitor.canRetry, isTrue);
    gateway.stopResult = const HeartMonitorSuccess(null);
    monitor.retry();
    await Future<void>.delayed(Duration.zero);
    expect(monitor.error, isNull);
    expect(gateway.connections, ['strap', 'strap']);
  });

  test('stops a pending connection after disposal', () async {
    final pending = Completer<HeartMonitorResult<void>>();
    final gateway = FakeHeartMonitorGateway(pendingConnect: pending);
    final monitor = HeartMonitorController(gateway);
    monitor.sync(owner: Object(), live: true, deviceId: 'strap');
    monitor.dispose();
    pending.complete(const HeartMonitorSuccess(null));
    await Future<void>.delayed(Duration.zero);
    expect(gateway.stops, 1);
    await gateway.controller.close();
  });
}
