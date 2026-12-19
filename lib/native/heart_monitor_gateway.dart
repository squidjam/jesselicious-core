import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../services/heart_monitor.dart';

class NativeHeartMonitorGateway implements HeartMonitorGateway {
  NativeHeartMonitorGateway() : _watch = false, _channel = const MethodChannel('jesselicious/strap') {
    _channel.setMethodCallHandler(_onCall);
  }

  NativeHeartMonitorGateway.watch() : _watch = true, _channel = const MethodChannel('jesselicious/heart') {
    _channel.setMethodCallHandler(_onCall);
  }

  final bool _watch;
  final MethodChannel _channel;
  static const _protocolVersion = 1;
  final _events = StreamController<HeartMonitorEvent>.broadcast(sync: true);

  @override
  Stream<HeartMonitorEvent> get events => _events.stream;

  Future<void> _onCall(MethodCall call) async {
    switch (call.method) {
      case 'bpm':
        final value = call.arguments;
        if (value is num && value.isFinite) {
          _events.add(HeartMonitorReading(value.toInt()));
        } else {
          _events.addError(const FormatException('Invalid heart-monitor reading'));
        }
      case 'lost':
        _events.add(const HeartMonitorLost());
      case 'error':
        _events.addError(StateError('Heart monitor: ${call.arguments}'));
    }
  }

  Future<HeartMonitorResult<T>> _invoke<T>(Future<HeartMonitorResult<T>> Function() action) async {
    try {
      return await action();
    } on MissingPluginException catch (error) {
      debugPrint('Heart monitor is unsupported: $error');
      return const HeartMonitorFailure(HeartMonitorError.unsupported);
    } on PlatformException catch (error) {
      debugPrint('Heart monitor platform error: ${error.code}: ${error.message}');
      return const HeartMonitorFailure(HeartMonitorError.platform);
    }
  }

  @override
  Future<HeartMonitorResult<bool>> available() => _invoke(() async {
        final version = await _channel.invokeMethod<int>('version');
        if (version != _protocolVersion) {
          return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
        }
        final result = await _channel.invokeMethod<bool>(_watch ? 'available' : 'canPair');
        return result == null
            ? const HeartMonitorFailure(HeartMonitorError.invalidResponse)
            : HeartMonitorSuccess(result);
      });

  @override
  Future<HeartMonitorResult<HeartMonitorDevice>> pair() => _invoke(() async {
        if (_watch) return const HeartMonitorFailure(HeartMonitorError.unsupported);
        final granted = await _channel.invokeMethod<bool>('permission');
        if (granted == null) return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
        if (!granted) return const HeartMonitorFailure(HeartMonitorError.permissionDenied);
        final enabled = await _channel.invokeMethod<bool>('available');
        if (enabled == null) return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
        if (!enabled) return const HeartMonitorFailure(HeartMonitorError.bluetoothOff);
        final result = await _channel.invokeMethod<Object?>('pair');
        if (result == null) return const HeartMonitorCancelled();
        if (result is! Map || result['id'] is! String || (result['id'] as String).isEmpty) {
          return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
        }
        final name = result['name'];
        if (name != null && name is! String) {
          return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
        }
        return HeartMonitorSuccess((id: result['id'] as String, name: name as String? ?? ''));
      });

  @override
  Future<HeartMonitorResult<void>> connect(String id) => _invoke(() async {
        if (_watch) {
          final supported = await _channel.invokeMethod<bool>('available');
          if (supported == null) return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
          if (!supported) return const HeartMonitorFailure(HeartMonitorError.unavailable);
        }
        final granted = await _channel.invokeMethod<bool>(_watch ? 'permission' : 'granted');
        if (granted == null) return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
        if (!granted) return const HeartMonitorFailure(HeartMonitorError.permissionDenied);
        if (!_watch) {
          final enabled = await _channel.invokeMethod<bool>('available');
          if (enabled == null) return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
          if (!enabled) return const HeartMonitorFailure(HeartMonitorError.bluetoothOff);
        }
        final started = await _channel.invokeMethod<bool>('start', _watch ? null : id);
        if (started == null) return const HeartMonitorFailure(HeartMonitorError.invalidResponse);
        if (!started) return const HeartMonitorFailure(HeartMonitorError.unavailable);
        return const HeartMonitorSuccess(null);
      });

  @override
  Future<HeartMonitorResult<void>> stop() => _invoke(() async {
        await _channel.invokeMethod<void>('stop');
        return const HeartMonitorSuccess(null);
      });

  @override
  Future<HeartMonitorResult<void>> forget(String id) => _invoke(() async {
        if (_watch) return const HeartMonitorFailure(HeartMonitorError.unsupported);
        await _channel.invokeMethod<void>('forget', id);
        return const HeartMonitorSuccess(null);
      });
}
