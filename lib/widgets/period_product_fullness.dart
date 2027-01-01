import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/period.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class PeriodProductFullnessIllustration extends StatelessWidget {
  const PeriodProductFullnessIllustration({
    super.key,
    required this.product,
    required this.fullnessPercent,
    this.compact = false,
  });

  final PeriodProduct product;
  final int? fullnessPercent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final label = fullnessPercent == null ? t.periodNotRecorded : t.periodProductFullness(fullnessPercent!);
    return Semantics(
      label: label,
      image: true,
      child: ExcludeSemantics(
        child: SizedBox(
          width: compact ? 58 : 190,
          height: compact ? 58 : 164,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _PeriodProductPainter(
                product: product,
                fullness: (fullnessPercent ?? 0) / 100,
                recorded: fullnessPercent != null,
                body: gc.bgRaised2,
                bodyHighlight: gc.text.withValues(alpha: .10),
                outline: gc.border,
                fill: gc.lavender,
                fillHighlight: gc.magenta,
                text: gc.textSecondary,
              ),
              child: compact
                  ? null
                  : Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: gc.pageBg.withValues(alpha: .88),
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: gc.border),
                        ),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.f(11, weight: FontWeight.w700, color: gc.textSecondary),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class PeriodProductFullnessScale extends StatelessWidget {
  const PeriodProductFullnessScale({
    super.key,
    required this.product,
    required this.value,
    required this.onChanged,
  });

  final PeriodProduct product;
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return Row(
      children: [
        for (final percent in const [0, 25, 50, 75, 100])
          Expanded(
            child: Semantics(
              button: true,
              selected: value == percent,
              label: t.periodProductFullness(percent),
              child: Tooltip(
                message: t.periodProductFullness(percent),
                child: InkWell(
                  key: ValueKey('period-product-fullness-anchor-$percent'),
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onChanged(percent),
                  child: AnimatedContainer(
                    duration: Duration.zero,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.fromLTRB(3, 4, 3, 6),
                    decoration: BoxDecoration(
                      color: value == percent ? gc.lavenderSoft : gc.pageBg.withValues(alpha: .45),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: value == percent ? gc.lavender : gc.border,
                        width: value == percent ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        PeriodProductFullnessIllustration(
                          product: product,
                          fullnessPercent: percent,
                          compact: true,
                        ),
                        Text(
                          '$percent%',
                          style: AppTheme.f(
                            10,
                            weight: value == percent ? FontWeight.w700 : FontWeight.w600,
                            color: value == percent ? gc.lavender : gc.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PeriodProductPainter extends CustomPainter {
  const _PeriodProductPainter({
    required this.product,
    required this.fullness,
    required this.recorded,
    required this.body,
    required this.bodyHighlight,
    required this.outline,
    required this.fill,
    required this.fillHighlight,
    required this.text,
  });

  final PeriodProduct product;
  final double fullness;
  final bool recorded;
  final Color body;
  final Color bodyHighlight;
  final Color outline;
  final Color fill;
  final Color fillHighlight;
  final Color text;

  @override
  void paint(Canvas canvas, Size size) {
    const artSize = Size(200, 180);
    final scale = (size.width / artSize.width).compareTo(size.height / artSize.height) < 0
        ? size.width / artSize.width
        : size.height / artSize.height;
    canvas
      ..save()
      ..translate((size.width - artSize.width * scale) / 2, (size.height - artSize.height * scale) / 2)
      ..scale(scale);

    final shadowPaint = Paint()
      ..color = outline.withValues(alpha: .18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawOval(const Rect.fromLTWH(56, 154, 88, 12), shadowPaint);

    if (product == PeriodProduct.pad) _paintPad(canvas);
    if (product == PeriodProduct.tampon) _paintTampon(canvas);
    if (product == PeriodProduct.cup) _paintCup(canvas);
    if (product == PeriodProduct.disc) _paintDisc(canvas);
    if (product == PeriodProduct.other) _paintOther(canvas);

    canvas.restore();
  }

  Paint get _outlinePaint => Paint()
    ..color = outline
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..strokeJoin = StrokeJoin.round;

  Paint get _bodyPaint => Paint()
    ..shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [bodyHighlight, body, body],
      stops: const [0, .34, 1],
    ).createShader(const Rect.fromLTWH(35, 18, 130, 145));

  void _drawBody(Canvas canvas, Path bodyPath, {Path? detailPath}) {
    canvas.drawPath(bodyPath, _bodyPaint);
    _drawFullness(canvas, bodyPath);
    canvas.drawPath(bodyPath, _outlinePaint);
    if (detailPath != null) {
      canvas.drawPath(
        detailPath,
        Paint()
          ..color = text.withValues(alpha: .46)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    final highlight = Paint()
      ..color = fillHighlight.withValues(alpha: recorded ? .16 : .08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(72, 45)
        ..quadraticBezierTo(84, 29, 104, 31),
      highlight,
    );
  }

  void _drawFullness(Canvas canvas, Path clipPath) {
    if (!recorded || fullness <= 0) return;
    final bounds = clipPath.getBounds();
    final filledHeight = bounds.height * fullness.clamp(0.0, 1.0);
    final fillRect = Rect.fromLTWH(
      bounds.left - 2,
      bounds.bottom - filledHeight,
      bounds.width + 4,
      filledHeight + 2,
    );
    canvas
      ..save()
      ..clipPath(clipPath)
      ..drawRect(
        fillRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [fill.withValues(alpha: .35), fill.withValues(alpha: .84)],
          ).createShader(fillRect),
      )
      ..restore();
    canvas.drawCircle(
      Offset(bounds.center.dx, bounds.bottom - 5),
      2.5,
      Paint()..color = fillHighlight.withValues(alpha: .55),
    );
  }

  void _paintPad(Canvas canvas) {
    final wings = Path()
      ..moveTo(72, 64)
      ..quadraticBezierTo(44, 54, 37, 70)
      ..quadraticBezierTo(33, 89, 54, 101)
      ..lineTo(72, 100)
      ..close()
      ..moveTo(128, 64)
      ..quadraticBezierTo(156, 54, 163, 70)
      ..quadraticBezierTo(167, 89, 146, 101)
      ..lineTo(128, 100)
      ..close();
    canvas
      ..drawPath(wings, _bodyPaint)
      ..drawPath(wings, _outlinePaint);
    final outer = Path()
      ..moveTo(100, 18)
      ..cubicTo(70, 18, 62, 42, 65, 74)
      ..cubicTo(68, 105, 62, 139, 72, 155)
      ..quadraticBezierTo(100, 174, 128, 155)
      ..cubicTo(138, 139, 132, 105, 135, 74)
      ..cubicTo(138, 42, 130, 18, 100, 18)
      ..close();
    final inner = Path()
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(82, 42, 36, 101), const Radius.circular(18)));
    _drawBody(canvas, outer);
    canvas.drawPath(
      inner,
      Paint()
        ..color = outline.withValues(alpha: .55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _paintTampon(Canvas canvas) {
    final string = Path()
      ..moveTo(101, 143)
      ..cubicTo(98, 157, 112, 159, 111, 168);
    canvas.drawPath(
      string,
      Paint()
        ..color = text
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    final body = Path()
      ..moveTo(99, 21)
      ..cubicTo(79, 28, 76, 50, 78, 69)
      ..lineTo(77, 125)
      ..quadraticBezierTo(78, 148, 100, 148)
      ..quadraticBezierTo(122, 148, 123, 125)
      ..lineTo(122, 69)
      ..cubicTo(124, 50, 121, 28, 101, 21)
      ..quadraticBezierTo(100, 20, 99, 21)
      ..close();
    final groove = Path()
      ..moveTo(82, 116)
      ..lineTo(118, 116)
      ..moveTo(80, 125)
      ..lineTo(120, 125);
    _drawBody(canvas, body, detailPath: groove);
  }

  void _paintCup(Canvas canvas) {
    final stem = RRect.fromRectAndRadius(const Rect.fromLTWH(92, 137, 16, 24), const Radius.circular(8));
    canvas
      ..drawRRect(stem, _bodyPaint)
      ..drawRRect(stem, _outlinePaint);
    final body = Path()
      ..moveTo(52, 38)
      ..lineTo(65, 119)
      ..quadraticBezierTo(75, 143, 100, 143)
      ..quadraticBezierTo(125, 143, 135, 119)
      ..lineTo(148, 38)
      ..close();
    _drawBody(canvas, body);
    final rim = RRect.fromRectAndRadius(const Rect.fromLTWH(48, 30, 104, 19), const Radius.circular(10));
    canvas
      ..drawRRect(rim, _bodyPaint)
      ..drawRRect(rim, _outlinePaint);
    canvas.drawOval(
      const Rect.fromLTWH(59, 34, 82, 10),
      Paint()
        ..color = text.withValues(alpha: .38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _paintDisc(Canvas canvas) {
    final body = Path()
      ..moveTo(39, 77)
      ..cubicTo(51, 55, 82, 50, 100, 50)
      ..cubicTo(118, 50, 149, 55, 161, 77)
      ..cubicTo(153, 100, 123, 127, 100, 131)
      ..cubicTo(77, 127, 47, 100, 39, 77)
      ..close();
    final basin = Path()
      ..moveTo(54, 74)
      ..cubicTo(69, 61, 86, 59, 100, 59)
      ..cubicTo(114, 59, 131, 61, 146, 74)
      ..cubicTo(132, 89, 116, 104, 100, 106)
      ..cubicTo(84, 104, 68, 89, 54, 74)
      ..close();
    _drawBody(canvas, body);
    canvas
      ..drawPath(basin, Paint()..color = bodyHighlight)
      ..drawPath(basin, _outlinePaint);
    canvas.drawArc(
      const Rect.fromLTWH(38, 47, 124, 62),
      .03,
      3.08,
      false,
      Paint()
        ..color = fillHighlight.withValues(alpha: .22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  void _paintOther(Canvas canvas) {
    final body = Path()
      ..moveTo(63, 48)
      ..quadraticBezierTo(100, 24, 137, 48)
      ..lineTo(145, 136)
      ..quadraticBezierTo(100, 164, 55, 136)
      ..close();
    final detail = Path()
      ..moveTo(76, 63)
      ..lineTo(124, 63)
      ..moveTo(70, 116)
      ..lineTo(130, 116);
    _drawBody(canvas, body, detailPath: detail);
  }

  @override
  bool shouldRepaint(covariant _PeriodProductPainter oldDelegate) =>
      oldDelegate.product != product ||
      oldDelegate.fullness != fullness ||
      oldDelegate.recorded != recorded ||
      oldDelegate.body != body ||
      oldDelegate.outline != outline ||
      oldDelegate.fill != fill;
}
