import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/fit_file.dart';
import 'package:jesselicious/services/gpx_file.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/workout_import.dart';
import 'package:jesselicious/models/route_track.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _epoch = 631065600;

class _Fit {
  final _body = BytesBuilder();
  final _locals = <int, List<(int, int, int)>>{};
  final _big = <int>{};

  void define(int local, int global, List<(int, int, int)> fields, {bool big = false}) {
    _locals[local] = fields;
    if (big) _big.add(local);
    final b = ByteData(5);
    b.setUint8(0, 0);
    b.setUint8(1, big ? 1 : 0);
    b.setUint16(2, global, big ? Endian.big : Endian.little);
    b.setUint8(4, fields.length);
    _body.addByte(0x40 | local);
    _body.add(b.buffer.asUint8List());
    for (final (num, size, base) in fields) {
      _body.add([num, size, base]);
    }
  }

  void data(int local, List<Object> values) {
    final fields = _locals[local]!;
    final endian = _big.contains(local) ? Endian.big : Endian.little;
    _body.addByte(local);
    for (final (i, (_, size, _)) in fields.indexed) {
      final v = values[i];
      if (v is String) {
        final out = Uint8List(size)..setAll(0, v.codeUnits.take(size - 1));
        _body.add(out);
        continue;
      }
      final b = ByteData(size);
      switch (size) {
        case 1:
          b.setUint8(0, v as int);
        case 2:
          b.setUint16(0, v as int, endian);
        case 4:
          b.setUint32(0, v as int, endian);
      }
      _body.add(b.buffer.asUint8List());
    }
  }

  Uint8List bytes() {
    final body = _body.toBytes();
    final head = ByteData(14);
    head.setUint8(0, 14);
    head.setUint8(1, 0x20);
    head.setUint16(2, 2100, Endian.little);
    head.setUint32(4, body.length, Endian.little);
    head.buffer.asUint8List().setAll(8, '.FIT'.codeUnits);
    return Uint8List.fromList([...head.buffer.asUint8List(), ...body, 0, 0]);
  }
}

int _at(DateTime d) => d.millisecondsSinceEpoch ~/ 1000 - _epoch;

Uint8List _strength(DateTime start) {
  final f = _Fit();
  final t = _at(start);
  f.define(0, 0, [(0, 1, 0x00), (4, 4, 0x86)]);
  f.data(0, [4, t]);
  f.define(1, 264, [(254, 2, 0x84), (0, 2, 0x84), (1, 2, 0x84), (2, 16, 0x07)]);
  f.data(1, [0, 28, 2, 'My squat']);
  f.define(2, 225, [
    (254, 4, 0x86),
    (0, 4, 0x86),
    (3, 2, 0x84),
    (4, 2, 0x84),
    (5, 1, 0x02),
    (6, 4, 0x86),
    (7, 2, 0x84),
    (8, 2, 0x84),
  ], big: true);
  f.data(2, [t + 60, 40000, 8, 960, 1, t + 20, 0, 1]);
  f.data(2, [t + 150, 90000, 0xFFFF, 0xFFFF, 0, t + 60, 0xFFFF, 0xFFFF]);
  f.data(2, [t + 200, 40000, 6, 1040, 1, t + 160, 0, 1]);
  f.data(2, [t + 300, 45000, 0xFFFF, 0xFFFF, 1, t + 255, 19, 0xFFFF]);
  f.data(2, [t + 400, 30000, 5, 1600, 1, t + 370, 28, 2]);
  f.data(2, [t + 500, 30000, 10, 0xFFFF, 1, t + 470, 0xFFFE, 0xFFFF]);
  f.define(3, 18, [(2, 4, 0x86), (7, 4, 0x86), (8, 4, 0x86), (5, 1, 0x00), (6, 1, 0x00)]);
  f.data(3, [t, 3000000, 2700000, 10, 20]);
  return f.bytes();
}

Uint8List _run(DateTime start) {
  final f = _Fit();
  f.define(0, 0, [(0, 1, 0x00)]);
  f.data(0, [4]);
  f.define(1, 18, [(2, 4, 0x86), (7, 4, 0x86), (8, 4, 0x86), (5, 1, 0x00), (6, 1, 0x00), (9, 4, 0x86)]);
  f.data(1, [_at(start), 1900000, 1800000, 1, 0, 500000]);
  return f.bytes();
}

const _semi = 2147483648 / 180;

List<(double, double, double)> _loop(int n) => [
  for (var i = 0; i < n; i++)
    (
      41.3870 + 0.0080 * math.sin(i / n * 2 * math.pi),
      2.1700 + 0.0105 * (1 - math.cos(i / n * 2 * math.pi)),
      20 + 18 * math.sin(i / n * math.pi),
    ),
];

Uint8List _gpsRun(DateTime start) {
  final f = _Fit();
  final t = _at(start);
  f.define(0, 0, [(0, 1, 0x00)]);
  f.data(0, [4]);
  f.define(1, 20, [(253, 4, 0x86), (0, 4, 0x85), (1, 4, 0x85), (2, 2, 0x84), (3, 1, 0x02)]);
  final pts = _loop(400);
  for (final (i, (lat, lon, ele)) in pts.indexed) {
    f.data(1, [
      t + i * 5,
      (lat * _semi).round(),
      (lon * _semi).round(),
      ((ele + 500) * 5).round(),
      140 + i % 20,
    ]);
  }
  f.define(2, 18, [
    (2, 4, 0x86),
    (7, 4, 0x86),
    (8, 4, 0x86),
    (5, 1, 0x00),
    (6, 1, 0x00),
    (9, 4, 0x86),
    (16, 1, 0x02),
    (17, 1, 0x02),
    (22, 2, 0x84),
  ]);
  f.data(2, [t, 2000000, 1995000, 1, 0, 520000, 151, 178, 37]);
  return f.bytes();
}

String _gpx(DateTime start, {String type = 'running'}) {
  final pts = _loop(600);
  final b = StringBuffer(
    '<?xml version="1.0" encoding="UTF-8"?>\n<gpx version="1.1" creator="OpenTracks" '
    'xmlns="http://www.topografix.com/GPX/1/1" xmlns:gpxtpx="http://www.garmin.com/xmlschemas/TrackPointExtension/v2">'
    '<trk><name>Morning</name><type>$type</type>',
  );
  var clock = start.toUtc();
  for (final seg in [pts.sublist(0, 300), pts.sublist(300)]) {
    b.write('<trkseg>');
    for (final (lat, lon, ele) in seg) {
      b.write(
        '<trkpt lat="$lat" lon="$lon"><ele>${ele.toStringAsFixed(1)}</ele>'
        '<time>${clock.toIso8601String()}</time><extensions><gpxtpx:TrackPointExtension>'
        '<gpxtpx:hr>150</gpxtpx:hr></gpxtpx:TrackPointExtension></extensions></trkpt>',
      );
      clock = clock.add(const Duration(seconds: 3));
    }
    b.write('</trkseg>');
    clock = clock.add(const Duration(minutes: 4));
  }
  b.write('</trk></gpx>');
  return b.toString();
}

String _activityGpx(DateTime start, double km, int seconds, {String? type}) {
  final end = start.add(Duration(seconds: seconds));
  final lat = 41.0 + km / 111.2;
  return '<gpx><trk>${type == null ? '' : '<type>$type</type>'}<trkseg>'
      '<trkpt lat="41.0" lon="2.0"><time>${start.toIso8601String()}</time></trkpt>'
      '<trkpt lat="$lat" lon="2.0"><time>${end.toIso8601String()}</time></trkpt>'
      '</trkseg></trk></gpx>';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('garmin', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
      fit.setUnits('kg');
    });

    tearDown(() {
      if (fit.session != null) fit.saveAndExit();
    });

    final day = DateTime(2026, 11, 20, 18, 30);

    test('a strength activity becomes a session with its sets', () {
      final bytes = _strength(day);
      expect(looksLikeFit(bytes), isTrue);
      final result = parseFitFiles([bytes], unknownName: 'Ejercicio');
      expect(result.format, ImportFormat.garmin);
      expect(result.sessions, hasLength(1));
      final s = result.sessions.single;
      expect(s.date, day);
      expect(s.durationSec, 3000);
      expect(s.exercises.map((e) => e.name), ['Barbell Bench Press', 'Plank', 'My squat', 'Ejercicio']);
      final bench = s.exercises.first.sets;
      expect(bench.map((e) => e.reps), [8, 6]);
      expect(bench.map((e) => e.weightKg), [60, 65]);
      final plank = s.exercises[1].sets.single;
      expect(plank.reps, 0);
      expect(plank.sec, 45);
      expect(s.exercises[2].sets.single.weightKg, 100);
      expect(s.exercises[3].sets.single.weightKg, 0);
    });

    test('a run becomes one timed set with its distance', () {
      final s = parseFitFiles([_run(day)]).sessions.single;
      expect(s.durationSec, 1900);
      final set = s.exercises.single.sets.single;
      expect(s.exercises.single.name, 'Outdoor Run');
      expect(set.sec, 1800);
      expect(set.km, 5);
    });

    test('a FIT run with GPS records retains route metrics and heart rate', () {
      final s = parseFitFiles([_gpsRun(day)]).sessions.single;
      expect(s.exercises.single.name, 'Outdoor Run');
      expect(s.hrAvg, 151);
      expect(s.hrMax, 178);
      final route = s.route!;
      expect(route.climb, 37);
      expect(route.hasTime, isTrue);
      expect(route.hasEle, isTrue);
      expect(route.points.length, inInclusiveRange(20, RouteTrack.maxPoints));
      expect(route.isLoop, isTrue);
      expect(route.length / 1000, closeTo(5.1, 0.6));
      expect(route.kmSplits.length, 5);
    });

    test('a segmented OpenTracks GPX imports moving time, splits, and route metrics', () {
      final result = parseGpxFiles([utf8.encode(_gpx(day))]);
      expect(result.format, ImportFormat.gpx);
      final session = result.sessions.single;
      final set = session.exercises.single.sets.single;
      expect(session.exercises.single.name, 'Outdoor Run');
      expect(set.km!, closeTo(5.1, 0.6));
      expect(set.sec, 599 * 3 - 3);
      expect(session.durationSec, 599 * 3 + 240);
      expect(session.date, day.add(Duration(seconds: session.durationSec)));
      expect(session.hrAvg, 150);
      final route = session.route!;
      expect(route.climb, inInclusiveRange(15, 20));
      expect(route.kmSplits.length, set.km!.floor());
      expect(route.kmSplits.every((x) => x > 200 && x < 500), isTrue);
      expect(route.miSplits.length, (set.km! / kKmPerMile).floor());
    });

    test('GPX activity labels use type first and speed as fallback', () {
      String name(double km, int seconds, {String? type}) => parseGpxFiles([
        utf8.encode(_activityGpx(day, km, seconds, type: type)),
      ]).sessions.single.exercises.single.name;

      expect(name(20, 3600, type: 'cycling'), 'Outdoor Cycling');
      expect(name(10, 3600, type: 'Laufen'), 'Outdoor Run');
      expect(name(10, 3600, type: '9'), 'Outdoor Run');
      expect(name(10, 10800, type: 'Senderismo'), 'Hiking');
      expect(name(30, 3600), 'Outdoor Cycling');
      expect(name(4, 3600), 'Walking');
      expect(name(10, 3600), 'Outdoor Run');
    });

    test('planned GPX routes without timestamps keep distance and metadata time', () {
      final planned = parseGpxFiles([
        utf8.encode('<gpx><trk><trkseg><trkpt lat="1" lon="1"/><trkpt lat="1.01" lon="1"/></trkseg></trk></gpx>'),
      ]).sessions;
      expect(planned, hasLength(1));
      expect(planned.single.route, isNotNull);
      expect(planned.single.exercises.single.sets.single.sec, isNull);
      expect(planned.single.exercises.single.sets.single.km, closeTo(1.11, 0.01));

      final route = parseGpxFiles([
        utf8.encode(
          '<gpx><metadata><time>2026-12-01T10:00:00Z</time></metadata><rte><name>Loop</name>'
          '<rtept lat="40.40" lon="-3.70"><ele>600</ele></rtept>'
          '<rtept lat="40.41" lon="-3.70"><ele>610</ele></rtept>'
          '<rtept lat="40.41" lon="-3.69"><ele>605</ele></rtept></rte></gpx>',
        ),
      ]).sessions;
      expect(route, hasLength(1));
      expect(route.single.date, DateTime.utc(2026, 12, 1, 10).toLocal());
      expect(route.single.route!.hasEle, isTrue);
      expect(() => parseGpxFiles([utf8.encode('not a gpx')]), throwsFormatException);
      expect(looksLikeGpx('date,exercise'.codeUnits), isFalse);
    });

    test('GPX routes survive session persistence and nested ZIP import is deduplicated', () {
      final first = utf8.encode(_gpx(day));
      final second = utf8.encode(_gpx(day.add(const Duration(days: 1)), type: 'cycling'));
      final inner = ZipEncoder().encode(
        Archive()
          ..addFile(ArchiveFile('a.gpx', first.length, first))
          ..addFile(ArchiveFile('b.gpx', second.length, second))
          ..addFile(ArchiveFile('readme.txt', 2, 'hi'.codeUnits)),
      );
      final outer = ZipEncoder().encode(Archive()..addFile(ArchiveFile('tracks.zip', inner.length, inner)));
      final files = activityFilesFromZip(outer);
      expect(files.gpx, hasLength(2));
      final sessions = parseGpxFiles(files.gpx).sessions;
      expect(fit.importParsedSessions(sessions), 2);
      expect(fit.importParsedSessions(sessions), 0);
      final saved = fit.sessions.firstWhere((s) => s.route != null);
      fit.persistNow();
      fit.loadFromStore();
      final restored = fit.sessions.firstWhere((s) => s.route != null);
      expect(restored.route!.points.length, saved.route!.points.length);
      expect(restored.route!.points.last.lat, closeTo(saved.route!.points.last.lat, 1e-5));
      expect(restored.route!.points.last.t, saved.route!.points.last.t);
      expect(restored.route!.kmSplits, saved.route!.kmSplits);
      expect(restored.route!.climb, saved.route!.climb);
      expect(restored.hrAvg, 150);
    });

    test('FIT GPS records survive import and persistence with heart rate', () {
      int semicircles(double degrees) => (degrees * 2147483648 / 180).round();
      final time = _at(day);
      final f = _Fit()
        ..define(0, 0, [(0, 1, 0x00)])
        ..data(0, [4])
        ..define(1, 18, [(2, 4, 0x86), (7, 4, 0x86), (8, 4, 0x86), (5, 1, 0x00)])
        ..data(1, [time, 120000, 120000, 1])
        ..define(2, 20, [(253, 4, 0x86), (0, 4, 0x85), (1, 4, 0x85), (2, 2, 0x84), (3, 1, 0x02)])
        ..data(2, [time, semicircles(51.5), semicircles(0.1), 2550, 120])
        ..data(2, [time + 60, semicircles(51.501), semicircles(0.102), 2600, 140]);
      final parsed = parseFitFiles([f.bytes()]);
      final route = parsed.sessions.single.route!;
      expect(route.points, hasLength(2));
      expect(route.points.first.lat, closeTo(51.5, 0.00001));
      expect(route.points.last.t, 60);
      expect(route.points.last.ele, 20);
      expect(parsed.sessions.single.hrAvg, 130);
      expect(parsed.sessions.single.hrMax, 140);
      expect(fit.importParsedSessions(parsed.sessions), 1);
      fit.persistNow();
      fit.loadFromStore();
      expect(fit.sessions.single.route!.points.last.lon, closeTo(0.102, 0.00001));
      expect(fit.importParsedSessions(parsed.sessions), 0);
    });

    test('a Garmin export zip with zips inside is read, and importing twice adds nothing', () {
      final strength = _strength(day);
      final run = _run(day.add(const Duration(days: 1)));
      final inner = Archive()
        ..addFile(ArchiveFile('a.fit', strength.length, strength))
        ..addFile(ArchiveFile('b.fit', run.length, run))
        ..addFile(ArchiveFile('notes.txt', 3, 'hey'.codeUnits));
      final innerBytes = ZipEncoder().encode(inner);
      final outer = Archive()
        ..addFile(ArchiveFile('DI_CONNECT/UploadedFiles_0-_Part1.zip', innerBytes.length, innerBytes));
      final files = fitFilesFromZip(ZipEncoder().encode(outer));
      expect(files, hasLength(2));
      expect(activityFilesFromZip(ZipEncoder().encode(outer)).fits, hasLength(2));
      final parsed = parseFitFiles(files);
      expect(fit.importParsedSessions(parsed.sessions), 2);
      expect(fit.importParsedSessions(parsed.sessions), 0);
      final bench = fit.sessions.first.exercises.first;
      expect(bench.id, isNot(startsWith('imp:')));
      expect(bench.sets.map((e) => e.weight), [60, 65]);
      expect(fit.sessions.last.exercises.single.sets.single.km, 5);
    });

    test('a Zepp strength workout without sets retains duration and heart rate', () {
      final f = _Fit()
        ..define(0, 0, [(0, 1, 0x00)])
        ..data(0, [4])
        ..define(1, 18, [
          (2, 4, 0x86),
          (7, 4, 0x86),
          (8, 4, 0x86),
          (5, 1, 0x00),
          (6, 1, 0x00),
          (16, 1, 0x02),
          (17, 1, 0x02),
        ])
        ..data(1, [_at(day), 3600000, 3500000, 10, 20, 118, 162]);
      final parsed = parseFitFiles([f.bytes()]);
      final session = parsed.sessions.single;
      expect(session.durationSec, 3600);
      expect(session.exercises.single.name, 'Strength Training');
      expect(session.exercises.single.sets.single.sec, 3500);
      expect(fit.importParsedSessions(parsed.sessions), 1);
      fit.persistNow();
      fit.loadFromStore();
      expect(fit.sessions.single.hrAvg, 118);
      expect(fit.sessions.single.hrMax, 162);
    });

    test('reads laps and sets with omitted type, including zero-sized FIT headers', () {
      final time = _at(day);
      final f = _Fit()
        ..define(0, 0, [(0, 1, 0x00), (4, 4, 0x86)])
        ..data(0, [4, time])
        ..define(1, 225, [
          (254, 4, 0x86),
          (0, 4, 0x86),
          (3, 2, 0x84),
          (4, 2, 0x84),
          (6, 4, 0x86),
          (7, 2, 0x84),
          (8, 2, 0x84),
        ])
        ..data(1, [time + 60, 40000, 8, 960, time + 20, 0, 1])
        ..data(1, [time + 200, 40000, 6, 1040, time + 160, 0, 1])
        ..define(2, 19, [(2, 4, 0x86), (7, 4, 0x86), (8, 4, 0x86)])
        ..data(2, [time, 1500000, 1400000])
        ..data(2, [time + 1500, 1500000, 1400000]);
      final bytes = f.bytes();
      final session = parseFitFiles([bytes]).sessions.single;
      expect(session.durationSec, 3000);
      expect(session.exercises.single.sets.map((set) => set.reps), [8, 6]);
      final zero = Uint8List.fromList(bytes)..buffer.asByteData().setUint32(4, 0, Endian.little);
      expect(parseFitFiles([zero]).sessions.single.exercises.single.sets, hasLength(2));
      final laps = _Fit()
        ..define(0, 19, [(2, 4, 0x86), (8, 4, 0x86), (9, 4, 0x86), (25, 1, 0x00), (16, 1, 0x02)])
        ..data(0, [time, 900000, 250000, 1, 170])
        ..data(0, [time + 900, 900000, 250000, 1, 175]);
      final run = parseFitFiles([laps.bytes()]).sessions.single;
      expect(run.exercises.single.name, 'Outdoor Run');
      expect(run.exercises.single.sets.single.sec, 1800);
      expect(run.exercises.single.sets.single.km, 5);
      expect(run.hrMax, 175);
    });

    test('retains complete records from a truncated FIT file', () {
      final whole = _strength(day);
      final cut = Uint8List.fromList(whole.sublist(0, whole.length - 8));
      final session = parseFitFiles([cut]).sessions.single;
      expect(session.exercises.first.name, 'Barbell Bench Press');
    });

    test('broken or non-activity files are skipped', () {
      final cut = _strength(day).sublist(0, 40);
      expect(parseFitFiles([cut]).sessions, isEmpty);
      final course = _Fit()
        ..define(0, 0, [(0, 1, 0x00)])
        ..data(0, [6])
        ..define(1, 18, [(2, 4, 0x86), (8, 4, 0x86), (5, 1, 0x00)])
        ..data(1, [_at(day), 1000000, 1]);
      expect(parseFitFiles([course.bytes()]).sessions, isEmpty);
      expect(looksLikeFit('date,exercise'.codeUnits), isFalse);
    });
  });
}
