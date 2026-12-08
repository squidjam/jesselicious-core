enum HeartRateZone { below, recovery, easy, aerobic, threshold, maximum }

class HeartRateZoneBand {
  const HeartRateZoneBand(this.zone, this.low, this.high);

  final HeartRateZone zone;
  final int low;
  final int high;
}

int? estimatedMaximumHeartRate(int age) {
  if (age < 10 || age > 90) return null;
  return (208 - 0.7 * age).round();
}

List<HeartRateZoneBand> heartRateZones(int age) {
  final maximum = estimatedMaximumHeartRate(age);
  if (maximum == null) return const [];
  return [
    HeartRateZoneBand(HeartRateZone.recovery, (maximum * 0.5).round(), (maximum * 0.6).round() - 1),
    HeartRateZoneBand(HeartRateZone.easy, (maximum * 0.6).round(), (maximum * 0.7).round() - 1),
    HeartRateZoneBand(HeartRateZone.aerobic, (maximum * 0.7).round(), (maximum * 0.8).round() - 1),
    HeartRateZoneBand(HeartRateZone.threshold, (maximum * 0.8).round(), (maximum * 0.9).round() - 1),
    HeartRateZoneBand(HeartRateZone.maximum, (maximum * 0.9).round(), maximum),
  ];
}

HeartRateZone heartRateZoneFor(int bpm, int age) {
  if (bpm <= 0) return HeartRateZone.below;
  for (final band in heartRateZones(age)) {
    if (bpm >= band.low && bpm <= band.high) return band.zone;
  }
  final maximum = estimatedMaximumHeartRate(age);
  if (maximum != null && bpm > maximum) return HeartRateZone.maximum;
  return HeartRateZone.below;
}

HeartRateZoneBand? heartRateBandFor(int bpm, int age) {
  final zone = heartRateZoneFor(bpm, age);
  return heartRateZones(age).where((band) => band.zone == zone).firstOrNull;
}

({int average, int maximum})? summarizeHeartRateSamples(Iterable<int> samples) {
  final valid = samples.where((bpm) => bpm > 30 && bpm < 240).toList();
  if (valid.length < 3) return null;
  return (
    average: (valid.reduce((a, b) => a + b) / valid.length).round(),
    maximum: valid.reduce((a, b) => a > b ? a : b),
  );
}
