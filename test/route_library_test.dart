import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/route_track.dart';
import 'package:jesselicious/models/saved_route.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/route_import.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const gpx = '''
<gpx version="1.1" creator="test">
  <trk><name>Test path</name><trkseg>
    <trkpt lat="40.0" lon="-3.0"><time>2026-12-30T10:00:00Z</time></trkpt>
    <trkpt lat="40.001" lon="-3.0"><time>2026-12-30T10:01:00Z</time></trkpt>
  </trkseg></trk>
</gpx>
''';

  test('imports a named GPX route with its activity and recorded date', () {
    final imported = parseRouteImportFiles([RouteImportFile('river-path.gpx', utf8.encode(gpx))]);

    expect(imported, hasLength(1));
    expect(imported.single.name, 'river-path');
    expect(imported.single.activityType, 'Outdoor Run');
    expect(imported.single.recordedAt, DateTime.utc(2026, 12, 30, 10, 1).toLocal());
    expect(imported.single.track.points, hasLength(2));
  });

  test('imports GPX routes contained in ZIP files', () {
    final bytes = utf8.encode(gpx);
    final archive = Archive()..addFile(ArchiveFile('river.gpx', bytes.length, bytes));
    final zip = ZipEncoder().encode(archive);
    final imported = parseRouteImportFiles([RouteImportFile('routes.zip', zip)]);

    expect(imported, hasLength(1));
    expect(imported.single.track.length, greaterThan(100));
  });

  test('saved route JSON preserves its name, type, time, and route track', () {
    final route = SavedRoute(
      id: 'route-1',
      name: 'Riverside loop',
      activityType: 'Outdoor Run',
      recordedAt: DateTime.utc(2026, 12, 30, 10),
      durationSec: 600,
      track: RouteTrack(const [RoutePoint(40, -3), RoutePoint(40.001, -3)]),
    );

    final restored = SavedRoute.fromJson(route.toJson());

    expect(restored.id, route.id);
    expect(restored.name, route.name);
    expect(restored.activityType, route.activityType);
    expect(restored.recordedAt, route.recordedAt);
    expect(restored.durationSec, route.durationSec);
    expect(restored.track.toJson(), route.track.toJson());
  });

  test('route library attaches only to logged-distance workouts and keeps attached copies on delete', () {
    final state = FitState();
    final imported = ImportedRoute(
      name: 'River path',
      activityType: 'Outdoor Run',
      recordedAt: DateTime(2026, 12, 30),
      durationSec: 600,
      track: RouteTrack(const [RoutePoint(40, -3), RoutePoint(40.001, -3)]),
    );
    final noDistance = LoggedSession(DateTime(2026, 12, 30), 600, [
      LoggedExercise('squat', 'Squat', 'Legs', [LoggedSet(8, 40)]),
    ]);
    final withDistance = LoggedSession(DateTime(2026, 12, 30), 600, [
      LoggedExercise('run', 'Outdoor Run', 'Legs', [LoggedSet(0, 0, km: 2)]),
    ]);
    state.sessions.addAll([noDistance, withDistance]);

    final saved = state.addImportedRoutes([imported]).single;

    expect(state.attachRouteToSession(saved, noDistance), isFalse);
    expect(noDistance.route, isNull);
    expect(state.attachRouteToSession(saved, withDistance), isTrue);
    expect(withDistance.route?.toJson(), imported.track.toJson());
    expect(state.toJson()['savedRoutes'], hasLength(1));
    expect(state.renameSavedRoute(saved.id, 'River loop'), isTrue);
    expect(state.savedRoute(saved.id)?.name, 'River loop');
    final replacementTrack = RouteTrack(const [RoutePoint(41, -3), RoutePoint(41.001, -3)]);
    final replacement = state.addImportedRoutes([
      ImportedRoute(
        name: 'Hill path',
        activityType: 'Outdoor Run',
        recordedAt: DateTime(2026, 12, 31),
        durationSec: 600,
        track: replacementTrack,
      ),
    ]).single;
    expect(state.attachRouteToSession(replacement, withDistance), isFalse);
    expect(state.attachRouteToSession(replacement, withDistance, replace: true), isTrue);
    expect(withDistance.route?.toJson(), replacementTrack.toJson());
    expect(state.deleteSavedRoute(replacement.id), isTrue);
    expect(withDistance.route?.toJson(), replacementTrack.toJson());
    expect(state.deleteSavedRoute(saved.id), isTrue);
    expect(state.savedRoutes, isEmpty);
  });

  test('resetting app data clears the saved route library and open route', () {
    final state = FitState();
    final saved = state.addImportedRoutes([
      ImportedRoute(
        name: 'River path',
        activityType: 'Outdoor Run',
        recordedAt: DateTime(2026, 12, 30),
        durationSec: 600,
        track: RouteTrack(const [RoutePoint(40, -3), RoutePoint(40.001, -3)]),
      ),
    ]).single;
    state.openSavedRoute(saved.id);

    state.resetAllData();

    expect(state.savedRoutes, isEmpty);
    expect(state.viewedSavedRouteId, isNull);
  });
}
