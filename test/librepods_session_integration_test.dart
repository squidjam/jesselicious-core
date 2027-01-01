import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/heart_monitor.dart';
import 'package:jesselicious/services/librepods_monitor.dart';
import 'package:jesselicious/services/librepods_session_sync.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLibrePodsGateway implements LibrePodsGateway {
  final calls = <String>[];
  final _disconnected = StreamController<void>.broadcast(sync: true);

  @override
  Stream<void> get disconnected => _disconnected.stream;

  @override
  Future<HeartMonitorResult<bool>> installed() async => const HeartMonitorSuccess(true);

  @override
  Future<HeartMonitorResult<void>> request() async {
    calls.add('request');
    return const HeartMonitorSuccess(null);
  }

  @override
  Future<HeartMonitorResult<void>> release() async {
    calls.add('release');
    return const HeartMonitorSuccess(null);
  }

  @override
  Future<HeartMonitorResult<List<TimedHeartReading>>> readings(DateTime from, DateTime to) async =>
      const HeartMonitorSuccess([]);
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void _startSession() {
  fit.startWorkout();
  fit.toggleMuscle('chest');
  fit.trainContinue();
  for (final id in fit.sessionPicks.toList().skip(1)) {
    fit.togglePick(id);
  }
  fit.startSession();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
  });

  test('persisted preference and workout lifecycle gate native requests', () async {
    final gateway = _FakeLibrePodsGateway();
    final monitor = LibrePodsMonitor(gateway);
    addTearDown(() async {
      monitor.dispose();
      await gateway._disconnected.close();
    });

    expect(fit.librePodsHrm, isFalse);
    fit.librePodsHrm = true;
    fit.persistNow();
    fit.loadFromStore();
    expect(fit.librePodsHrm, isTrue);

    syncLibrePodsSession(monitor);
    await _flush();
    _startSession();
    syncLibrePodsSession(monitor);
    await _flush();
    expect(gateway.calls, ['release', 'request']);
    expect(monitor.isPolling, isTrue);

    fit.parkSession();
    syncLibrePodsSession(monitor);
    await _flush();
    expect(fit.route, 'home');
    expect(monitor.isPolling, isTrue, reason: 'parking the workout does not stop monitoring');
    fit.resumeSession();
    syncLibrePodsSession(monitor);
    await _flush();
    expect(monitor.isPolling, isTrue);
    expect(gateway.calls, ['release', 'request']);

    fit.toggleSessionPause();
    syncLibrePodsSession(monitor);
    await _flush();
    expect(monitor.isPolling, isFalse);
    fit.toggleSessionPause();
    syncLibrePodsSession(monitor);
    await _flush();
    expect(monitor.isPolling, isTrue);
    fit.finishSession();
    syncLibrePodsSession(monitor);
    await _flush();
    expect(monitor.isPolling, isFalse);

    expect(gateway.calls, ['release', 'request', 'release', 'request', 'release']);
  });

  test('disabled persisted preference never requests even during an active workout', () async {
    final gateway = _FakeLibrePodsGateway();
    final monitor = LibrePodsMonitor(gateway);
    addTearDown(() async {
      monitor.dispose();
      await gateway._disconnected.close();
    });

    fit.librePodsHrm = false;
    fit.persistNow();
    fit.loadFromStore();
    _startSession();
    syncLibrePodsSession(monitor);
    await _flush();

    expect(gateway.calls, ['release']);
  });
}
