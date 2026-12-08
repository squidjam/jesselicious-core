import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../models/weekly_debrief.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import '../widgets/ui_kit.dart';
import 'coaching_evidence_sheet.dart';
import 'routine_draft_sheet.dart';

void showWeeklyDebriefSheet(BuildContext context) {
  final parent = Navigator.of(context, rootNavigator: true).context;
  showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _WeeklyDebriefSheet(parent: parent),
  );
}

class _WeeklyDebriefSheet extends StatelessWidget {
  const _WeeklyDebriefSheet({required this.parent});

  final BuildContext parent;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final debrief = WeeklyDebrief.fromState(fit);
    return Container(
      padding: sheetPad(context),
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      decoration: sheetDecoration(gc),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            const SizedBox(height: 16),
            SheetTitle(
              'Weekly coaching debrief',
              subtitle: t.weekOfGoal(debrief.trainingDays, fit.weeklyTarget),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: _metric(gc, '${debrief.sessions}', t.allTimeSessions)),
                const SizedBox(width: 10),
                Expanded(child: _metric(gc, '${debrief.sets}', t.setsCaps)),
                const SizedBox(width: 10),
                Expanded(child: _metric(gc, '${debrief.goalPct}%', t.goal)),
              ],
            ),
            if (!debrief.hasData) ...[
              const SizedBox(height: 24),
              Text(
                t.noHistory,
                textAlign: TextAlign.center,
                style: AppTheme.f(14, weight: FontWeight.w600, color: gc.textSecondary),
              ),
              const SizedBox(height: 6),
              Text(
                t.weeklyDebriefEmpty,
                textAlign: TextAlign.center,
                style: AppTheme.f(12.5, color: gc.textTertiary, height: 1.4),
              ),
            ] else ...[
              const SizedBox(height: 20),
              Text(
                t.weeklyDebriefSignals,
                style: AppTheme.f(11, weight: FontWeight.w700, color: gc.textTertiary, letterSpacing: 1),
              ),
              const SizedBox(height: 10),
              if (debrief.insights.isEmpty)
                Text(t.weeklyDebriefNoSignals, style: AppTheme.f(13, color: gc.textSecondary, height: 1.4))
              else
                for (final insight in debrief.insights) ...[
                  _insight(context, gc, insight),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 8),
              GhostButton(
                key: const ValueKey('debrief-history'),
                label: t.historyTitle,
                icon: PhosphorIconsRegular.clockCounterClockwise,
                onTap: () {
                  Navigator.pop(context);
                  fit.goHistory();
                },
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                key: const ValueKey('debrief-draft'),
                label: t.weeklyDebriefDraft,
                onTap: () {
                  Navigator.pop(context);
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (parent.mounted) showRoutineDraftSheet(parent);
                  });
                },
              ),
              const SizedBox(height: 10),
              Text(
                t.weeklyDebriefDraftDisclaimer,
                textAlign: TextAlign.center,
                style: AppTheme.f(11.5, color: gc.textTertiary, height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _metric(GymColors gc, String value, String label) => SoftCard(
    radius: 18,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
    child: Column(
      children: [
        FittedBox(
          child: Text(
            value,
            style: AppTheme.d(24, weight: FontWeight.w800, color: gc.text),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.f(10.5, weight: FontWeight.w600, color: gc.textSecondary),
        ),
      ],
    ),
  );

  Widget _insight(
    BuildContext context,
    GymColors gc,
    ({String kind, String text, String? exerciseId}) insight,
  ) {
    return Semantics(
      button: insight.exerciseId != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: insight.exerciseId == null
            ? null
            : () {
                Navigator.pop(context);
                fit.openExercise(insight.exerciseId!);
              },
        child: SoftCard(
          radius: 16,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(PhosphorIconsRegular.lightbulb, size: 18, color: gc.lavender),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      insight.text,
                      style: AppTheme.f(13, weight: FontWeight.w600, color: gc.text, height: 1.4),
                    ),
                  ),
                  if (insight.exerciseId != null) ...[
                    const SizedBox(width: 8),
                    Icon(PhosphorIconsBold.caretRight, size: 12, color: gc.textTertiary),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  key: ValueKey('evidence-${insight.kind}'),
                  onPressed: () => showCoachingEvidenceSheet(context, insight.kind),
                  icon: const Icon(PhosphorIconsRegular.bookOpen, size: 14),
                  label: Text(t.coachingEvidenceTitle),
                  style: TextButton.styleFrom(
                    foregroundColor: gc.textTertiary,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
