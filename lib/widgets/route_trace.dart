import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/route_track.dart';
import '../theme/app_colors.dart';
import 'ui_kit.dart';

class RouteTrace extends StatelessWidget {
  const RouteTrace({super.key, required this.track, this.height = 190});

  final RouteTrack track;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.gc;
    return SoftCard(
      child: Semantics(
        label: t.healthDistance,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(painter: _RoutePainter(track, colors.teal)),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.track, this.color);

  final RouteTrack track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (track.points.length < 2) return;
    final latitude = track.points.map((p) => p.lat).reduce((a, b) => a + b) / track.points.length;
    final longitudeScale = math.cos(latitude * math.pi / 180).abs();
    final xs = [for (final p in track.points) p.lon * longitudeScale];
    final ys = [for (final p in track.points) -p.lat];
    final minX = xs.reduce(math.min), maxX = xs.reduce(math.max);
    final minY = ys.reduce(math.min), maxY = ys.reduce(math.max);
    const inset = 24.0;
    final width = math.max(1.0, size.width - 2 * inset);
    final height = math.max(1.0, size.height - 2 * inset);
    final scale = math.min(width / math.max(maxX - minX, 0.000001), height / math.max(maxY - minY, 0.000001));
    final left = (size.width - (maxX - minX) * scale) / 2;
    final top = (size.height - (maxY - minY) * scale) / 2;
    Offset offset(int i) => Offset(left + (xs[i] - minX) * scale, top + (ys[i] - minY) * scale);
    final path = Path()..moveTo(offset(0).dx, offset(0).dy);
    for (var i = 1; i < track.points.length; i++) {
      final point = offset(i);
      if (track.points[i].seg != track.points[i - 1].seg) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, stroke);
    canvas.drawCircle(offset(0), 5, stroke);
    canvas.drawCircle(offset(track.points.length - 1), 5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      oldDelegate.track != track || oldDelegate.color != color;
}
