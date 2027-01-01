import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../models/day_clock.dart';
import '../models/measure.dart';
import '../services/health_metrics.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_background.dart';
import '../widgets/dialogs.dart';
import '../widgets/ui_kit.dart';
import 'measures_screen.dart' show showMeasureSheet;

enum BpLevel { normal, elevated, stage1, stage2, crisis }

BpLevel bpLevel(int systolic, int diastolic) {
  if (systolic > 180 || diastolic > 120) return BpLevel.crisis;
  if (systolic >= 140 || diastolic >= 90) return BpLevel.stage2;
  if (systolic >= 130 || diastolic >= 80) return BpLevel.stage1;
  if (systolic >= 120) return BpLevel.elevated;
  return BpLevel.normal;
}

class BpReading {
  const BpReading(this.at, this.systolic, this.diastolic, {this.pulse, this.note = '', this.own});

  final DateTime at;
  final int systolic;
  final int diastolic;
  final int? pulse;
  final String note;
  final BodyMeasure? own;

  bool get synced => own == null;
  BpLevel get level => bpLevel(systolic, diastolic);
}

List<BpReading> bpReadings() {
  final readings = <BpReading>[
    for (final measure in fit.measures)
      if (measure.key == 'bp' && measure.low != null)
        BpReading(
          measure.date,
          measure.value.round(),
          measure.low!.round(),
          pulse: measure.pulse,
          note: measure.note,
          own: measure,
        ),
  ];
  final synced = fit.healthByDay[HealthMetric.bloodPressure] ?? const {};
  for (final entry in synced.entries) {
    if (entry.value.length < 2) continue;
    final day = DateTime.tryParse(entry.key);
    if (day == null) continue;
    readings.add(
      BpReading(DateTime(day.year, day.month, day.day, 12), entry.value[0].round(), entry.value[1].round()),
    );
  }
  readings.sort((a, b) => a.at.compareTo(b.at));
  return readings;
}

String bpLevelName(BpLevel level) => switch (level) {
  BpLevel.normal => t.bpNormal,
  BpLevel.elevated => t.bpElevated,
  BpLevel.stage1 => t.bpStage1,
  BpLevel.stage2 => t.bpStage2,
  BpLevel.crisis => t.bpCrisis,
};

Color bpLevelColor(GymColors colors, BpLevel level) => switch (level) {
  BpLevel.normal => colors.teal,
  BpLevel.elevated => colors.textSecondary,
  BpLevel.stage1 || BpLevel.stage2 => colors.marigold,
  BpLevel.crisis => colors.danger,
};

Future<void> openPressureScreen(BuildContext context) {
  HapticFeedback.selectionClick();
  return Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PressureScreen()));
}

class PressureScreen extends StatefulWidget {
  const PressureScreen({super.key, this.now});

  final DateTime Function()? now;

  @override
  State<PressureScreen> createState() => _PressureScreenState();
}

class _PressureScreenState extends State<PressureScreen> {
  static const _ranges = [7, 30, 90, 0];
  int? _days;
  int? _touch;

  int _bestRange(List<BpReading> all, DateTime now) {
    for (final days in _ranges) {
      if (_range(all, days, now).length >= 3) return days;
    }
    return 0;
  }

  List<BpReading> _range(List<BpReading> all, int days, DateTime now) {
    if (days == 0) return all;
    final today = dayOf(now);
    final from = DateTime(today.year, today.month, today.day - days + 1);
    return [
      for (final reading in all)
        if (!reading.at.isBefore(from)) reading,
    ];
  }

  void _setRange(int days) {
    if (days == _days) return;
    HapticFeedback.selectionClick();
    setState(() {
      _days = days;
      _touch = null;
    });
  }

  void _setTouch(int? index) {
    if (index == _touch) return;
    if (index != null) HapticFeedback.selectionClick();
    setState(() => _touch = index);
  }

  String _dateLabel(DateTime date, {bool time = false}) {
    final now = widget.now?.call() ?? DateTime.now();
    final today = dayOf(now);
    final day = dayOf(date);
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final label = day == today
        ? t.noteToday
        : day == yesterday
        ? t.noteYesterday
        : date.year == now.year
        ? t.shortDate(date)
        : t.shortDateYear(date);
    return time ? '$label · ${t.clockTime(date)}' : label;
  }

  Future<void> _delete(BpReading reading) async {
    final own = reading.own;
    if (own == null) return;
    final confirmed = await askConfirm(
      context,
      title: t.bpDeleteTitle,
      body: '${reading.systolic}/${reading.diastolic} mmHg · ${t.shortDateYear(reading.at)}',
      confirmLabel: t.delete,
      danger: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _touch = null);
    fit.deleteMeasure(own);
  }

  Widget _focusCard(BpReading reading, GymColors colors) => SoftCard(
    radius: 22,
    padding: const EdgeInsets.all(18),
    child: Column(
      children: [
        Text(
          '${reading.systolic}/${reading.diastolic} mmHg',
          textAlign: TextAlign.center,
          style: AppTheme.f(30, weight: FontWeight.w800, color: colors.text),
        ),
        const SizedBox(height: 4),
        Text(
          bpLevelName(reading.level),
          textAlign: TextAlign.center,
          style: AppTheme.f(14, weight: FontWeight.w700, color: bpLevelColor(colors, reading.level)),
        ),
        const SizedBox(height: 8),
        Text(
          [
            _dateLabel(reading.at, time: !reading.synced),
            if (reading.pulse != null) '${reading.pulse} ${t.healthBpm}',
            if (reading.synced) health('Health Connect'),
          ].join(' · '),
          textAlign: TextAlign.center,
          style: AppTheme.s(12, color: colors.textSecondary),
        ),
        if (reading.note.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            reading.note,
            textAlign: TextAlign.center,
            style: AppTheme.s(12, color: colors.textTertiary),
          ),
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.gc;
    return AnimatedBuilder(
      animation: fit,
      builder: (context, _) {
        final all = bpReadings();
        final now = widget.now?.call() ?? DateTime.now();
        final days = _days ?? _bestRange(all, now);
        final readings = _range(all, days, now);
        final averageSystolic = readings.isEmpty
            ? 0
            : (readings.fold<int>(0, (sum, reading) => sum + reading.systolic) / readings.length).round();
        final averageDiastolic = readings.isEmpty
            ? 0
            : (readings.fold<int>(0, (sum, reading) => sum + reading.diastolic) / readings.length).round();
        final averageLevel = bpLevel(averageSystolic, averageDiastolic);
        final normal = readings.where((reading) => reading.level == BpLevel.normal).length;
        final touch = _touch == null || _touch! >= readings.length ? null : _touch;
        final focus = readings.isEmpty ? null : readings[touch ?? readings.length - 1];
        final low = readings.isEmpty ? null : readings.reduce((a, b) => a.systolic <= b.systolic ? a : b);
        final high = readings.isEmpty ? null : readings.reduce((a, b) => a.systolic >= b.systolic ? a : b);
        final pulses = readings
            .where((reading) => reading.pulse != null)
            .map((reading) => reading.pulse!)
            .toList();
        final synced = all.any((reading) => reading.synced);
        return Material(
          color: colors.bg,
          child: Stack(
            children: [
              Positioned.fill(
                child: AppBackground(pattern: fit.bgPattern, photo: fit.bgPhotoPath, dim: fit.bgDim),
              ),
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                      child: ScreenHeader(
                        title: t.healthBloodPressure,
                        subtitle: synced
                            ? '${t.bpReadings(all.length)} · ${health('Health Connect')}'
                            : t.bpReadings(all.length),
                        onBack: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                        children: [
                          if (readings.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 12),
                              child: Text(
                                t.bpEmpty,
                                textAlign: TextAlign.center,
                                style: AppTheme.f(
                                  14,
                                  weight: FontWeight.w500,
                                  color: colors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            )
                          else ...[
                            if (focus != null) ...[
                              _focusCard(focus, colors),
                              const SizedBox(height: 12),
                              _PressureChart(
                                key: const ValueKey('pressure-trend-chart'),
                                readings: readings,
                                selected: touch ?? readings.length - 1,
                                onTouch: _setTouch,
                                systolicColor: colors.marigold,
                                diastolicColor: colors.teal,
                                gridColor: colors.border,
                                labelColor: colors.textTertiary,
                              ),
                              const SizedBox(height: 16),
                            ],
                            SoftCard(
                              radius: 22,
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    '$averageSystolic/$averageDiastolic mmHg',
                                    textAlign: TextAlign.center,
                                    style: AppTheme.f(32, weight: FontWeight.w800, color: colors.text),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    bpLevelName(averageLevel),
                                    textAlign: TextAlign.center,
                                    style: AppTheme.f(
                                      14,
                                      weight: FontWeight.w700,
                                      color: bpLevelColor(colors, averageLevel),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    t.bpShare(normal, readings.length),
                                    textAlign: TextAlign.center,
                                    style: AppTheme.s(12.5, color: colors.textSecondary),
                                  ),
                                  if (low != null && high != null) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      '${t.healthLow}: ${low.systolic}/${low.diastolic} · ${t.healthHigh}: ${high.systolic}/${high.diastolic} mmHg',
                                      textAlign: TextAlign.center,
                                      style: AppTheme.s(12, color: colors.textSecondary),
                                    ),
                                  ],
                                  if (pulses.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      '${t.bpAvgPulse}: ${(pulses.reduce((a, b) => a + b) / pulses.length).round()} ${t.healthBpm}',
                                      textAlign: TextAlign.center,
                                      style: AppTheme.s(12, color: colors.textSecondary),
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Text(
                                    t.bpGuide,
                                    textAlign: TextAlign.center,
                                    style: AppTheme.s(11.5, color: colors.textTertiary, height: 1.35),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Center(
                              child: SegToggle([
                                SegOption(t.days7, days == 7, () => _setRange(7)),
                                SegOption(t.days30, days == 30, () => _setRange(30)),
                                SegOption(t.days90, days == 90, () => _setRange(90)),
                                SegOption(t.daysAll, days == 0, () => _setRange(0)),
                              ]),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              t.historyTitle.toUpperCase(),
                              style: AppTheme.f(
                                10.5,
                                weight: FontWeight.w700,
                                color: colors.textTertiary,
                                letterSpacing: 1.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (var index = readings.length - 1; index >= 0; index--)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _setTouch(index),
                                  child: SoftCard(
                                    radius: 16,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _dateLabel(readings[index].at, time: !readings[index].synced),
                                                style: AppTheme.s(12, color: colors.textSecondary),
                                              ),
                                              if (readings[index].pulse != null)
                                                Text(
                                                  '${readings[index].pulse} ${t.healthBpm}',
                                                  style: AppTheme.s(11, color: colors.textTertiary),
                                                ),
                                              if (readings[index].synced)
                                                Text(
                                                  health('Health Connect'),
                                                  style: AppTheme.s(11, color: colors.textTertiary),
                                                ),
                                              if (readings[index].note.isNotEmpty)
                                                Text(
                                                  readings[index].note,
                                                  style: AppTheme.s(11, color: colors.textTertiary),
                                                ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '${readings[index].systolic}/${readings[index].diastolic}',
                                              style: AppTheme.f(
                                                16,
                                                weight: FontWeight.w800,
                                                color: colors.text,
                                              ),
                                            ),
                                            Text(
                                              bpLevelName(readings[index].level),
                                              style: AppTheme.s(
                                                11,
                                                color: bpLevelColor(colors, readings[index].level),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (readings[index].own != null)
                                          IconButton(
                                            onPressed: () => _delete(readings[index]),
                                            icon: Icon(
                                              PhosphorIconsRegular.trash,
                                              size: 15,
                                              color: colors.textTertiary,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                          const SizedBox(height: 16),
                          GhostButton(
                            label: t.healthAddReading,
                            icon: PhosphorIconsBold.plus,
                            onTap: () => showMeasureSheet(context, 'bp'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PressureChart extends StatelessWidget {
  const _PressureChart({
    super.key,
    required this.readings,
    required this.selected,
    required this.onTouch,
    required this.systolicColor,
    required this.diastolicColor,
    required this.gridColor,
    required this.labelColor,
  });

  final List<BpReading> readings;
  final int selected;
  final ValueChanged<int> onTouch;
  final Color systolicColor;
  final Color diastolicColor;
  final Color gridColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 156,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            int nearest(double x) {
              if (readings.length < 2) return 0;
              final width = math.max(1.0, constraints.maxWidth - 36).toDouble();
              final fraction = ((x - 18) / width).clamp(0.0, 1.0);
              return (fraction * (readings.length - 1)).round().clamp(0, readings.length - 1);
            }

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => onTouch(nearest(details.localPosition.dx)),
              onHorizontalDragStart: (details) => onTouch(nearest(details.localPosition.dx)),
              onHorizontalDragUpdate: (details) => onTouch(nearest(details.localPosition.dx)),
              child: CustomPaint(
                size: Size.infinite,
                painter: _PressureChartPainter(
                  readings: readings,
                  selected: selected,
                  systolicColor: systolicColor,
                  diastolicColor: diastolicColor,
                  gridColor: gridColor,
                ),
              ),
            );
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(t.shortDateYear(readings.first.at), style: AppTheme.s(10.5, color: labelColor)),
            if (readings.length > 1)
              Text(t.shortDateYear(readings.last.at), style: AppTheme.s(10.5, color: labelColor)),
          ],
        ),
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _legend(t.bpHigh, systolicColor),
          const SizedBox(width: 18),
          _legend(t.bpLow, diastolicColor),
        ],
      ),
    ],
  );

  Widget _legend(String label, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 5),
      Text(label, style: AppTheme.s(11, color: labelColor)),
    ],
  );
}

class _PressureChartPainter extends CustomPainter {
  const _PressureChartPainter({
    required this.readings,
    required this.selected,
    required this.systolicColor,
    required this.diastolicColor,
    required this.gridColor,
  });

  final List<BpReading> readings;
  final int selected;
  final Color systolicColor;
  final Color diastolicColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (readings.isEmpty) return;
    const left = 18.0;
    const right = 18.0;
    const top = 14.0;
    final bottom = size.height - 14;
    final low = readings.fold<double>(
      double.infinity,
      (value, reading) => math.min(value, math.min(reading.systolic, reading.diastolic)).toDouble(),
    );
    final high = readings.fold<double>(
      double.negativeInfinity,
      (value, reading) => math.max(value, math.max(reading.systolic, reading.diastolic)).toDouble(),
    );
    final padding = math.max(4.0, (high - low) * 0.12).toDouble();
    final minValue = low - padding;
    final maxValue = high + padding;
    final range = math.max(1.0, maxValue - minValue).toDouble();
    final plotWidth = math.max(1.0, size.width - left - right).toDouble();
    final plotHeight = math.max(1.0, bottom - top).toDouble();
    double xAt(int index) =>
        readings.length == 1 ? size.width / 2 : left + plotWidth * index / (readings.length - 1);
    double yAt(double value) => bottom - (value - minValue) / range * plotHeight;

    final grid = Paint()
      ..color = gridColor.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (var row = 0; row < 3; row++) {
      final y = top + plotHeight * row / 2;
      for (var x = left; x < size.width - right; x += 8) {
        canvas.drawLine(Offset(x, y), Offset(math.min(x + 3, size.width - right).toDouble(), y), grid);
      }
    }

    void drawSeries(List<double> values, Color color) {
      final points = [for (var i = 0; i < values.length; i++) Offset(xAt(i), yAt(values[i]))];
      if (points.length < 2) return;
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      for (final point in points) {
        canvas.drawCircle(point, 2.5, Paint()..color = color);
      }
    }

    drawSeries([for (final reading in readings) reading.systolic.toDouble()], systolicColor);
    drawSeries([for (final reading in readings) reading.diastolic.toDouble()], diastolicColor);

    final index = selected.clamp(0, readings.length - 1);
    final x = xAt(index);
    canvas.drawLine(
      Offset(x, top),
      Offset(x, bottom),
      Paint()
        ..color = gridColor.withValues(alpha: 0.8)
        ..strokeWidth = 1.2,
    );
    for (final (value, color) in [
      (readings[index].systolic.toDouble(), systolicColor),
      (readings[index].diastolic.toDouble(), diastolicColor),
    ]) {
      final point = Offset(x, yAt(value));
      canvas.drawCircle(point, 6, Paint()..color = color.withValues(alpha: 0.25));
      canvas.drawCircle(point, 3.5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_PressureChartPainter old) =>
      old.readings != readings ||
      old.selected != selected ||
      old.systolicColor != systolicColor ||
      old.diastolicColor != diastolicColor ||
      old.gridColor != gridColor;
}
