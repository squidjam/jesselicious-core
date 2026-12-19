import '../l10n/l10n.dart';
import '../services/heart_rate_zones.dart';

String heartRateZoneName(HeartRateZone zone) => switch (zone) {
  HeartRateZone.recovery => t.heartRateZoneRecovery,
  HeartRateZone.easy => t.heartRateZoneEasy,
  HeartRateZone.aerobic => t.heartRateZoneAerobic,
  HeartRateZone.threshold => t.heartRateZoneThreshold,
  HeartRateZone.maximum => t.heartRateZoneMaximum,
  HeartRateZone.below => t.heartRateBelowZone,
};

String heartRateZoneText(int bpm, int age) {
  final band = heartRateBandFor(bpm, age);
  final zone = heartRateZoneFor(bpm, age);
  if (band == null) return heartRateZoneName(zone);
  final index =
      heartRateZones(age).indexWhere((candidate) => candidate.zone == band.zone) + 1;
  return t.heartRateZoneRange(index, heartRateZoneName(zone), band.low, band.high);
}
