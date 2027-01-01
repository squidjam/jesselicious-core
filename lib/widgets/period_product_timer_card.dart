import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../services/period_product_timer.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'ui_kit.dart';

class PeriodProductTimerCard extends StatelessWidget {
  const PeriodProductTimerCard({
    super.key,
    required this.estimate,
    required this.remindersEnabled,
    required this.leadMinutes,
    required this.fallbackIntervalMinutes,
    required this.onRemindersChanged,
    required this.onLeadMinutesChanged,
    required this.onFallbackIntervalChanged,
  });

  final PeriodProductTimerEstimate estimate;
  final bool remindersEnabled;
  final int leadMinutes;
  final int? fallbackIntervalMinutes;
  final ValueChanged<bool> onRemindersChanged;
  final ValueChanged<int> onLeadMinutesChanged;
  final ValueChanged<int?> onFallbackIntervalChanged;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final status = switch (estimate.status) {
      PeriodProductTimerStatus.none => t.periodProductTimerNone,
      PeriodProductTimerStatus.active =>
        estimate.dueAt == null ? t.periodProductTimerNeedsReadings : t.periodProductTimerActive,
      PeriodProductTimerStatus.overdue => t.periodProductTimerOverdue,
      PeriodProductTimerStatus.stopped => t.periodProductTimerStopped,
    };
    final statusColor = estimate.status == PeriodProductTimerStatus.overdue ? gc.danger : gc.sage;

    return SoftCard(
      key: const ValueKey('period-product-timer-card'),
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.periodProductTimerTitle,
            style: AppTheme.f(15, weight: FontWeight.w700, color: gc.text),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                estimate.status == PeriodProductTimerStatus.overdue
                    ? PhosphorIconsRegular.warningCircle
                    : PhosphorIconsRegular.clock,
                size: 19,
                color: statusColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status,
                      style: AppTheme.f(13, weight: FontWeight.w700, color: statusColor),
                    ),
                    if (estimate.dueAt case final dueAt?) ...[
                      const SizedBox(height: 3),
                      Text(
                        t.periodProductTimerDueAt(
                          MaterialLocalizations.of(context).formatMediumDate(dueAt),
                          t.clockTime(dueAt),
                        ),
                        style: AppTheme.f(12, color: gc.textSecondary),
                      ),
                      if (estimate.source case final source?) ...[
                        const SizedBox(height: 2),
                        Text(
                          source == PeriodProductTimerSource.measured
                              ? t.periodProductTimerMeasured
                              : t.periodProductTimerFallback,
                          style: AppTheme.f(11.5, color: gc.textTertiary),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(t.periodProductTimerCaveat, style: AppTheme.f(11.5, color: gc.textTertiary, height: 1.35)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.periodProductReminderEnabled,
                      style: AppTheme.f(13, weight: FontWeight.w600, color: gc.text),
                    ),
                    Text(
                      t.periodProductReminderDescription,
                      style: AppTheme.f(11.5, color: gc.textSecondary, height: 1.3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch.adaptive(
                key: const ValueKey('period-product-reminder-switch'),
                value: remindersEnabled,
                onChanged: onRemindersChanged,
              ),
            ],
          ),
          const SizedBox(height: 10),
          InputDecorator(
            decoration: InputDecoration(labelText: t.periodProductReminderLeadTime),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                key: const ValueKey('period-product-reminder-lead'),
                value: leadMinutes,
                isExpanded: true,
                items: [15, 30, 60]
                    .map(
                      (minutes) =>
                          DropdownMenuItem(value: minutes, child: Text(t.periodProductMinutes(minutes))),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) onLeadMinutesChanged(value);
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          InputDecorator(
            decoration: InputDecoration(labelText: t.periodProductManualInterval),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int?>(
                key: const ValueKey('period-product-manual-interval'),
                value: fallbackIntervalMinutes,
                isExpanded: true,
                items: [
                  DropdownMenuItem<int?>(value: null, child: Text(t.periodProductManualIntervalUnset)),
                  for (final hours in [1, 2, 3, 4, 6, 8, 12])
                    DropdownMenuItem(value: hours * 60, child: Text(t.periodProductHours(hours))),
                ],
                onChanged: onFallbackIntervalChanged,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            t.periodProductManualIntervalHint,
            style: AppTheme.f(11.5, color: gc.textTertiary, height: 1.35),
          ),
        ],
      ),
    );
  }
}
