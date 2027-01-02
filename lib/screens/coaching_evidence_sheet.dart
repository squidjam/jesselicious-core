import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../services/coaching_evidence.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import '../widgets/ui_kit.dart';

void showCoachingEvidenceSheet(BuildContext context, String kind, {String? conclusion}) {
  showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CoachingEvidenceSheet(kind: kind, conclusion: conclusion),
  );
}

class _CoachingEvidenceSheet extends StatelessWidget {
  const _CoachingEvidenceSheet({required this.kind, this.conclusion});

  final String kind;
  final String? conclusion;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final evidence = coachingEvidenceFor(kind);
    return AppSheet(
      children: [
        SheetTitle(t.coachingEvidenceTitle, subtitle: t.coachingEvidenceSubtitle),
        const SizedBox(height: 18),
        if (conclusion != null) ...[
          SoftCard(
            radius: 18,
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(PhosphorIconsRegular.lightbulb, size: 19, color: gc.teal),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(conclusion!, style: AppTheme.f(13, color: gc.textSecondary, height: 1.4)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
        if (evidence.isEmpty)
          SoftCard(
            child: Text(
              t.coachingEvidenceUnavailable,
              style: AppTheme.f(13, color: gc.textSecondary, height: 1.4),
            ),
          )
        else
          for (final (index, item) in evidence.indexed) ...[
            if (index > 0) const SizedBox(height: 12),
            SoftCard(
              padding: const EdgeInsets.all(16),
              radius: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: AppTheme.f(14.5, weight: FontWeight.w700, color: gc.text, height: 1.35),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${item.authorBody} · ${item.published}',
                    style: AppTheme.f(12, color: gc.textSecondary),
                  ),
                  const SizedBox(height: 3),
                  Text(item.identifier, style: AppTheme.f(11.5, color: gc.textTertiary)),
                  const SizedBox(height: 12),
                  Text(
                    t.coachingEvidenceStrength(_strength(item.strength)),
                    style: AppTheme.f(11.5, weight: FontWeight.w700, color: gc.teal),
                  ),
                  const SizedBox(height: 4),
                  Text(item.takeaway, style: AppTheme.f(12.5, color: gc.text, height: 1.4)),
                  const SizedBox(height: 4),
                  Text(item.provenance, style: AppTheme.f(11.5, color: gc.textTertiary)),
                  const SizedBox(height: 3),
                  Text(
                    t.coachingEvidenceReviewed(
                      '${item.reviewedOn.year}-${item.reviewedOn.month.toString().padLeft(2, '0')}-${item.reviewedOn.day.toString().padLeft(2, '0')}',
                    ),
                    style: AppTheme.f(11.5, color: gc.textTertiary),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t.coachingEvidenceLimitations,
                    style: AppTheme.f(
                      10.5,
                      weight: FontWeight.w700,
                      color: gc.textTertiary,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(item.limitation, style: AppTheme.f(12, color: gc.textSecondary, height: 1.4)),
                  const SizedBox(height: 14),
                  GhostButton(
                    key: ValueKey('open-evidence-${item.id}'),
                    label: t.coachingEvidenceOpen,
                    icon: PhosphorIconsRegular.arrowUpRight,
                    onTap: () => _open(item.url),
                  ),
                ],
              ),
            ),
          ],
      ],
    );
  }

  String _strength(CoachingEvidenceStrength strength) => switch (strength) {
    CoachingEvidenceStrength.consensus => t.coachingEvidenceConsensus,
    CoachingEvidenceStrength.moderate => t.coachingEvidenceModerate,
    CoachingEvidenceStrength.limited => t.coachingEvidenceLimited,
  };

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
