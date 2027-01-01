import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/heart_monitor.dart';
import 'package:jesselicious/services/librepods_monitor.dart';

class _FakeLibrePodsGateway implements LibrePodsGateway {
  final calls = <String>[];
  final lost = StreamController<void>.broadcast(sync: true);
  @override
  Stream<void> get disconnected => lost.stream;
  HeartMonitorResult<void> requestResult = const HeartMonitorSuccess(null);
  HeartMonitorResult<void> releaseResult = const HeartMonitorSuccess(null);
  HeartMonitorResult<bool> installedResult = const HeartMonitorSuccess(true);
  List<TimedHeartReading> samples = [];
  HeartMonitorResult<List<TimedHeartReading>>? readingResult;
  Completer<HeartMonitorResult<void>>? pendingRequest;
  Completer<HeartMonitorResult<List<TimedHeartReading>>>? pendingRead;

  @override
  Future<HeartMonitorResult<bool>> installed() async => installedResult;

  @override
  Future<HeartMonitorResult<void>> request() {
    calls.add('request');
    return pendingRequest?.future ?? Future.value(requestResult);
  }

  @override
  Future<HeartMonitorResult<void>> release() async {
    calls.add('release');
    return releaseResult;
  }

  @override
  Future<HeartMonitorResult<List<TimedHeartReading>>> readings(DateTime from, DateTime to) =>
      pendingRead?.future ?? Future.value(readingResult ?? HeartMonitorSuccess(samples));
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  test('refreshes the installed state from the gateway', () async {
    final gateway = _FakeLibrePodsGateway();
    final monitor = LibrePodsMonitor(gateway);
    addTearDown(monitor.dispose);

    await monitor.initialize();
    expect(monitor.installed, isTrue);
    gateway.installedResult = const HeartMonitorSuccess(false);
    await monitor.initialize();
    expect(monitor.installed, isFalse);

    monitor.sync(false);
    await _flush();
  });

  test('requests only while wanted and releases on pause', () async {
    final gateway = _FakeLibrePodsGateway();
    final now = DateTime(2026, 1, 1);
    gateway.samples = [
      (time: now.subtract(const Duration(seconds: 3)), bpm: 115),
      (time: now.subtract(const Duration(seconds: 1)), bpm: 125),
      (time: now.subtract(const Duration(seconds: 16)), bpm: 180),
    ];
    final monitor = LibrePodsMonitor(gateway, now: () => now);
    addTearDown(monitor.dispose);

    monitor.sync(false);
    await _flush();
    monitor.sync(true);
    await _flush();
    expect(monitor.bpm, 125);
    monitor.sync(true);
    await _flush();
    expect(gateway.calls, ['release', 'request']);
    monitor.sync(false);
    await _flush();
    expect(monitor.bpm, isNull);
    monitor.sync(true);
    await _flush();
    expect(gateway.calls, ['release', 'request', 'release', 'request']);
  });

  test('discards readings returned after a workout stops', () async {
    final gateway = _FakeLibrePodsGateway();
    final pending = Completer<HeartMonitorResult<List<TimedHeartReading>>>();
    gateway.pendingRead = pending;
    final now = DateTime(2026, 1, 1);
    final monitor = LibrePodsMonitor(gateway, now: () => now);
    addTearDown(monitor.dispose);

    monitor.sync(true);
    await _flush();
    monitor.sync(false);
    pending.complete(HeartMonitorSuccess([(time: now, bpm: 140)]));
    await _flush();
    expect(monitor.bpm, isNull);
    expect(gateway.calls, ['request', 'release']);
  });

  test('releases a request that completes after disposal', () async {
    final gateway = _FakeLibrePodsGateway();
    final pending = Completer<HeartMonitorResult<void>>();
    gateway.pendingRequest = pending;
    final monitor = LibrePodsMonitor(gateway);
    monitor.sync(true);
    monitor.dispose();
    pending.complete(const HeartMonitorSuccess(null));
    await _flush();
    expect(gateway.calls, ['request', 'release']);
  });

  test('backs off after failure and allows an explicit retry', () async {
    final gateway = _FakeLibrePodsGateway();
    gateway.requestResult = const HeartMonitorFailure(HeartMonitorError.unavailable);
    final now = DateTime(2026, 1, 1);
    final monitor = LibrePodsMonitor(gateway, now: () => now);
    addTearDown(monitor.dispose);

    monitor.sync(true);
    await _flush();
    expect(monitor.error, HeartMonitorError.unavailable);
    expect(monitor.isPolling, isFalse);
    monitor.sync(true);
    await _flush();
    expect(gateway.calls, ['request']);
    gateway.requestResult = const HeartMonitorSuccess(null);
    monitor.retry();
    await _flush();
    expect(gateway.calls, ['request', 'request']);
    expect(monitor.error, isNull);
  });

  test('retries a failed request after its backoff expires', () async {
    var now = DateTime(2026, 1, 1);
    final gateway = _FakeLibrePodsGateway()
      ..requestResult = const HeartMonitorFailure(HeartMonitorError.unavailable);
    final monitor = LibrePodsMonitor(gateway, now: () => now);
    addTearDown(monitor.dispose);

    monitor.sync(true);
    await _flush();
    expect(gateway.calls, ['request']);
    expect(monitor.error, HeartMonitorError.unavailable);

    now = now.add(const Duration(seconds: 61));
    gateway.requestResult = const HeartMonitorSuccess(null);
    monitor.sync(true);
    await _flush();

    expect(gateway.calls, ['request', 'request']);
    expect(monitor.error, isNull);
    expect(monitor.isPolling, isTrue);
  });

  test('hides readings in background and reasserts the request on resume', () async {
    final gateway = _FakeLibrePodsGateway();
    final now = DateTime(2026, 1, 1);
    gateway.samples = [(time: now, bpm: 110)];
    final monitor = LibrePodsMonitor(gateway, now: () => now);
    addTearDown(monitor.dispose);

    monitor.sync(true);
    await _flush();
    expect(monitor.isPolling, isTrue);
    expect(monitor.bpm, 110);
    monitor.setForeground(false);
    expect(monitor.isPolling, isFalse);
    expect(monitor.bpm, isNull);
    monitor.setForeground(true);
    await _flush();
    expect(monitor.isPolling, isTrue);
    expect(gateway.calls, ['request', 'request']);
    expect(monitor.bpm, 110);
  });

  test('filters stale and invalid samples and clears denied or empty readings', () async {
    final now = DateTime(2026, 1, 1);
    final gateway = _FakeLibrePodsGateway()
      ..samples = [
        (time: now.subtract(const Duration(seconds: 16)), bpm: 180),
        (time: now.add(const Duration(seconds: 1)), bpm: 125),
        (time: now.subtract(const Duration(seconds: 1)), bpm: 250),
      ];
    final monitor = LibrePodsMonitor(gateway, now: () => now);
    addTearDown(monitor.dispose);

    monitor.sync(true);
    await _flush();
    expect(monitor.bpm, isNull);

    gateway.samples = [(time: now, bpm: 120)];
    monitor.setForeground(false);
    monitor.setForeground(true);
    await _flush();
    expect(monitor.bpm, 120);

    gateway.readingResult = const HeartMonitorFailure(HeartMonitorError.permissionDenied);
    monitor.setForeground(false);
    monitor.setForeground(true);
    await _flush();
    expect(monitor.bpm, isNull);
    expect(monitor.error, HeartMonitorError.permissionDenied);

    gateway.readingResult = const HeartMonitorSuccess(<TimedHeartReading>[]);
    monitor.setForeground(false);
    monitor.setForeground(true);
    await _flush();
    expect(monitor.bpm, isNull);
    monitor.sync(false);
    await _flush();
  });

  test('a lost connection clears the reading and can be retried', () async {
    final gateway = _FakeLibrePodsGateway();
    final now = DateTime(2026, 1, 1);
    gateway.samples = [(time: now, bpm: 115)];
    final monitor = LibrePodsMonitor(gateway, now: () => now);
    addTearDown(monitor.dispose);

    monitor.sync(true);
    await _flush();
    expect(monitor.bpm, 115);
    gateway.lost.add(null);
    expect(monitor.bpm, isNull);
    expect(monitor.error, HeartMonitorError.unavailable);
    monitor.retry();
    await _flush();
    expect(gateway.calls, ['request', 'request']);
    expect(monitor.bpm, 115);
  });

  test('a disconnect supersedes a pending successful request', () async {
    final gateway = _FakeLibrePodsGateway();
    final pending = Completer<HeartMonitorResult<void>>();
    gateway.pendingRequest = pending;
    final now = DateTime(2026, 1, 1);
    gateway.samples = [(time: now, bpm: 115)];
    final monitor = LibrePodsMonitor(gateway, now: () => now);
    addTearDown(monitor.dispose);

    monitor.sync(true);
    gateway.lost.add(null);
    pending.complete(const HeartMonitorSuccess(null));
    await _flush();
    expect(monitor.bpm, isNull);
    expect(monitor.error, HeartMonitorError.unavailable);
    gateway.pendingRequest = null;
    monitor.retry();
    await _flush();
    expect(gateway.calls, ['request', 'request']);
    expect(monitor.bpm, 115);
  });

  test('disposal releases an uncertain binding after disconnect', () async {
    final gateway = _FakeLibrePodsGateway();
    final monitor = LibrePodsMonitor(gateway);
    monitor.sync(true);
    await _flush();
    gateway.lost.add(null);
    monitor.dispose();
    await _flush();
    expect(gateway.calls, ['request', 'release']);
  });
}
