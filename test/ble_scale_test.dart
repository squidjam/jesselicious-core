import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/ble_scale.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('status exposes saved devices even before a scan', () {
    final status = BleScaleStatus.from({
      'supported': true,
      'pairedAddresses': ['00:11:22:33:44:55'],
    });
    expect(status.hasPairedDevices, isTrue);
    expect(status.pairedAddresses, ['00:11:22:33:44:55']);
  });

  test('normalizes scanned drivers and diagnostic data', () {
    final device = BleScaleCandidate.from({
      'address': '00:11:22:33:44:55',
      'name': 'TY',
      'rssi': -46,
      'standard': false,
      'driver': 'silvergear-tuya',
      'connectable': true,
      'paired': true,
      'serviceUuids': ['0000fd50-0000-1000-8000-00805f9b34fb'],
      'manufacturerData': ['6:0109ab'],
      'serviceData': ['fd50:4d00'],
    });

    expect(device.name, 'TY');
    expect(device.driver, 'silvergear-tuya');
    expect(device.standard, isFalse);
    expect(device.connectable, isTrue);
    expect(device.paired, isTrue);
    expect(device.services.single, endsWith('00805f9b34fb'));
    expect(device.manufacturerData.single, contains('0109ab'));
  });

  test('saved devices stay above unpaired devices regardless of signal strength', () {
    BleScaleCandidate candidate(String address, int rssi, {bool paired = false, bool standard = false}) =>
        BleScaleCandidate(
          address: address,
          name: 'Scale',
          rssi: rssi,
          standard: standard,
          driver: 'silvergear-tuya',
          connectable: true,
          paired: paired,
          services: const [],
        );

    final devices = [
      candidate('B', -95, paired: true),
      candidate('C', -20, standard: true),
      candidate('A', -90, paired: true),
      candidate('D', -10),
    ]..sort(compareBleScaleCandidates);
    expect(devices.map((device) => device.address), ['A', 'B', 'C', 'D']);
    devices[0] = candidate('A', -100, paired: true);
    devices[1] = candidate('B', -10, paired: true);
    devices.sort(compareBleScaleCandidates);
    expect(devices.take(2).map((device) => device.address), ['A', 'B']);
  });

  test('measurement events carry validated native metadata', () {
    final measurement = BleScaleMeasurement.from({
      'weightKg': 89.6,
      'source': 'silvergear-tuya',
      'address': '00:11:22:33:44:55',
      'at': 1_700_000_000_000,
    });

    expect(measurement.weightKg, 89.6);
    expect(measurement.source, 'silvergear-tuya');
    expect(measurement.at.millisecondsSinceEpoch, 1_700_000_000_000);
  });

  test('pair rejection reaches the scale interface', () async {
    final service = BleScaleService.instance;
    final event = service.states.first;
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    await messenger.handlePlatformMessage(
      'jesselicious/ble_scale',
      const StandardMethodCodec().encodeMethodCall(const MethodCall('error', {
        'message': 'Pairing rejected',
        'pairingRejected': true,
      })),
      (_) {},
    );
    expect((await event)['pairingRejected'], isTrue);
  });
}
