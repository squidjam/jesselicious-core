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
  List<TimedHeartReading> samples = [];
  Completer<HeartMonitorResult<void>>? pendingRequest;
  Completer<HeartMonitorResult<List<TimedHeartReading>>>? pendingRead;

  @override
  Future<HeartMonitorResult<bool>> installed() async => const HeartMonitorSuccess(true);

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
      pendingRead?.future ?? Future.value(HeartMonitorSuccess(samples));
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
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
    monitor.sync(true);
    await _flush();
    expect(gateway.calls, ['request']);
    gateway.requestResult = const HeartMonitorSuccess(null);
    monitor.retry();
    await _flush();
    expect(gateway.calls, ['request', 'request']);
    expect(monitor.error, isNull);
  });

  test('hides readings in background and reasserts the request on resume', () async {
    final gateway = _FakeLibrePodsGateway();
    final now = DateTime(2026, 1, 1);
    gateway.samples = [(time: now, bpm: 110)];
    final monitor = LibrePodsMonitor(gateway, now: () => now);
    addTearDown(monitor.dispose);

    monitor.sync(true);
    await _flush();
    expect(monitor.bpm, 110);
    monitor.setForeground(false);
    expect(monitor.bpm, isNull);
    monitor.setForeground(true);
    await _flush();
    expect(gateway.calls, ['request', 'request']);
    expect(monitor.bpm, 110);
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
