import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../l10n/l10n.dart';
import '../models/saved_route.dart';
import '../models/route_track.dart';
import '../models/workout.dart';
import '../services/route_import.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogs.dart';
import '../widgets/liquid_notch.dart';
import '../widgets/route_trace.dart';
import '../widgets/sheet_page.dart';
import '../widgets/ui_kit.dart';

class RoutesScreen extends StatelessWidget {
  const RoutesScreen({super.key});

  Future<void> _import(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['gpx', 'fit', 'zip'],
        allowMultiple: true,
        withData: true,
      );
      if (result == null || !context.mounted) return;
      final files = [
        for (final file in result.files)
          if (file.bytes != null) RouteImportFile(file.name, file.bytes!),
      ];
      final imported = parseRouteImportFiles(files);
      if (!context.mounted) return;
      if (imported.isEmpty) {
        showNotchToast(
          context,
          t.routesNoRouteFound,
          icon: PhosphorIconsRegular.mapPin,
          accent: context.gc.warn,
        );
        return;
      }
      final added = fit.addImportedRoutes(imported);
      showNotchToast(
        context,
        t.routesImported(added.length),
        icon: PhosphorIconsFill.mapPin,
        accent: context.gc.teal,
      );
    } on FormatException {
      if (!context.mounted) return;
      showNotchToast(
        context,
        t.routesImportFailed,
        icon: PhosphorIconsRegular.warningCircle,
        accent: context.gc.warn,
      );
    } catch (_) {
      if (!context.mounted) return;
      showNotchToast(
        context,
        t.routesImportFailed,
        icon: PhosphorIconsRegular.warningCircle,
        accent: context.gc.warn,
      );
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: fit,
    builder: (context, _) {
      final saved = fit.savedRoutes;
      final workouts = fit.routeSessions;
      return SheetPage(
        title: t.routesTitle,
        eyebrow: t.historyTitle,
        onBack: fit.popRoute,
        actions: [
          RoundAction(
            label: t.routesImport,
            onTap: () => _import(context),
            child: Icon(PhosphorIconsRegular.plus, size: 17, color: context.gc.text),
          ),
        ],
        children: [
          if (workouts.isNotEmpty) ...[
            _MonthSummary(sessions: workouts),
            const SizedBox(height: 12),
            if (_RouteBests.rows(workouts).isNotEmpty) ...[
              _sectionTitle(context.gc, t.recapBest),
              _RouteBests(sessions: workouts),
              const SizedBox(height: 12),
            ],
          ],
          if (saved.isEmpty && workouts.isEmpty)
            SoftCard(
              padding: const EdgeInsets.all(20),
              child: Text(
                t.routeLibraryEmpty,
                textAlign: TextAlign.center,
                style: AppTheme.f(14, weight: FontWeight.w600, color: context.gc.textSecondary, height: 1.4),
              ),
            ),
          if (saved.isNotEmpty) ...[
            _sectionTitle(context.gc, t.routesSaved),
            for (final route in saved) ...[_SavedRouteCard(route: route), const SizedBox(height: 12)],
          ],
          if (workouts.isNotEmpty) ...[
            _sectionTitle(context.gc, t.routesFromWorkouts),
            for (final session in workouts) ...[
              _WorkoutRouteCard(session: session),
              const SizedBox(height: 12),
            ],
          ],
        ],
      );
    },
  );

  Widget _sectionTitle(GymColors gc, String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      title,
      style: AppTheme.f(11, weight: FontWeight.w800, color: gc.textTertiary, letterSpacing: 1.2),
    ),
  );
}

class _MonthSummary extends StatelessWidget {
  const _MonthSummary({required this.sessions});

  final List<LoggedSession> sessions;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final month = [
      for (final session in sessions)
        if (session.dayKey.year == now.year && session.dayKey.month == now.month) session,
    ];
    final shown = month.isEmpty ? sessions : month;
    final ref = shown.first.dayKey;
    final distance = shown.fold<double>(0, (sum, session) => sum + session.route!.length / 1000);
    final seconds = shown.fold<int>(0, (sum, session) => sum + session.durationSec);
    final monthName = DateFormat.MMMM(Localizations.localeOf(context).toLanguageTag()).format(ref);
    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            monthName,
            style: AppTheme.f(13, weight: FontWeight.w700, color: context.gc.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _summaryCell(context, t.healthDistance, fit.distanceLabel(distance)),
              _summaryCell(context, t.timeCaps, durationLabel(seconds)),
              _summaryCell(context, t.routesTitle, '${shown.length}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCell(BuildContext context, String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.f(11.5, weight: FontWeight.w600, color: context.gc.textTertiary),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.f(18, weight: FontWeight.w800, color: context.gc.text),
        ),
      ],
    ),
  );
}

class _RouteBests extends StatelessWidget {
  const _RouteBests({required this.sessions});

  final List<LoggedSession> sessions;

  static List<(int, int, LoggedSession)> rows(List<LoggedSession> sessions) {
    final out = <(int, int, LoggedSession)>[];
    for (final km in const [1, 5, 10, 21]) {
      (int, LoggedSession)? best;
      for (final session in sessions) {
        final exercise = session.exercises.firstWhere(
          (item) => item.sets.any((set) => (set.km ?? 0) > 0),
          orElse: () => LoggedExercise('', '', '', const []),
        );
        final id = '${exercise.id} ${exercise.name}'.toLowerCase();
        if (id.contains('cycl') || id.contains('bike') || id.contains('ride')) continue;
        final candidate = _routeBestOver(session.route!.kmSplits, km);
        if (candidate != null && (best == null || candidate < best.$1)) {
          best = (candidate, session);
        }
      }
      if (best != null) out.add((km, best.$1, best.$2));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Column(
      children: [
        for (final (km, seconds, session) in rows(sessions))
          Pressable(
            onTap: () => fit.openWorkout(session),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$km km',
                          style: AppTheme.f(13.5, weight: FontWeight.w700, color: context.gc.text),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          t.longDate(session.dayKey),
                          style: AppTheme.f(11.5, weight: FontWeight.w500, color: context.gc.textTertiary),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    durationLabel(seconds),
                    style: AppTheme.f(14, weight: FontWeight.w800, color: context.gc.teal),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

int? _routeBestOver(List<int> splits, int distance) {
  if (distance <= 0 || splits.length < distance) return null;
  var running = splits.take(distance).fold<int>(0, (sum, value) => sum + value);
  var best = running;
  for (var index = distance; index < splits.length; index++) {
    running += splits[index] - splits[index - distance];
    if (running < best) best = running;
  }
  return best;
}

class _SavedRouteCard extends StatelessWidget {
  const _SavedRouteCard({required this.route});

  final SavedRoute route;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return Pressable(
      scale: 0.985,
      onTap: () => fit.openSavedRoute(route.id),
      child: SoftCard(
        padding: const EdgeInsets.all(14),
        borderColor: gc.teal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    route.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.f(16, weight: FontWeight.w800, color: gc.text),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  fit.distanceLabel(route.distanceMeters / 1000),
                  style: AppTheme.f(12.5, weight: FontWeight.w700, color: gc.teal),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                if (route.activityType.isNotEmpty) route.activityType,
                t.longDate(route.recordedAt),
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.f(12, weight: FontWeight.w600, color: gc.textSecondary),
            ),
            const SizedBox(height: 12),
            RouteTrace(track: route.track),
          ],
        ),
      ),
    );
  }
}

class _WorkoutRouteCard extends StatelessWidget {
  const _WorkoutRouteCard({required this.session});

  final LoggedSession session;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final track = session.route!;
    return Pressable(
      scale: 0.985,
      onTap: () => fit.openWorkout(session),
      child: SoftCard(
        padding: const EdgeInsets.all(14),
        borderColor: gc.lavender,
        child: Row(
          children: [
            Icon(PhosphorIconsRegular.mapPin, size: 20, color: gc.teal),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fit.sessionHeading(session),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.f(14, weight: FontWeight.w800, color: gc.text),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${t.longDate(session.dayKey)} · ${fit.distanceLabel(track.length / 1000)}',
                    style: AppTheme.f(12, weight: FontWeight.w600, color: gc.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(PhosphorIconsRegular.caretRight, size: 16, color: gc.textTertiary),
          ],
        ),
      ),
    );
  }
}

class RouteDetailScreen extends StatelessWidget {
  const RouteDetailScreen({super.key});

  Future<void> _rename(BuildContext context, SavedRoute route) async {
    final controller = TextEditingController(text: route.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.routesRename),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(t.save)),
        ],
      ),
    );
    controller.dispose();
    if (name != null) fit.renameSavedRoute(route.id, name);
  }

  Future<void> _delete(BuildContext context, SavedRoute route) async {
    final confirmed = await askConfirm(
      context,
      title: t.routesDeleteTitle,
      body: t.routesDeleteBody,
      confirmLabel: t.delete,
    );
    if (!confirmed || !context.mounted) return;
    fit.deleteSavedRoute(route.id);
    fit.popRoute();
  }

  Future<void> _attach(BuildContext context, SavedRoute route) async {
    final candidates = fit.routeAttachCandidates;
    if (candidates.isEmpty) {
      showNotchToast(
        context,
        t.routesNoDistanceWorkouts,
        icon: PhosphorIconsRegular.mapPin,
        accent: context.gc.warn,
      );
      return;
    }
    final session = await showModalBottomSheet<LoggedSession>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => AppSheet(
        maxHeight: 0.78,
        children: [
          Text(
            t.routesChooseWorkout,
            style: AppTheme.f(18, weight: FontWeight.w800, color: context.gc.text),
          ),
          const SizedBox(height: 12),
          for (final candidate in candidates) ...[
            Pressable(
              onTap: () => Navigator.pop(sheetContext, candidate),
              child: SoftCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fit.sessionHeading(candidate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.f(14, weight: FontWeight.w700, color: context.gc.text),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${t.longDate(candidate.dayKey)} · ${fit.distanceLabel(_sessionDistanceKm(candidate))}',
                            style: AppTheme.f(12, weight: FontWeight.w600, color: context.gc.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    if (candidate.route != null) ...[
                      const SizedBox(width: 8),
                      Icon(PhosphorIconsRegular.mapPin, size: 17, color: context.gc.teal),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
    if (session == null || !context.mounted) return;
    var replace = false;
    if (session.route != null) {
      replace = await askConfirm(
        context,
        title: t.routesReplaceTitle,
        body: t.routesReplaceBody,
        confirmLabel: t.routesAttachWorkout,
      );
    }
    if (!context.mounted || (session.route != null && !replace)) return;
    if (fit.attachRouteToSession(route, session, replace: replace)) {
      showNotchToast(context, t.routesAttached, icon: PhosphorIconsFill.mapPin, accent: context.gc.teal);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: fit,
    builder: (context, _) {
      final route = fit.savedRoute(fit.viewedSavedRouteId ?? '');
      if (route == null) return SheetPage(title: t.routesTitle, onBack: fit.popRoute);
      final gc = context.gc;
      return SheetPage(
        title: route.name,
        eyebrow: route.activityType.isEmpty ? t.routesTitle : route.activityType,
        onBack: fit.popRoute,
        actions: [
          RoundAction(
            label: t.routesAttachWorkout,
            onTap: () => _attach(context, route),
            child: Icon(PhosphorIconsRegular.link, size: 17, color: gc.text),
          ),
          RoundAction(
            label: t.routesRename,
            onTap: () => _rename(context, route),
            child: Icon(PhosphorIconsRegular.pencilSimple, size: 17, color: gc.text),
          ),
          RoundAction(
            label: t.delete,
            onTap: () => _delete(context, route),
            child: Icon(PhosphorIconsRegular.trash, size: 17, color: gc.text),
          ),
        ],
        children: [
          RouteTrace(track: route.track),
          if (route.track.climb > 0) ...[
            const SizedBox(height: 12),
            SoftCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _RouteDetailRow(label: t.healthElevation, value: '${route.track.climb} m'),
                  if (route.track.hasEle) ...[
                    const SizedBox(height: 12),
                    _ElevationProfile(track: route.track),
                  ],
                ],
              ),
            ),
          ],
          if (route.track.splitsFor(fit.distanceUnit == 'mi').length >= 2) ...[
            const SizedBox(height: 12),
            _RouteSplitsCard(track: route.track),
          ],
          const SizedBox(height: 12),
          SoftCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _RouteDetailRow(
                  label: t.healthDistance,
                  value: fit.distanceLabel(route.distanceMeters / 1000),
                ),
                if (route.durationSec > 0) ...[
                  const SizedBox(height: 10),
                  _RouteDetailRow(label: t.timeCaps, value: durationLabel(route.durationSec)),
                ],
                const SizedBox(height: 10),
                _RouteDetailRow(label: t.longDate(route.recordedAt), value: route.activityType),
              ],
            ),
          ),
        ],
      );
    },
  );

  double _sessionDistanceKm(LoggedSession session) =>
      session.exercises.expand((exercise) => exercise.sets).fold(0.0, (total, set) => total + (set.km ?? 0));
}

class _ElevationProfile extends StatelessWidget {
  const _ElevationProfile({required this.track});

  final RouteTrack track;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 70,
    width: double.infinity,
    child: CustomPaint(painter: _ElevationPainter(track, context.gc.teal)),
  );
}

class _ElevationPainter extends CustomPainter {
  const _ElevationPainter(this.track, this.color);

  final RouteTrack track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final elevations = [
      for (final point in track.points)
        if (point.ele != null) point.ele!,
    ];
    if (elevations.length < 2) return;
    final low = elevations.reduce(math.min);
    final high = elevations.reduce(math.max);
    final span = math.max(high - low, 12);
    final points = <Offset>[
      for (var i = 0; i < track.points.length; i++)
        if (track.points[i].ele != null)
          Offset(
            i / math.max(1, track.points.length - 1) * size.width,
            size.height - 8 - (track.points[i].ele! - low) / span * (size.height - 16),
          ),
    ];
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.10));
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ElevationPainter oldDelegate) =>
      oldDelegate.track != track || oldDelegate.color != color;
}

class _RouteSplitsCard extends StatelessWidget {
  const _RouteSplitsCard({required this.track});

  final RouteTrack track;

  @override
  Widget build(BuildContext context) {
    final miles = fit.distanceUnit == 'mi';
    final splits = track.splitsFor(miles);
    if (splits.length < 2) return const SizedBox.shrink();
    final fastest = splits.reduce(math.min);
    final unit = miles ? 'mi' : 'km';
    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, seconds) in splits.indexed) ...[
            if (index > 0) const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${index + 1} $unit',
                    style: AppTheme.f(12.5, weight: FontWeight.w700, color: context.gc.textSecondary),
                  ),
                ),
                Text(
                  durationLabel(seconds),
                  style: AppTheme.f(
                    13,
                    weight: FontWeight.w800,
                    color: seconds == fastest ? context.gc.teal : context.gc.text,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RouteDetailRow extends StatelessWidget {
  const _RouteDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: AppTheme.f(12.5, weight: FontWeight.w600, color: context.gc.textSecondary),
        ),
      ),
      const SizedBox(width: 12),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: AppTheme.f(13, weight: FontWeight.w800, color: context.gc.text),
        ),
      ),
    ],
  );
}
