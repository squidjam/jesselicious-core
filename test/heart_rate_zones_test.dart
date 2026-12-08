import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/heart_rate_zones.dart';

void main() {
  test('age zones use the documented Tanaka estimate without personal factors', () {
    expect(estimatedMaximumHeartRate(35), 184);
    expect(estimatedMaximumHeartRate(9), isNull);
    expect(estimatedMaximumHeartRate(91), isNull);
    expect(heartRateZones(35).map((band) => (band.low, band.high)), [
      (92, 109),
      (110, 128),
      (129, 146),
      (147, 165),
      (166, 184),
    ]);
  });

  test('heart rate selection handles below, within, and above estimated ranges', () {
    expect(heartRateZoneFor(80, 35), HeartRateZone.below);
    expect(heartRateZoneFor(120, 35), HeartRateZone.easy);
    expect(heartRateZoneFor(140, 35), HeartRateZone.aerobic);
    expect(heartRateZoneFor(190, 35), HeartRateZone.maximum);
    expect(heartRateBandFor(140, 35)?.zone, HeartRateZone.aerobic);
  });

  test('live sessions need enough valid samples before storing a summary', () {
    expect(summarizeHeartRateSamples([120, 130]), isNull);
    expect(summarizeHeartRateSamples([0, 120, 300, 150, 180]), (average: 150, maximum: 180));
  });
}
