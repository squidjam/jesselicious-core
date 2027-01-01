import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../services/heart_monitor.dart';
import '../services/librepods_monitor.dart';

class NativeLibrePodsGateway implements LibrePodsGateway {
  NativeLibrePodsGateway() {
    _control.setMethodCallHandler((call) async {
      if (call.method == 'lost') _disconnected.add(null);
    });
  }
  static const _control = MethodChannel('jesselicious/librepods');
  static const _health = MethodChannel('jesselicious/health');
  final _disconnected = StreamController<void>.broadcast(sync: true);

  @override
  Stream<void> get disconnected => _disconnected.stream;

  Future<HeartMonitorResult<T>> _invoke<T>(Future<HeartMonitorResult<T>> Function() action) async {
    try {
      return await action();
    } on MissingPluginException catch (error) {
      debugPrint('LibrePods is unsupported: $error');
      return const HeartMonitorFailure(HeartMonitorError.unsupported);
    } on PlatformException catch (error) {
      debugPrint('LibrePods platform error: ${error.code}: ${error.message}');
      return const HeartMonitorFailure(HeartMonitorError.platform);
    }
  }

  @override
  Future<HeartMonitorResult<bool>> installed() => _invoke(() async {
    final version = await _control.invokeMethod<int>('version');
    if (version != 1) return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
    final value = await _control.invokeMethod<bool>('installed');
    return value == null
        ? const HeartMonitorFailure(HeartMonitorError.invalidResponse)
        : HeartMonitorSuccess(value);
  });

  Future<HeartMonitorResult<void>> _command(String method) => _invoke(() async {
    final result = await _control.invokeMethod<bool>(method);
    if (result == null) return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
    return result
        ? const HeartMonitorSuccess(null)
        : const HeartMonitorFailure(HeartMonitorError.unavailable);
  });

  @override
  Future<HeartMonitorResult<void>> request() => _command('request');

  @override
  Future<HeartMonitorResult<void>> release() => _command('release');

  @override
  Future<HeartMonitorResult<List<TimedHeartReading>>> readings(DateTime from, DateTime to) =>
      _invoke(() async {
        final rows = await _health.invokeListMethod<Object?>('readMetric', {
          'metric': 'workoutHr',
          'from': from.millisecondsSinceEpoch,
          'to': to.millisecondsSinceEpoch,
        });
        if (rows == null) return const HeartMonitorFailure(HeartMonitorError.unavailable);
        final result = <TimedHeartReading>[];
        for (final row in rows) {
          if (row is! List || row.length < 2 || row[0] is! num || row[1] is! num) {
            return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
          }
          final timestamp = row[0] as num;
          final bpm = row[1] as num;
          if (!timestamp.isFinite || timestamp.abs() > 8640000000000000 || !bpm.isFinite) {
            return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
          }
          result.add((time: DateTime.fromMillisecondsSinceEpoch(timestamp.round()), bpm: bpm.round()));
        }
        return HeartMonitorSuccess(result);
      });
}
