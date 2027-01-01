import 'dart:async';

import 'package:flutter/foundation.dart';

typedef HeartMonitorDevice = ({String id, String name});

enum HeartMonitorError { unsupported, bluetoothOff, permissionDenied, unavailable, invalidResponse, platform }

sealed class HeartMonitorResult<T> {
  const HeartMonitorResult();
}

final class HeartMonitorSuccess<T> extends HeartMonitorResult<T> {
  const HeartMonitorSuccess(this.value);
  final T value;
}

final class HeartMonitorCancelled<T> extends HeartMonitorResult<T> {
  const HeartMonitorCancelled();
}

final class HeartMonitorFailure<T> extends HeartMonitorResult<T> {
  const HeartMonitorFailure(this.error);
  final HeartMonitorError error;
}

sealed class HeartMonitorEvent {
  const HeartMonitorEvent();
}

final class HeartMonitorReading extends HeartMonitorEvent {
  const HeartMonitorReading(this.bpm);
  final int bpm;
}

final class HeartMonitorLost extends HeartMonitorEvent {
  const HeartMonitorLost();
}

abstract interface class HeartMonitorGateway {
  Stream<HeartMonitorEvent> get events;
  Future<HeartMonitorResult<bool>> available();
  Future<HeartMonitorResult<HeartMonitorDevice>> pair();
  Future<HeartMonitorResult<void>> connect(String id);
  Future<HeartMonitorResult<void>> stop();
  Future<HeartMonitorResult<void>> forget(String id);
}

class HeartMonitorController extends ChangeNotifier {
  HeartMonitorController(this._gateway) {
    _subscription = _gateway.events.listen(_onEvent, onError: _onStreamError);
  }

  final HeartMonitorGateway _gateway;
  late final StreamSubscription<HeartMonitorEvent> _subscription;
  final List<int> _samples = [];
  Object? _owner;
  String? _desiredId;
  String? _activeId;
  bool _reconciling = false;
  bool _retryRequested = false;
  bool _disposed = false;

  bool available = false;
  int? bpm;
  HeartMonitorError? error;
  bool get canRetry => _desiredId != null && error != null;

  ({int avg, int max})? get stats {
    if (_samples.length < 3) return null;
    final sum = _samples.fold<int>(0, (a, b) => a + b);
    return (avg: (sum / _samples.length).round(), max: _samples.reduce((a, b) => a > b ? a : b));
  }

  Future<void> initialize() async {
    final result = await _gateway.available();
    if (_disposed) return;
    switch (result) {
      case HeartMonitorSuccess<bool>(:final value):
        available = value;
      case HeartMonitorFailure<bool>(:final error):
        this.error = error;
      case HeartMonitorCancelled<bool>():
        error = HeartMonitorError.platform;
    }
    notifyListeners();
  }

  Future<HeartMonitorResult<HeartMonitorDevice>> pair() => _gateway.pair();

  Future<HeartMonitorResult<void>> forget(String id) => _gateway.forget(id);

  void retry() {
    if (_desiredId == null || _disposed) return;
    error = null;
    _retryRequested = true;
    notifyListeners();
    _reconcile();
  }

  void sync({required Object? owner, required bool live, required String deviceId}) {
    if (_disposed) return;
    if (!identical(owner, _owner)) {
      _owner = owner;
      _samples.clear();
      bpm = null;
      notifyListeners();
    }
    final desired = owner != null && live && deviceId.isNotEmpty ? deviceId : null;
    if (desired == _desiredId) return;
    _desiredId = desired;
    if (desired == null) {
      bpm = null;
      notifyListeners();
    }
    _reconcile();
  }

  void _onEvent(HeartMonitorEvent event) {
    if (_disposed || _desiredId == null || _activeId != _desiredId) return;
    switch (event) {
      case HeartMonitorReading(:final bpm):
        if (bpm < 30 || bpm > 240) return;
        this.bpm = bpm;
        error = null;
        _samples.add(bpm);
      case HeartMonitorLost():
        bpm = null;
    }
    notifyListeners();
  }

  void _onStreamError(Object error, StackTrace stack) {
    debugPrint('Heart monitor event error: $error\n$stack');
    if (_disposed) return;
    this.error = HeartMonitorError.platform;
    bpm = null;
    notifyListeners();
  }

  void _reconcile() {
    if (_reconciling || _disposed) return;
    _reconciling = true;
    unawaited(_reconcileAsync());
  }

  Future<void> _reconcileAsync() async {
    try {
      while (!_disposed && (_activeId != _desiredId || _retryRequested)) {
        if (_activeId != null) {
          final result = await _gateway.stop();
          switch (result) {
            case HeartMonitorSuccess<void>():
              _activeId = null;
              _retryRequested = false;
            case HeartMonitorFailure<void>(:final error):
              _setError(error);
              return;
            case HeartMonitorCancelled<void>():
              _setError(HeartMonitorError.platform);
              return;
          }
          continue;
        }
        final id = _desiredId;
        if (id == null) {
          _retryRequested = false;
          break;
        }
        _retryRequested = false;
        final result = await _gateway.connect(id);
        switch (result) {
          case HeartMonitorSuccess<void>():
            _activeId = id;
            error = null;
            if (_disposed) {
              final stopped = await _gateway.stop();
              if (stopped case HeartMonitorFailure<void>(:final error)) {
                debugPrint('Heart monitor stop after disposal: ${error.name}');
              }
            }
          case HeartMonitorFailure<void>(:final error):
            _setError(error);
            if (_desiredId == id && !_retryRequested) return;
          case HeartMonitorCancelled<void>():
            _setError(HeartMonitorError.platform);
            if (_desiredId == id && !_retryRequested) return;
        }
      }
    } finally {
      _reconciling = false;
    }
  }

  void _setError(HeartMonitorError value) {
    debugPrint('Heart monitor: ${value.name}');
    if (_disposed) return;
    error = value;
    bpm = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    if (_activeId != null && !_reconciling) {
      unawaited(_gateway.stop().then((result) {
        if (result case HeartMonitorFailure<void>(:final error)) {
          debugPrint('Heart monitor stop after disposal: ${error.name}');
        }
      }));
    }
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
