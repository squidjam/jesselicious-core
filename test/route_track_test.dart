import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/route_track.dart';
import 'package:jesselicious/models/workout.dart';

void main() {
  test('decodes the standard polyline and encodes the same coordinates', () {
    const encoded = r'_p~iF~ps|U_ulLnnqC_mqNvxq`@';
    final track = RouteTrack.fromJson({'p': encoded})!;
    expect(track.points, hasLength(3));
    expect(track.points[0].lat, closeTo(38.5, 0.000001));
    expect(track.points[0].lon, closeTo(-120.2, 0.000001));
    expect(track.points[2].lat, closeTo(43.252, 0.000001));
    expect(track.points[2].lon, closeTo(-126.453, 0.000001));
    expect(track.toJson()['p'], encoded);
  });

  test('session backup preserves route timing, elevation and splits', () {
    final track = RouteTrack(
      const [RoutePoint(51.5, -0.1, t: 0, ele: 15), RoutePoint(51.501, -0.102, t: 65, ele: 21)],
      climb: 6,
      kmSplits: [350],
      miSplits: [560],
    );
    final session = LoggedSession(DateTime(2026, 12, 19), 65, [], route: track);
    final restored = LoggedSession.fromJson(jsonDecode(jsonEncode(session.toJson())) as Map<String, dynamic>);
    final route = restored.route!;
    expect(route.points.map((p) => p.t), [0, 65]);
    expect(route.points.map((p) => p.ele), [15, 21]);
    expect(route.points.last.lon, closeTo(-0.102, 0.000001));
    expect(route.climb, 6);
    expect(route.kmSplits, [350]);
    expect(route.miSplits, [560]);
    expect(route.length, greaterThan(100));
  });

  test('invalid stored route data fails explicitly', () {
    expect(() => RouteTrack.fromJson({'p': '~'}), throwsFormatException);
    expect(() => RouteTrack.fromJson({'p': '_p~iF'}), throwsFormatException);
    expect(RouteTrack.fromJson(null), isNull);
  });

  test('sample metrics exclude distance between separate segments', () {
    final start = DateTime.utc(2026, 12, 19);
    final built = RouteTrack.fromSamples([
      RouteSample(51.5, 0.1, time: start, seg: 0),
      RouteSample(51.501, 0.1, time: start.add(const Duration(seconds: 60)), seg: 0),
      RouteSample(52.5, 0.1, time: start.add(const Duration(seconds: 120)), seg: 1),
      RouteSample(52.501, 0.1, time: start.add(const Duration(seconds: 180)), seg: 1),
    ])!;
    expect(built.meters, closeTo(222.4, 0.5));
    expect(built.movingSec, 120);
    expect(built.elapsedSec, 180);
    final restored = RouteTrack.fromJson(built.track.toJson())!;
    expect(restored.points.map((point) => point.seg), [0, 0, 1, 1]);
    expect(restored.length, closeTo(222.4, 0.5));
  });
}
