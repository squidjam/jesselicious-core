import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../services/heart_rate_zones.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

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

class LiveHeartRateCard extends StatelessWidget {
  const LiveHeartRateCard({super.key, required this.bpm, required this.age});

  final int? bpm;
  final int age;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final maximum = estimatedMaximumHeartRate(age);
    final zones = heartRateZones(age);
    final current = bpm == null ? HeartRateZone.below : heartRateZoneFor(bpm!, age);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 13),
      decoration: BoxDecoration(
        color: gc.bgRaised,
        border: Border.all(color: gc.border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(PhosphorIconsFill.heartbeat, size: 15, color: gc.teal),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  t.heartRateWatchTitle,
                  style: AppTheme.f(11, weight: FontWeight.w800, color: gc.textTertiary, letterSpacing: 1),
                ),
              ),
              Text(
                bpm == null ? '—' : '$bpm',
                style: AppTheme.f(
                  24,
                  weight: FontWeight.w800,
                  color: bpm == null ? gc.textTertiary : gc.text,
                ),
              ),
              if (bpm != null) ...[
                const SizedBox(width: 3),
                Text(t.healthBpm, style: AppTheme.f(11, color: gc.textSecondary)),
              ],
            ],
          ),
          const SizedBox(height: 10),
          if (bpm == null)
            Text(
              t.heartRateWatchWaiting,
              style: AppTheme.f(12.5, weight: FontWeight.w600, color: gc.textSecondary),
            )
          else ...[
            Text(
              heartRateZoneText(bpm!, age),
              style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final band in zones) ...[
                  if (band.zone != zones.first.zone) const SizedBox(width: 4),
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 7,
                      decoration: BoxDecoration(
                        color: current == band.zone ? gc.teal : gc.text.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (maximum != null) ...[
            const SizedBox(height: 7),
            Text(
              t.heartRateAgeEstimate(age, maximum),
              style: AppTheme.f(10.5, color: gc.textTertiary, height: 1.3),
            ),
          ],
          const SizedBox(height: 3),
          Text(t.heartRateZoneDisclaimer, style: AppTheme.f(10.5, color: gc.textTertiary, height: 1.3)),
        ],
      ),
    );
  }
}
