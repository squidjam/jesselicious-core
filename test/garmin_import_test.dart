import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/fit_file.dart';
import 'package:jesselicious/services/gpx_file.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/workout_import.dart';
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
  f.define(2, 225, [(254, 4, 0x86), (0, 4, 0x86), (3, 2, 0x84), (4, 2, 0x84), (5, 1, 0x02), (6, 4, 0x86), (7, 2, 0x84), (8, 2, 0x84)],
      big: true);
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
        ..define(1, 18, [(2, 4, 0x86), (7, 4, 0x86), (8, 4, 0x86), (5, 1, 0x00), (6, 1, 0x00), (16, 1, 0x02), (17, 1, 0x02)])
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
        ..define(1, 225, [(254, 4, 0x86), (0, 4, 0x86), (3, 2, 0x84), (4, 2, 0x84), (6, 4, 0x86), (7, 2, 0x84), (8, 2, 0x84)])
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
