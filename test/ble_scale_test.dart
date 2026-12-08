import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/ble_scale.dart';

void main() {
  test('normalizes scanned drivers and diagnostic data', () {
    final device = BleScaleCandidate.from({
      'address': '00:11:22:33:44:55',
      'name': 'TY',
      'rssi': -46,
      'standard': false,
      'driver': 'silvergear-tuya',
      'connectable': true,
      'serviceUuids': ['0000fd50-0000-1000-8000-00805f9b34fb'],
      'manufacturerData': ['6:0109ab'],
      'serviceData': ['fd50:4d00'],
    });

    expect(device.name, 'TY');
    expect(device.driver, 'silvergear-tuya');
    expect(device.standard, isFalse);
    expect(device.connectable, isTrue);
    expect(device.services.single, endsWith('00805f9b34fb'));
    expect(device.manufacturerData.single, contains('0109ab'));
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
}
