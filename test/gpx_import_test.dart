import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/gpx_file.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('namespaced GPX import retains route and cross-midnight workout day', () async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    final start = DateTime(2026, 12, 18, 23, 59);
    final end = start.add(const Duration(minutes: 2));
    final bytes = utf8.encode('''
      <gpx xmlns="http://www.topografix.com/GPX/1/1" xmlns:ext="urn:example">
        <trk><type>Walking</type><trkseg>
          <trkpt lat="51.5" lon="-0.1"><ele>10</ele><time>${start.toIso8601String()}</time><extensions><ext:hr>120</ext:hr></extensions></trkpt>
          <trkpt lat="51.502" lon="-0.1"><ele>20</ele><time>${end.toIso8601String()}</time><extensions><ext:hr>140</ext:hr></extensions></trkpt>
        </trkseg></trk>
      </gpx>
    ''');
    expect(looksLikeGpx(bytes), isTrue);
    final parsed = parseGpxFiles([bytes]);
    final session = parsed.sessions.single;
    expect(session.exercises.single.name, 'Walking');
    expect(session.hrAvg, 130);
    expect(session.route!.points.last.ele, 20);
    expect(fit.importParsedSessions(parsed.sessions), 1);
    fit.persistNow();
    fit.loadFromStore();
    expect(fit.sessions.single.day, start);
    expect(fit.sessions.single.route!.points, hasLength(2));
    expect(fit.importParsedSessions(parsed.sessions), 0);
  });

  test('invalid and unsafe XML are rejected', () {
    expect(() => parseGpxFiles([utf8.encode('<gpx><trk>')]), throwsFormatException);
    expect(() => parseGpxFiles([utf8.encode('<!DOCTYPE gpx><gpx/>')]), throwsFormatException);
    expect(
      () => parseGpxFiles([utf8.encode('<gpx><rte><rtept lat="x"/></rte></gpx>')]),
      throwsFormatException,
    );
  });

  test('GPX files in nested ZIP archives are extracted and bounded', () {
    final gpx = utf8.encode('<gpx><rte><rtept lat="51.5" lon="0.1"/><rtept lat="51.501" lon="0.1"/></rte></gpx>');
    final nested = ZipEncoder().encode(Archive()..addFile(ArchiveFile('walk.gpx', gpx.length, gpx)));
    final fit = <int>[0, 0, 0, 0, 0, 0, 0, 0, 0x2e, 0x46, 0x49, 0x54];
    final zip = ZipEncoder().encode(Archive()
      ..addFile(ArchiveFile('nested.zip', nested.length, nested))
      ..addFile(ArchiveFile('ride.fit', fit.length, fit)));
    final files = activityFilesFromZip(zip);
    expect(files.gpx, hasLength(1));
    expect(files.fits.single, fit);
    expect(parseGpxFiles(files.gpx).sessions, hasLength(1));
    expect(gpxFilesFromZip(zip), hasLength(1));
    expect(parseGpxFiles(gpxFilesFromZip(zip)).sessions, hasLength(1));
    expect(() => activityFilesFromZip([0x50, 0x4b, 0, 0]), throwsFormatException);
    final many = Archive();
    for (var i = 0; i < 1001; i++) {
      many.addFile(ArchiveFile('$i.txt', 0, <int>[]));
    }
    expect(() => activityFilesFromZip(ZipEncoder().encode(many)), throwsFormatException);
  });

  test('planned GPX routes use the injected fallback date', () {
    final now = DateTime(2026, 12, 30, 7);
    final bytes = utf8.encode('''
      <gpx><rte><name>Planned</name>
        <rtept lat="51.5" lon="-0.1"/><rtept lat="51.501" lon="-0.1"/>
      </rte></gpx>
    ''');

    final result = parseGpxFiles([bytes], now: now);

    expect(result.sessions, hasLength(1));
    expect(result.sessions.single.date, now);
  });

  test('parseGpx keeps the pinned text helper shape and fallback clock', () {
    final now = DateTime(2026, 12, 30, 7);
    const text = '<gpx><rte><rtept lat="51.5" lon="-0.1"/><rtept lat="51.501" lon="-0.1"/></rte></gpx>';

    final sessions = parseGpx(text, now: now);

    expect(sessions, hasLength(1));
    expect(sessions.single.date, now);
  });
}
