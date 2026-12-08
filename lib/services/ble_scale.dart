import 'dart:async';

import 'package:flutter/services.dart';

import 'host.dart';

class BleScaleStatus {
  const BleScaleStatus({
    required this.supported,
    required this.enabled,
    required this.scanGranted,
    required this.connectGranted,
    required this.scanning,
  });

  const BleScaleStatus.unavailable()
    : supported = false,
      enabled = false,
      scanGranted = false,
      connectGranted = false,
      scanning = false;

  factory BleScaleStatus.from(Map<dynamic, dynamic> value) => BleScaleStatus(
    supported: value['supported'] == true,
    enabled: value['enabled'] == true,
    scanGranted: value['scanGranted'] == true,
    connectGranted: value['connectGranted'] == true,
    scanning: value['scanning'] == true,
  );

  final bool supported;
  final bool enabled;
  final bool scanGranted;
  final bool connectGranted;
  final bool scanning;
}

class BleScaleCandidate {
  const BleScaleCandidate({
    required this.address,
    required this.name,
    required this.rssi,
    required this.standard,
    required this.driver,
    required this.connectable,
    required this.services,
    this.manufacturerData = const [],
    this.serviceData = const [],
  });

  factory BleScaleCandidate.from(Map<dynamic, dynamic> value) => BleScaleCandidate(
    address: value['address'] as String? ?? '',
    name: (value['name'] as String?)?.trim().isNotEmpty == true
        ? (value['name'] as String).trim()
        : 'Bluetooth device',
    rssi: (value['rssi'] as num?)?.toInt() ?? -127,
    standard: value['standard'] == true,
    driver: value['driver'] as String? ?? 'unsupported',
    connectable: value['connectable'] == true,
    services: [for (final item in (value['serviceUuids'] as List?) ?? const []) '$item'],
    manufacturerData: [for (final item in (value['manufacturerData'] as List?) ?? const []) '$item'],
    serviceData: [for (final item in (value['serviceData'] as List?) ?? const []) '$item'],
  );

  final String address;
  final String name;
  final int rssi;
  final bool standard;
  final String driver;
  final bool connectable;
  final List<String> services;
  final List<String> manufacturerData;
  final List<String> serviceData;
}

class BleScaleMeasurement {
  const BleScaleMeasurement({
    required this.weightKg,
    required this.source,
    required this.at,
    required this.address,
  });

  factory BleScaleMeasurement.from(Map<dynamic, dynamic> value) => BleScaleMeasurement(
    weightKg: (value['weightKg'] as num).toDouble(),
    source: value['source'] as String? ?? 'unknown',
    at: DateTime.fromMillisecondsSinceEpoch(
      (value['at'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
    ),
    address: value['address'] as String? ?? '',
  );

  final double weightKg;
  final String source;
  final DateTime at;
  final String address;
}

class TuyaProvisioningStatus {
  const TuyaProvisioningStatus({required this.configured, required this.initialized, required this.signedIn});

  const TuyaProvisioningStatus.unavailable() : configured = false, initialized = false, signedIn = false;

  factory TuyaProvisioningStatus.from(Map<dynamic, dynamic> value) => TuyaProvisioningStatus(
    configured: value['configured'] == true,
    initialized: value['initialized'] == true,
    signedIn: value['signedIn'] == true,
  );

  final bool configured;
  final bool initialized;
  final bool signedIn;
}

class TuyaHome {
  const TuyaHome({required this.id, required this.name});

  factory TuyaHome.from(Map<dynamic, dynamic> value) =>
      TuyaHome(id: (value['id'] as num).toInt(), name: value['name'] as String? ?? 'Home');

  final int id;
  final String name;
}

class BleScaleService {
  BleScaleService._() {
    _channel.setMethodCallHandler(_onNative);
  }

  static final instance = BleScaleService._();
  static const _channel = MethodChannel('jesselicious/ble_scale');
  final _candidates = StreamController<BleScaleCandidate>.broadcast();
  final _measurements = StreamController<BleScaleMeasurement>.broadcast();
  final _states = StreamController<Map<String, dynamic>>.broadcast();

  Stream<BleScaleCandidate> get candidates => _candidates.stream;
  Stream<BleScaleMeasurement> get measurements => _measurements.stream;
  Stream<Map<String, dynamic>> get states => _states.stream;

  Future<BleScaleStatus> status() async {
    if (!onAndroid) return const BleScaleStatus.unavailable();
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>('status');
      return result == null ? const BleScaleStatus.unavailable() : BleScaleStatus.from(result);
    } on PlatformException {
      return const BleScaleStatus.unavailable();
    } on MissingPluginException {
      return const BleScaleStatus.unavailable();
    }
  }

  Future<bool> requestPermissions() async {
    if (!onAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('requestPermissions') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> startScan({bool diagnostics = false}) async {
    if (!onAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('startScan', {'diagnostics': diagnostics}) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> stopScan() async {
    if (!onAndroid) return;
    try {
      await _channel.invokeMethod<void>('stopScan');
    } on PlatformException {
      // The native bridge may already have stopped when Bluetooth was turned off.
    } on MissingPluginException {
      // Non-Android test hosts have no bridge.
    }
  }

  Future<String> connect(String address) async {
    if (!onAndroid || address.isEmpty) return 'failed';
    try {
      return await _channel.invokeMethod<String>('connect', {'address': address}) ?? 'failed';
    } on PlatformException {
      return 'failed';
    } on MissingPluginException {
      return 'failed';
    }
  }

  Future<bool> saveTuyaCredentials(
    String address, {
    required String deviceId,
    required String uuid,
    required String localKey,
    String secKey = '',
  }) async {
    if (!onAndroid || address.isEmpty) return false;
    try {
      return await _channel.invokeMethod<bool>('saveTuyaCredentials', {
            'address': address,
            'deviceId': deviceId,
            'uuid': uuid,
            'localKey': localKey,
            'secKey': secKey,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<TuyaProvisioningStatus> tuyaProvisioningStatus() async {
    if (!onAndroid) return const TuyaProvisioningStatus.unavailable();
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>('tuyaProvisioningStatus');
      return result == null
          ? const TuyaProvisioningStatus.unavailable()
          : TuyaProvisioningStatus.from(result);
    } on PlatformException {
      return const TuyaProvisioningStatus.unavailable();
    } on MissingPluginException {
      return const TuyaProvisioningStatus.unavailable();
    }
  }

  Future<bool> sendTuyaEmailCode({required String email, String countryCode = '34'}) async {
    try {
      return await _channel.invokeMethod<bool>('tuyaSendCode', {
            'email': email.trim(),
            'countryCode': countryCode.trim(),
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> loginTuyaWithEmail({
    required String email,
    required String password,
    String countryCode = '34',
  }) async {
    try {
      return await _channel.invokeMethod<bool>('tuyaLogin', {
            'email': email.trim(),
            'countryCode': countryCode.trim(),
            'password': password,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<List<TuyaHome>> tuyaHomes() async {
    try {
      final result = await _channel.invokeListMethod<Map<dynamic, dynamic>>('tuyaHomes');
      return [for (final value in result ?? const []) TuyaHome.from(value)];
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  Future<bool> createTuyaPairingAccount({String countryCode = '34'}) async {
    try {
      return await _channel.invokeMethod<bool>('tuyaCreatePairingAccount', {
            'countryCode': countryCode.trim(),
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> startTuyaPairing({required String address, required int homeId}) async {
    try {
      return await _channel.invokeMethod<bool>('tuyaStartPairing', {'address': address, 'homeId': homeId}) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> stopTuyaPairing() async {
    try {
      await _channel.invokeMethod<void>('tuyaStopPairing');
    } on PlatformException {
      // Stopping an already-finished pairing is harmless.
    } on MissingPluginException {
      // Non-Android test hosts have no bridge.
    }
  }

  Future<void> forgetTuyaCredentials(String address) async {
    if (!onAndroid || address.isEmpty) return;
    try {
      await _channel.invokeMethod<void>('forgetTuyaCredentials', {'address': address});
    } on PlatformException {
      // The selected device can still be used without deleting stale state.
    } on MissingPluginException {
      // Non-Android test hosts have no bridge.
    }
  }

  Future<void> disconnect() async {
    if (!onAndroid) return;
    try {
      await _channel.invokeMethod<void>('disconnect');
    } on PlatformException {
      // A disconnected GATT is already in the desired state.
    } on MissingPluginException {
      // Non-Android test hosts have no bridge.
    }
  }

  Future<void> _onNative(MethodCall call) async {
    final args = call.arguments is Map
        ? (call.arguments as Map).cast<dynamic, dynamic>()
        : const <dynamic, dynamic>{};
    switch (call.method) {
      case 'candidate':
        _candidates.add(BleScaleCandidate.from(args));
      case 'measurement':
        _measurements.add(BleScaleMeasurement.from(args));
      case 'status':
        _states.add({for (final entry in args.entries) '${entry.key}': entry.value});
      case 'error':
        _states.add({'state': 'error', 'message': '${args['message'] ?? ''}'});
    }
  }
}
