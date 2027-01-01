import 'package:flutter/material.dart';

import '../catalog/detailed_muscles.dart';
import '../l10n/l10n.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'glass.dart';
import 'ui_kit.dart';

class DetailedMuscleBreakdown extends StatelessWidget {
  const DetailedMuscleBreakdown({super.key, required this.week});

  final bool week;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final stats = fit.detailedMuscleStats(week: week);
    final labels = detailedCustomLabelNames(fit.detailedLabels);
    final top = _rows(
      stats,
      labels,
      false,
    ).where((row) => row.kind == 0).take(3).map((row) => row.label).toList();
    final total = stats.explicitlyTagged + stats.groupClassifiedOnly + stats.unclassified;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => _BreakdownSheet(week: week),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      t.detailSets,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.f(13.5, weight: FontWeight.w600, color: gc.text),
                    ),
                    Text(
                      total == 0 ? t.detailNoSets : (top.isEmpty ? t.detailNoAssigned : top.join(' · ')),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.f(11.5, weight: FontWeight.w500, color: gc.textTertiary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right, size: 16, color: gc.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _Row = ({String id, String label, int sets, int kind});

List<_Row> _rows(DetailedMuscleStats stats, Map<String, String> labels, bool zero) {
  final rows = <_Row>[
    for (final target in detailedMuscleTargets)
      if (zero || (stats.exact[target.id] ?? 0) > 0)
        (
          id: target.id,
          label: detailedTargetLabel(target.id, labels),
          sets: stats.exact[target.id] ?? 0,
          kind: target.id.startsWith('group:') ? 1 : 0,
        ),
    for (final entry in labels.entries)
      if (zero || (stats.exact[entry.key] ?? 0) > 0)
        (id: entry.key, label: entry.value, sets: stats.exact[entry.key] ?? 0, kind: 2),
  ];
  rows.sort((a, b) {
    final count = b.sets.compareTo(a.sets);
    return count != 0 ? count : a.label.toLowerCase().compareTo(b.label.toLowerCase());
  });
  return rows;
}

class _BreakdownSheet extends StatefulWidget {
  const _BreakdownSheet({required this.week});

  final bool week;

  @override
  State<_BreakdownSheet> createState() => _BreakdownSheetState();
}

class _BreakdownSheetState extends State<_BreakdownSheet> {
  bool _zero = false;

  Widget _group(GymColors gc, String title, List<_Row> rows, int top) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 22),
      SectionLabel(title),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(color: gc.bgRaised2, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.label,
                        style: AppTheme.f(
                          14,
                          weight: FontWeight.w600,
                          color: row.sets == 0 ? gc.textTertiary : gc.text,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 56,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: LinearProgressIndicator(
                          value: top == 0 ? 0 : row.sets / top,
                          minHeight: 5,
                          color: gc.teal,
                          backgroundColor: gc.bgRaised,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 34,
                      child: Text(
                        groupedInt(row.sets),
                        textAlign: TextAlign.end,
                        semanticsLabel: row.sets == 0 ? t.detailZero : null,
                        style: AppTheme.f(
                          14,
                          weight: FontWeight.w800,
                          color: row.sets == 0 ? gc.textTertiary : gc.text,
                        ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final stats = fit.detailedMuscleStats(week: widget.week);
    final total = stats.explicitlyTagged + stats.groupClassifiedOnly + stats.unclassified;
    final rows = _rows(stats, detailedCustomLabelNames(fit.detailedLabels), _zero);
    final top = rows.fold(0, (max, row) => row.sets > max ? row.sets : max);
    final sections = [
      (t.detailAnatomy, rows.where((row) => row.kind == 0).toList()),
      (t.detailGroups, rows.where((row) => row.kind == 1).toList()),
      (t.detailCustom, rows.where((row) => row.kind == 2).toList()),
    ];
    return AppSheet(
      children: [
        SheetTitle(t.detailSets, subtitle: widget.week ? t.thisWeek : t.detailLast30Days),
        if (total == 0)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 22),
            child: Text(t.detailNoSets, textAlign: TextAlign.center),
          )
        else ...[
          const SizedBox(height: 10),
          Text(
            stats.unclassified == 0
                ? t.detailExplain
                : '${t.detailExplain} ${t.detailUnclassifiedSets(stats.unclassified)}',
            textAlign: TextAlign.center,
            style: AppTheme.s(12.5, color: gc.textTertiary, height: 1.35),
          ),
          for (final (title, sectionRows) in sections)
            if (sectionRows.isNotEmpty) _group(gc, title, sectionRows, top),
          const SizedBox(height: 18),
          Center(
            child: Semantics(
              toggled: _zero,
              child: Pill(
                label: t.detailShowZero,
                bg: _zero ? gc.teal : gc.bgRaised2,
                fg: _zero ? gc.onTeal : gc.textSecondary,
                vPad: 9,
                onTap: () => setState(() => _zero = !_zero),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
