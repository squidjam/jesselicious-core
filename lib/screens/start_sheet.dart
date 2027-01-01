import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../models/day_clock.dart' as day_clock;
import '../models/workout.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import '../widgets/check_in.dart';
import '../widgets/ui_kit.dart';

void showStartSheet(BuildContext context, {DateTime? day}) {
  showAppSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => StartSheet(day: day),
  );
}

class StartSheet extends StatelessWidget {
  const StartSheet({super.key, this.day});

  final DateTime? day;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final planned = fit.routinesOn(day ?? day_clock.todayDate()).where((r) => r.exerciseIds.isNotEmpty).toList();
    final others = [
      for (final group in fit.routineGroups) ...fit.routinesInGroup(group),
      ...fit.routinesInGroup(''),
    ].where((r) => !planned.contains(r) && r.exerciseIds.isNotEmpty).toList();
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.82),
      padding: sheetPad(context),
      decoration: sheetDecoration(gc),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const SizedBox(height: 16),
          Text(day == null ? t.startTitle : t.logTitle,
              style: AppTheme.f(21, weight: FontWeight.w700, color: gc.text)),
          const SizedBox(height: 4),
          Text(t.longDate(day ?? day_clock.todayDate()),
              style: AppTheme.f(12.5, weight: FontWeight.w500, color: gc.textSecondary)),
          if (day != null) ...[
            const SizedBox(height: 12),
            Text(t.logHint, style: AppTheme.f(12.5, weight: FontWeight.w500, color: gc.textTertiary)),
          ],
          const SizedBox(height: 18),
          Flexible(
            child: SheetScroll(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final r in planned) ...[
                    _plannedCard(context, gc, r),
                    const SizedBox(height: 10),
                  ],
                  if (others.isNotEmpty) ...[
                    _label(gc, t.yourRoutines),
                    for (final r in others) ...[
                      _routineRow(context, gc, r),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 6),
                  ],
                  if (planned.isNotEmpty || others.isNotEmpty) _label(gc, t.orStartFrom),
                  _option(context, gc, PhosphorIconsRegular.listPlus, t.pickExercisesOption,
                      () => fit.startPicking(on: day)),
                  const SizedBox(height: 8),
                  _option(context, gc, PhosphorIconsRegular.person, t.chooseFocusOption,
                      () => fit.startWorkout(null, day)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _detail(Routine r) {
    final ago = fit.daysSinceDone(r.id);
    return [t.exerciseCount(r.exerciseIds.length), if (ago != null) t.lastDoneAgo(ago)].join(' · ');
  }

  Widget _label(GymColors gc, String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(text.toUpperCase(),
            style: AppTheme.f(10.5, weight: FontWeight.w700, color: gc.textTertiary, letterSpacing: 1.4)),
      );

  Widget _plannedCard(BuildContext context, GymColors gc, Routine r) {
    return Pressable(
      scale: 0.98,
      onTap: () => _startRoutine(context, r),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: gc.magentaSoft,
          border: Border.all(color: gc.magenta.withValues(alpha: 0.4)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(day == null ? t.todaysRoutine : t.plannedRoutine,
                    style: AppTheme.f(10.5, weight: FontWeight.w700, color: gc.marigold, letterSpacing: 1.4)),
                const SizedBox(height: 6),
                Text(fit.routineTitle(r),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.f(18, weight: FontWeight.w700, color: gc.text)),
                const SizedBox(height: 2),
                Text(_detail(r),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.f(12.5, weight: FontWeight.w500, color: gc.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: gc.magenta, shape: BoxShape.circle),
            child: Icon(PhosphorIconsFill.play, size: 18, color: gc.onMagenta),
          ),
        ]),
      ),
    );
  }

  Widget _routineRow(BuildContext context, GymColors gc, Routine r) {
    return Pressable(
      scale: 0.98,
      onTap: () => _startRoutine(context, r),
      child: SoftCard(
        radius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.group.isEmpty ? fit.routineTitle(r) : '${r.group} · ${fit.routineTitle(r)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.f(14.5, weight: FontWeight.w600, color: gc.text)),
                const SizedBox(height: 2),
                Text(_detail(r),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.f(11.5, weight: FontWeight.w500, color: gc.textTertiary)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Icon(PhosphorIconsFill.play, size: 14, color: gc.textSecondary),
        ]),
      ),
    );
  }

  Widget _option(
      BuildContext context, GymColors gc, IconData icon, String label, VoidCallback action) {
    return Pressable(
      scale: 0.98,
      onTap: () => _go(context, action),
      child: SoftCard(
        radius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(children: [
          Icon(icon, size: 19, color: gc.textSecondary),
          const SizedBox(width: 13),
          Expanded(child: Text(label, style: AppTheme.f(14.5, weight: FontWeight.w600, color: gc.text))),
        ]),
      ),
    );
  }

  void _go(BuildContext context, VoidCallback action) {
    Navigator.of(context).pop();
    action();
  }

  Future<void> _startRoutine(BuildContext context, Routine routine) async {
    final advice = fit.readinessForRoutine(routine);
    if (day != null || !advice.needsReview) {
      fit.startRoutine(routine, on: day);
      if (context.mounted) Navigator.of(context).pop();
      return;
    }
    final conservative = await showAppSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheet) => _ReadinessDecision(
        routine: routine,
        staleExercises: advice.staleExercises,
        longestGapDays: advice.longestGapDays,
        sleep: advice.sleep,
        energy: advice.energy,
        healthSleepMinutes: advice.healthSleepMinutes,
      ),
    );
    if (conservative == null || !context.mounted) return;
    Navigator.of(context).pop();
    fit.startRoutine(routine, conservative: conservative);
  }
}

class _ReadinessDecision extends StatelessWidget {
  const _ReadinessDecision({
    required this.routine,
    required this.staleExercises,
    required this.longestGapDays,
    required this.sleep,
    required this.energy,
    required this.healthSleepMinutes,
  });

  final Routine routine;
  final int staleExercises;
  final int longestGapDays;
  final double? sleep;
  final double? energy;
  final double? healthSleepMinutes;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final reasons = <String>[
      if (staleExercises > 0) t.readinessExerciseGap(staleExercises, longestGapDays),
      if ((sleep ?? 5) <= 2.5) t.readinessLowSleep(checkInWord(sleep?.round() ?? 0)),
      if (healthSleepMinutes != null && healthSleepMinutes! < 360)
        t.readinessHealthSleep('${(healthSleepMinutes! / 60).toStringAsFixed(1)} h'),
      if ((energy ?? 5) <= 2.5) t.readinessLowEnergy(checkInWord(energy?.round() ?? 0)),
    ];
    return Container(
      padding: sheetPad(context),
      decoration: sheetDecoration(gc),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const SizedBox(height: 16),
          SheetTitle(t.readinessBeforeStartTitle, subtitle: fit.routineTitle(routine)),
          const SizedBox(height: 14),
          for (final reason in reasons) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(PhosphorIconsRegular.info, size: 17, color: gc.warn),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(reason,
                      style: AppTheme.f(12.5, color: gc.textSecondary, height: 1.4)),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          Text(t.readinessBeforeStartHint,
              style: AppTheme.f(12, color: gc.textTertiary, height: 1.4)),
          const SizedBox(height: 18),
          PrimaryButton(
            label: t.readinessStartPlanned,
            onTap: () => Navigator.of(context).pop(false),
          ),
          const SizedBox(height: 8),
          GhostButton(
            label: t.readinessStartConservative,
            icon: PhosphorIconsRegular.feather,
            onTap: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 8),
          GhostButton(
            label: t.cancel,
            icon: PhosphorIconsRegular.x,
            onTap: () => Navigator.of(context).pop(null),
          ),
        ],
      ),
    );
  }
}
