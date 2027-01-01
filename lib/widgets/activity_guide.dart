import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class ActivityGuide extends StatelessWidget {
  const ActivityGuide({super.key, required this.value, required this.onPick});

  final double value;
  final ValueChanged<double> onPick;

  @override
  Widget build(BuildContext context) {
    final suggested = fit.suggestedActivity;
    final gc = context.gc;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.activityGuidance(_activityKey(value).toLowerCase(), ltr(activityFactor(value))),
            style: AppTheme.s(12, color: gc.textTertiary, height: 1.4),
          ),
          if (suggested != null && suggested != value)
            TextButton(
              onPressed: () => onPick(suggested),
              child: Text(t.activityWorkoutSuggestion(t.activityName(_activityKey(suggested)))),
            ),
        ],
      ),
    );
  }
}

String _activityKey(double value) => switch (value) {
  1.2 => 'Sedentary',
  1.375 => 'Light',
  1.55 => 'Moderate',
  _ => 'Active',
};
