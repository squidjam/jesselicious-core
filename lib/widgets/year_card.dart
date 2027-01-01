import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../screens/recap_screen.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'ui_kit.dart';

int? yearPillYear() {
  final now = seasonNow();
  final year = now.month == DateTime.december
      ? now.year
      : now.month == DateTime.january && now.day <= 6
      ? now.year - 1
      : null;
  if (year == null) return null;
  return fit.yearRecap(year).workouts > 0 ? year : null;
}

class YearPill extends StatelessWidget {
  const YearPill({super.key, required this.year});

  final int year;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return Semantics(
      button: true,
      label: t.yearCardTitle('$year'),
      excludeSemantics: true,
      child: Pressable(
        onTap: () => openRecap(context, year: year),
        scale: 0.94,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(color: gc.bgRaised, borderRadius: BorderRadius.circular(100)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(PhosphorIconsRegular.calendarBlank, size: 15, color: gc.text),
              const SizedBox(width: 6),
              Text(
                '$year',
                style: AppTheme.f(14, weight: FontWeight.w800, color: gc.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
