import 'dart:async';

import 'package:flutter/foundation.dart';

import 'heart_monitor.dart';

typedef TimedHeartReading = ({DateTime time, int bpm});

abstract interface class LibrePodsGateway {
  Stream<void> get disconnected;
  Future<HeartMonitorResult<bool>> installed();
  Future<HeartMonitorResult<void>> request();
  Future<HeartMonitorResult<void>> release();
  Future<HeartMonitorResult<List<TimedHeartReading>>> readings(DateTime from, DateTime to);
}

class LibrePodsMonitor extends ChangeNotifier {
  LibrePodsMonitor(this._gateway, {DateTime Function()? now}) : _now = now ?? DateTime.now {
    _subscription = _gateway.disconnected.listen(
      (_) => _onDisconnected(),
      onError: (Object error, StackTrace stack) {
        debugPrint('LibrePods connection event error: $error\n$stack');
        _onDisconnected();
      },
    );
  }

  final LibrePodsGateway _gateway;
  final DateTime Function() _now;
  late final StreamSubscription<void> _subscription;
  bool? installed;
  HeartMonitorError? error;
  int? bpm;
  bool _desired = false;
  bool _held = false;
  bool _known = false;
  bool _foreground = true;
  bool _busy = false;
  bool _dirty = false;
  bool _disposed = false;
  bool _reading = false;
  int _generation = 0;
  int _connectionEpoch = 0;
  DateTime? _retryAt;
  Timer? _timer;
  Timer? _retryTimer;

  @visibleForTesting
  bool get isPolling => _timer != null;

  Future<void> initialize() async {
    final result = await _gateway.installed();
    if (_disposed) return;
    switch (result) {
      case HeartMonitorSuccess<bool>(:final value):
        installed = value;
      case HeartMonitorFailure<bool>(:final error):
        this.error = error;
      case HeartMonitorCancelled<bool>():
        error = HeartMonitorError.platform;
    }
    notifyListeners();
  }

  void sync(bool wanted) {
    if (_disposed) return;
    _desired = wanted;
    if (!wanted) {
      _retryTimer?.cancel();
      _retryTimer = null;
      _retryAt = null;
      _stopPolling();
    }
    _dirty = true;
    _reconcile();
  }

  void retry() {
    if (_disposed) return;
    _retryAt = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    error = null;
    _dirty = true;
    notifyListeners();
    unawaited(initialize());
    _reconcile();
  }

  void _onDisconnected() {
    if (_disposed || !_desired) return;
    _connectionEpoch++;
    _held = false;
    _known = false;
    _stopPolling();
    _setError(HeartMonitorError.unavailable);
    _scheduleRetry();
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    _retryTimer = null;
    if (!_desired) return;
    _retryAt = _now().add(const Duration(seconds: 60));
    _retryTimer = Timer(const Duration(seconds: 60), () {
      if (_disposed || !_desired) return;
      _retryAt = null;
      _dirty = true;
      _reconcile();
    });
  }

  void setForeground(bool foreground) {
    if (_disposed || _foreground == foreground) return;
    _foreground = foreground;
    if (!foreground) {
      _stopPolling();
    } else {
      if (_desired && _held) {
        _held = false;
        _known = false;
        _retryAt = null;
        _dirty = true;
        _reconcile();
      } else {
        _updatePolling();
      }
    }
  }

  void _reconcile() {
    if (_busy || _disposed) return;
    _busy = true;
    unawaited(_reconcileAsync());
  }

  Future<void> _reconcileAsync() async {
    try {
      while (_dirty && !_disposed) {
        _dirty = false;
        final desired = _desired;
        if (desired && !_held) {
          if (_retryAt case final retryAt? when _now().isBefore(retryAt)) break;
          final epoch = _connectionEpoch;
          final result = await _gateway.request();
          if (_disposed) {
            if (result is HeartMonitorSuccess<void>) await _releaseAfterDisposal();
            return;
          }
          switch (result) {
            case HeartMonitorSuccess<void>():
              if (epoch == _connectionEpoch) {
                _held = true;
                _known = true;
                _retryAt = null;
                error = null;
              }
            case HeartMonitorFailure<void>(:final error):
              _scheduleRetry();
              _setError(error);
            case HeartMonitorCancelled<void>():
              _scheduleRetry();
              _setError(HeartMonitorError.platform);
          }
        } else if (!desired && (_held || !_known)) {
          final result = await _gateway.release();
          if (_disposed) return;
          switch (result) {
            case HeartMonitorSuccess<void>():
              _held = false;
              _known = true;
              _retryAt = null;
              error = null;
            case HeartMonitorFailure<void>(:final error):
              _setError(error);
            case HeartMonitorCancelled<void>():
              _setError(HeartMonitorError.platform);
          }
        }
        if (_desired != desired) _dirty = true;
        _updatePolling();
        if (!_disposed) notifyListeners();
      }
    } finally {
      _busy = false;
    }
  }

  void _updatePolling() {
    if (!_desired || !_held || !_foreground || _disposed) {
      _stopPolling();
      return;
    }
    if (_timer != null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => unawaited(_poll()));
    unawaited(_poll());
  }

  void _stopPolling() {
    _timer?.cancel();
    _timer = null;
    _generation++;
    if (bpm != null) {
      bpm = null;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _poll() async {
    if (_reading) return;
    _reading = true;
    final generation = _generation;
    final now = _now();
    try {
      final result = await _gateway.readings(now.subtract(const Duration(seconds: 20)), now);
      if (_disposed || generation != _generation) return;
      switch (result) {
        case HeartMonitorSuccess<List<TimedHeartReading>>(:final value):
          TimedHeartReading? latest;
          for (final reading in value) {
            final age = now.difference(reading.time);
            if (age.isNegative ||
                age > const Duration(seconds: 15) ||
                reading.bpm < 30 ||
                reading.bpm > 240) {
              continue;
            }
            if (latest == null || reading.time.isAfter(latest.time)) latest = reading;
          }
          bpm = latest?.bpm;
          error = null;
          notifyListeners();
        case HeartMonitorFailure<List<TimedHeartReading>>(:final error):
          bpm = null;
          _setError(error);
        case HeartMonitorCancelled<List<TimedHeartReading>>():
          bpm = null;
          _setError(HeartMonitorError.platform);
      }
    } finally {
      _reading = false;
    }
  }

  void _setError(HeartMonitorError value) {
    if (error == value) return;
    debugPrint('LibrePods monitor: ${value.name}');
    if (_disposed) return;
    error = value;
    notifyListeners();
  }

  Future<void> _releaseAfterDisposal() async {
    final result = await _gateway.release();
    if (result case HeartMonitorFailure<void>(:final error)) {
      debugPrint('LibrePods release after disposal: ${error.name}');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _retryTimer?.cancel();
    unawaited(_subscription.cancel());
    _stopPolling();
    if ((_held || !_known) && !_busy) unawaited(_releaseAfterDisposal());
    super.dispose();
  }
}
