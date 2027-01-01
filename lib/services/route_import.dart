import '../models/route_track.dart';
import 'fit_file.dart';
import 'gpx_file.dart';
import 'workout_import.dart';

class RouteImportFile {
  const RouteImportFile(this.name, this.bytes);

  final String name;
  final List<int> bytes;
}

class ImportedRoute {
  const ImportedRoute({
    required this.name,
    required this.activityType,
    required this.recordedAt,
    required this.durationSec,
    required this.track,
  });

  final String name;
  final String activityType;
  final DateTime recordedAt;
  final int durationSec;
  final RouteTrack track;
}

List<ImportedRoute> parseRouteImportFiles(Iterable<RouteImportFile> files, {DateTime? now}) {
  final routes = <ImportedRoute>[];
  for (final file in files) {
    final name = _fileBaseName(file.name);
    final lower = file.name.toLowerCase();
    final List<ParsedSession> sessions;
    if (lower.endsWith('.gpx') || looksLikeGpx(file.bytes)) {
      sessions = parseGpxFiles([file.bytes], now: now).sessions;
    } else if (lower.endsWith('.fit') || looksLikeFit(file.bytes)) {
      sessions = parseFitFiles([file.bytes]).sessions;
    } else if (lower.endsWith('.zip') || _looksLikeZip(file.bytes)) {
      final contents = activityFilesFromZip(file.bytes);
      sessions = [
        ...parseFitFiles(contents.fits).sessions,
        ...parseGpxFiles(contents.gpx, now: now).sessions,
      ];
    } else {
      throw const FormatException('Select a GPX, FIT, or ZIP activity file');
    }

    final withRoutes = sessions.where((session) => session.route != null).toList();
    for (final (index, session) in withRoutes.indexed) {
      final sessionName = session.name?.trim();
      routes.add(
        ImportedRoute(
          name: sessionName != null && sessionName.isNotEmpty
              ? sessionName
              : withRoutes.length == 1
              ? name
              : '$name ${index + 1}',
          activityType: session.exercises.firstOrNull?.name ?? '',
          recordedAt: session.date,
          durationSec: session.durationSec,
          track: session.route!,
        ),
      );
    }
  }
  return routes;
}

String _fileBaseName(String name) {
  final file = name.split(RegExp(r'[/\\]')).last;
  final base = file.replaceFirst(RegExp(r'\.[^.]+$'), '').trim();
  return base.isEmpty ? 'Route' : base;
}

bool _looksLikeZip(List<int> bytes) =>
    bytes.length >= 4 && bytes[0] == 0x50 && bytes[1] == 0x4b && bytes[2] == 0x03 && bytes[3] == 0x04;
