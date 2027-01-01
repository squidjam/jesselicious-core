import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/workout.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'glass.dart';
import 'ui_kit.dart';

void showWarmupRampSheet(BuildContext context) => showAppSheet<void>(
  context: context,
  backgroundColor: Colors.transparent,
  isScrollControlled: true,
  builder: (_) => const _WarmupRampSheet(),
);

class _WarmupRampSheet extends StatefulWidget {
  const _WarmupRampSheet();

  @override
  State<_WarmupRampSheet> createState() => _WarmupRampSheetState();
}

class _WarmupRampSheetState extends State<_WarmupRampSheet> {
  late List<(int, int)> _ramp = List<(int, int)>.of(fit.warmupRamp);

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return AppSheet(
      children: [
        const SheetTitle('Warm-up ramp'),
        const SizedBox(height: 8),
        Text(t.autoWarmupHint, style: AppTheme.f(12.5, color: gc.textSecondary, height: 1.35)),
        const SizedBox(height: 16),
        for (var index = 0; index < _ramp.length; index++) ...[_step(gc, index), const SizedBox(height: 8)],
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 8,
          children: [
            TextButton.icon(
              onPressed: () => setState(() => _ramp = appendWarmupRampStep(_ramp)),
              icon: const Icon(Icons.add),
              label: Text(t.addSet.replaceFirst(RegExp(r'^\+\s*'), '')),
            ),
            TextButton(onPressed: () => setState(() => _ramp = List.of(kWarmupRamp)), child: Text(t.reset)),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton(
            onPressed: () {
              fit.setWarmupRamp(_ramp);
              Navigator.of(context).pop();
            },
            child: Text(t.save),
          ),
        ),
      ],
    );
  }

  Widget _step(GymColors gc, int index) {
    final (percent, reps) = _ramp[index];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: gc.bgRaised2, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Step ${index + 1}',
                  style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text),
                ),
              ),
              Text(
                '$percent% × $reps',
                style: AppTheme.f(12, weight: FontWeight.w600, color: gc.textSecondary),
              ),
              if (_ramp.length > 1)
                IconButton(
                  tooltip: 'Remove step',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() => _ramp = removeWarmupRampStep(_ramp, index)),
                  icon: const Icon(Icons.close, size: 18),
                ),
            ],
          ),
          Slider(
            min: 20,
            max: 95,
            divisions: 15,
            value: percent.toDouble(),
            label: '$percent%',
            onChanged: (value) =>
                setState(() => _ramp = updateWarmupRampStep(_ramp, index, pct: value.round())),
          ),
          Row(
            children: [
              Text(t.repsCol, style: AppTheme.f(12, color: gc.textSecondary)),
              const Spacer(),
              IconButton(
                tooltip: t.decrease,
                visualDensity: VisualDensity.compact,
                onPressed: reps <= 1
                    ? null
                    : () => setState(() => _ramp = updateWarmupRampStep(_ramp, index, reps: reps - 1)),
                icon: const Icon(Icons.remove, size: 18),
              ),
              Text(
                '$reps',
                style: AppTheme.f(13, weight: FontWeight.w700, color: gc.text),
              ),
              IconButton(
                tooltip: t.increase,
                visualDensity: VisualDensity.compact,
                onPressed: reps >= 20
                    ? null
                    : () => setState(() => _ramp = updateWarmupRampStep(_ramp, index, reps: reps + 1)),
                icon: const Icon(Icons.add, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
