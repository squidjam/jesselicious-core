import 'dart:async';

import '../l10n/l10n.dart';
import '../models/workout.dart';
import '../state/fit_state.dart';
import 'ble_scale.dart';

bool hasRecentScaleReading(Iterable<BodyweightEntry> entries, BleScaleMeasurement measurement) {
  return entries.any((entry) {
    final age = measurement.at.difference(entry.date).abs();
    return age <= const Duration(minutes: 2) &&
        (entry.kg * 10).round() == (measurement.weightKg * 10).round();
  });
}

void saveAutomaticScaleReading(BleScaleMeasurement measurement) {
  if (hasRecentScaleReading(fit.bodyweight, measurement)) return;
  fit.addBodyweight(measurement.weightKg);
  fit.persistNow();
}

class AutoScaleLogging {
  AutoScaleLogging(this._transport, this._save, {this.connectionTimeout = const Duration(seconds: 45)}) {
    _subscriptions = [
      _transport.candidates.listen(_onCandidate),
      _transport.measurements.listen(_onMeasurement),
      _transport.states.listen(_onState),
    ];
  }

  static final instance = AutoScaleLogging(BleScaleService.instance, saveAutomaticScaleReading);

  final BleScaleTransport _transport;
  final void Function(BleScaleMeasurement) _save;
  final Duration connectionTimeout;
  final _messages = StreamController<String>.broadcast();
  late final List<StreamSubscription<dynamic>> _subscriptions;
  final _lastRead = <String, DateTime>{};
  Timer? _retry;
  Timer? _connectionTimer;
  bool _foreground = false;
  bool _checking = false;
  Future<void> _stopping = Future<void>.value();
  int _manualSheets = 0;
  int _generation = 0;
  String? _connecting;
  String? _lastError;

  Stream<String> get messages => _messages.stream;
  bool get _enabled => _foreground && _manualSheets == 0;

  void setForeground(bool foreground) {
    if (_foreground == foreground) return;
    _foreground = foreground;
    _generation++;
    _retry?.cancel();
    _connectionTimer?.cancel();
    if (_enabled) {
      unawaited(_ensureScanning());
    } else {
      _connecting = null;
      unawaited(_queueStop());
    }
  }

  Future<void> beginManual() async {
    _manualSheets++;
    _generation++;
    _retry?.cancel();
    _connectionTimer?.cancel();
    _connecting = null;
    await _queueStop();
  }

  Future<void> endManual() async {
    if (_manualSheets == 0) return;
    if (_manualSheets == 1) await _queueStop();
    _manualSheets--;
    _generation++;
    if (_enabled) unawaited(_ensureScanning());
  }

  Future<void> _stop() async {
    await _transport.stopScan();
    await _transport.disconnect();
  }

  Future<void> _queueStop() {
    _stopping = _stopping.then((_) => _stop());
    return _stopping;
  }

  Future<void> _ensureScanning() async {
    if (!_enabled || _checking || _connecting != null) return;
    _checking = true;
    final generation = _generation;
    try {
      await _stopping;
      if (!_enabled || generation != _generation) return;
      final status = await _transport.status();
      if (!_enabled || generation != _generation || !status.hasPairedDevices) return;
      if (!status.supported) {
        _report(t.bleScaleUnavailable);
      } else if (!status.enabled) {
        _report(t.bleScaleBluetoothOff);
      } else if (!status.scanGranted || !status.connectGranted) {
        _report(t.bleScalePermissionRequired);
      } else if (!status.scanning) {
        final started = await _transport.startScan(automatic: true);
        if (!_enabled || generation != _generation) return;
        if (started) return;
        _report(t.bleScaleScanFailed);
      } else {
        return;
      }
      _scheduleRetry();
    } finally {
      _checking = false;
      if (_enabled && generation != _generation) unawaited(_ensureScanning());
    }
  }

  void _onCandidate(BleScaleCandidate candidate) {
    if (!_enabled ||
        _connecting != null ||
        (_retry?.isActive ?? false) ||
        !candidate.paired ||
        !candidate.connectable ||
        candidate.driver != 'silvergear-tuya') {
      return;
    }
    final last = _lastRead[candidate.address];
    if (last != null && DateTime.now().difference(last) < const Duration(minutes: 2)) return;
    _connecting = candidate.address;
    final generation = _generation;
    _connectionTimer = Timer(connectionTimeout, () {
      if (!_enabled || generation != _generation || _connecting != candidate.address) return;
      _connecting = null;
      _report(t.bleScaleAutoTimeout);
      unawaited(_queueStop());
      _scheduleRetry();
    });
    unawaited(_connect(candidate.address, generation));
  }

  Future<void> _connect(String address, int generation) async {
    final result = await _transport.connect(address);
    if (!_enabled || generation != _generation || _connecting != address) return;
    if (result != 'connecting') {
      _connectionTimer?.cancel();
      _connecting = null;
      _report(t.bleScaleConnectFailed);
      unawaited(_queueStop());
      _scheduleRetry();
    }
  }

  void _onMeasurement(BleScaleMeasurement measurement) {
    if (!_enabled || measurement.address != _connecting) return;
    _connectionTimer?.cancel();
    final sampleAt = measurement.sampleAt;
    if (!measurement.currentTimestamp ||
        sampleAt == null ||
        measurement.at.difference(sampleAt).abs() > const Duration(seconds: 30)) {
      _report(t.bleScaleAutoStaleReading);
    } else if (!measurement.weightKg.isFinite || measurement.weightKg < 5 || measurement.weightKg > 300) {
      _report(t.bleScaleConnectFailed);
    } else {
      try {
        _save(measurement);
        _lastRead[measurement.address] = DateTime.now();
        _lastError = null;
        _messages.add(t.bleScaleAutoReceived);
      } on Exception {
        _report(t.bleScaleAutoSaveFailed);
      }
    }
    _connecting = null;
    _scheduleRetry();
  }

  void _onState(Map<String, dynamic> state) {
    if (!_enabled) return;
    if (state['state'] == 'error') {
      _connectionTimer?.cancel();
      _connecting = null;
      _report(state['message']?.toString() ?? t.bleScaleConnectFailed);
      unawaited(_queueStop());
      _scheduleRetry();
    } else if (state['state'] == 'disconnected' && _connecting != null) {
      _connectionTimer?.cancel();
      _connecting = null;
      _report(t.bleScaleConnectFailed);
      _scheduleRetry();
    }
  }

  void _report(String message) {
    if (_lastError == message) return;
    _lastError = message;
    _messages.add(message);
  }

  void _scheduleRetry() {
    _retry?.cancel();
    _connectionTimer?.cancel();
    if (_enabled) _retry = Timer(const Duration(seconds: 15), _ensureScanning);
  }

  Future<void> dispose() async {
    _foreground = false;
    _generation++;
    _retry?.cancel();
    _connectionTimer?.cancel();
    await _queueStop();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _messages.close();
  }
}
