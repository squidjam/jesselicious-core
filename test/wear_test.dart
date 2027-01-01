import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/program_templates.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/note.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/heart_monitor.dart';
import 'package:jesselicious/services/watch_link.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/wear/wear_app.dart';
import 'package:jesselicious/wear/wear_shell.dart';
import 'package:jesselicious/wear/wear_weight_picker.dart';
import 'package:jesselicious/wear/wear_sync.dart';
import 'package:jesselicious/widgets/ui_kit.dart' show sentenceCase;
import 'package:jesselicious/widgets/heart_monitor_scope.dart';
import 'package:jesselicious/features/sync/jesselicious_sync_adapter.dart';
import 'package:sync/detailed_muscles.dart' show detailedMusclesKey;

void _reset() {
  fit.saveAndExit();
  fit.sessions.clear();
  fit.routines.clear();
  fit.weeklyPlan.clear();
  fit.setUnits('kg');
  fit.setRestSeconds(90);
  fit.keepScreenOn = true;
  fit.wearHeart = true;
  fit.startCountdown = true;
}

class _WatchHeartGateway implements HeartMonitorGateway {
  final readings = StreamController<HeartMonitorEvent>.broadcast(sync: true);

  @override
  Stream<HeartMonitorEvent> get events => readings.stream;
  @override
  Future<HeartMonitorResult<bool>> available() async => const HeartMonitorSuccess(true);
  @override
  Future<HeartMonitorResult<void>> connect(String id) async => const HeartMonitorSuccess(null);
  @override
  Future<HeartMonitorResult<void>> stop() async => const HeartMonitorSuccess(null);
  @override
  Future<HeartMonitorResult<void>> forget(String id) async =>
      const HeartMonitorFailure(HeartMonitorError.unsupported);
  @override
  Future<HeartMonitorResult<HeartMonitorDevice>> pair() async =>
      const HeartMonitorFailure(HeartMonitorError.unsupported);
}

Finder _label(String text) => find.text(sentenceCase(text));

Future<void> _pump(WidgetTester tester, {HeartMonitorController? monitor}) async {
  tester.view.physicalSize = const Size(454, 454);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(HeartMonitorScope(monitor: monitor, child: const WearApp()));
  await tester.pump();
}

Future<void> _reveal(WidgetTester tester, Finder finder, {double delta = 40}) async {
  for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
    final p = tester.state<ScrollableState>(find.byType(Scrollable).last).position;
    p.jumpTo((p.pixels + delta).clamp(p.minScrollExtent, p.maxScrollExtent));
    await tester.pump();
  }
  await tester.ensureVisible(finder.first);
  await tester.pump();
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

String _push() {
  final id = fit.createRoutine('Push');
  fit.toggleRoutineExercise(id, 'EIeI8Vf');
  return id;
}

Future<void> _openSession(WidgetTester tester) async {
  await _reveal(tester, _label(t.routines));
  await tester.tap(_label(t.routines));
  await _settle(tester);
  await tester.tap(find.text('Push'));
  await _settle(tester);
}

void main() {
  setUp(_reset);
  tearDown(_reset);

  testWidgets('ambient mode dims the watch without leaving an active session', (tester) async {
    final routineId = _push();
    fit.startRoutine(fit.routines.firstWhere((routine) => routine.id == routineId));
    fit.endCountdown();
    await _pump(tester);

    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
      'jesselicious/screen',
      const StandardMethodCodec().encodeMethodCall(MethodCall('ambient', true)),
      (_) {},
    );
    await tester.pump();

    expect(find.byType(WearDim), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(fit.route, 'session');

    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
      'jesselicious/screen',
      const StandardMethodCodec().encodeMethodCall(MethodCall('ambient', false)),
      (_) {},
    );
    await tester.pump();
    expect(find.byType(WearDim), findsNothing);
    fit.saveAndExit();
  });

  testWidgets('the watch home offers to start and to browse routines', (tester) async {
    await _pump(tester);
    expect(tester.takeException(), isNull);
    expect(_label(t.startWorkout), findsOneWidget);

    await _reveal(tester, _label(t.routines));
    await tester.tap(_label(t.routines));
    await _settle(tester);
    expect(fit.route, 'routines');
    expect(find.text(t.templates), findsOneWidget);

    await tester.tap(find.text('Push Pull Legs'));
    await _settle(tester);
    expect(fit.routines, isNotEmpty);
    expect(find.text(t.templates), findsNothing);
  });

  testWidgets('watch heart rate can be disabled and is shown during a workout', (tester) async {
    final gateway = _WatchHeartGateway();
    final monitor = HeartMonitorController(gateway);
    await monitor.initialize();
    _push();
    await _pump(tester, monitor: monitor);
    await _reveal(tester, _label(t.settings));
    await tester.tap(_label(t.settings));
    await _settle(tester);
    await _reveal(tester, find.text(t.wearHeartLive));
    await tester.tap(find.text(t.wearHeartLive));
    await tester.pump();
    expect(fit.wearHeart, isFalse);
    await tester.tap(find.text(t.wearHeartLive));
    await tester.pump();
    expect(fit.wearHeart, isTrue);
    fit.popRoute();
    await _settle(tester);
    await _openSession(tester);
    monitor.sync(owner: fit.session, live: true, deviceId: 'watch');
    await tester.pump();
    gateway.readings.add(const HeartMonitorReading(107));
    await tester.pump();
    expect(find.text('107'), findsOneWidget);
    fit.saveAndExit();
    await tester.pumpWidget(const SizedBox.shrink());
    await gateway.readings.close();
  });

  test('live heart rate keeps valid workout stats and files them once', () async {
    final gateway = _WatchHeartGateway();
    final monitor = HeartMonitorController(gateway);
    addTearDown(() async {
      monitor.dispose();
      await gateway.readings.close();
    });
    await monitor.initialize();
    final routineId = _push();
    fit.startRoutine(fit.routines.firstWhere((routine) => routine.id == routineId));
    fit.endCountdown();
    final session = fit.session!;
    monitor.sync(owner: session, live: true, deviceId: 'watch');
    await pumpEventQueue();
    for (final bpm in [29, 90, 100, 120, 130, 241]) {
      gateway.readings.add(HeartMonitorReading(bpm));
    }

    expect(monitor.bpm, 130);
    expect(monitor.stats, (avg: 110, max: 130));
    fit.toggleSet(0, 0);
    fit.skipRest();
    fit.finishSession();
    monitor.sync(owner: session, live: false, deviceId: 'watch');
    fit.fileHeart(monitor.stats!);
    fit.fileHeart((avg: 1, max: 1));
    expect(fit.filedSession!.hrAvg, 110);
    expect(fit.filedSession!.hrMax, 130);
    fit.saveAndExit();
    expect(fit.sessions.single.hrAvg, 110);
    expect(fit.sessions.single.hrMax, 130);

    monitor.sync(owner: Object(), live: true, deviceId: 'watch');
    expect(monitor.stats, isNull);
  });

  test('watch heart rate preference is persisted', () {
    expect(fit.wearHeart, isTrue);
    fit.setWearHeart(false);
    expect(fit.wearHeart, isFalse);
    expect(fit.toJson()['wearHeart'], isFalse);
    fit.setWearHeart(true);
    expect(fit.wearHeart, isTrue);
    expect(fit.toJson().containsKey('wearHeart'), isFalse);
  });

  test('the wrist weight picker rounds to its supported steps', () {
    expect(WearWeightPicker.split(82.31, false), (82, 1));
    expect(WearWeightPicker.split(82.5, false), (82, 2));
    expect(WearWeightPicker.split(82.9, false), (83, 0));
    expect(WearWeightPicker.split(45.5, true), (45, 1));
    expect(WearWeightPicker.valueOf(82, 75), 82.75);
  });

  testWidgets('tapping a weight opens the picker and saves a precise value', (tester) async {
    _push();
    fit.setUnits('kg');
    await _pump(tester);
    await _openSession(tester);
    final before = fit.session!.exercises.first.sets.first.weight;
    final shown = find.text(fit.weightValue(before));
    await _reveal(tester, shown);
    await tester.tap(shown.first);
    await _settle(tester);
    expect(find.byType(WearWeightPicker), findsOneWidget);

    final wheels = find.byType(ListWheelScrollView);
    await tester.drag(wheels.first, const Offset(0, -86));
    await _settle(tester);
    await tester.drag(wheels.last, const Offset(0, -52));
    await _settle(tester);
    await tester.tap(_label(t.done).last);
    await _settle(tester);
    expect(find.byType(WearWeightPicker), findsNothing);

    expect(fit.session!.exercises.first.sets.first.weight, closeTo(22.25, 0.01));
    fit.discardSession();
    await _settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the wrist session shows its routine cue and pinned exercise note', (tester) async {
    final routineId = _push();
    fit.setRoutineExerciseNote(routineId, 'EIeI8Vf', 'Brace before each rep');
    fit.saveNote(
      exerciseId: 'EIeI8Vf',
      date: DateTime.now(),
      kind: NoteKind.note,
      text: 'Keep the wrists stacked',
      pinned: true,
    );
    addTearDown(() {
      fit.notes.clear();
      fit.persistNow();
    });
    await _pump(tester);
    await _openSession(tester);

    expect(find.textContaining('Brace before each rep', findRichText: true), findsOneWidget);
    expect(find.textContaining('Keep the wrists stacked', findRichText: true), findsOneWidget);
    fit.saveAndExit();
    await _settle(tester);
  });

  testWidgets('a routine runs on the wrist: sets, rest and finish', (tester) async {
    _push();
    await _pump(tester);
    await _openSession(tester);
    expect(fit.route, 'session');
    expect(fit.session, isNotNull);
    expect(tester.takeException(), isNull);

    expect(_label(t.setDone), findsOneWidget, reason: 'el botón principal se ve sin bajar');
    await tester.tap(_label(t.setDone));
    await tester.pump();
    expect(tester.takeException(), isNull, reason: 'after completing the first set');
    expect(fit.session!.exercises.first.sets.first.done, isTrue);
    expect(fit.session!.restRemaining, isNotNull);
    await _reveal(tester, _label(t.rest), delta: -40);
    expect(_label(t.rest), findsOneWidget);

    await tester.tap(_label(t.skip));
    await tester.pump();
    expect(tester.takeException(), isNull, reason: 'after skipping rest');
    expect(fit.session!.restRemaining, isNull);

    await _reveal(tester, _label(t.finishSession));
    expect(tester.takeException(), isNull, reason: 'after revealing finish');
    await tester.tap(_label(t.finishSession).last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull, reason: 'after a short finish tap');
    expect(fit.isSessionComplete, isFalse, reason: 'un toque suelto no termina el entreno');
    expect(_label(t.holdToFinish), findsOneWidget);

    final hold = await tester.startGesture(tester.getCenter(_label(t.holdToFinish).last));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await hold.up();
    await tester.pump();
    expect(tester.takeException(), isNull, reason: 'after holding finish');
    expect(fit.isSessionComplete, isTrue);

    await _reveal(tester, _label(t.done));
    await tester.tap(_label(t.done));
    await tester.pump();
    expect(fit.session, isNull);
    expect(fit.sessions.length, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a mistaken finish can be undone from the summary', (tester) async {
    _push();
    await _pump(tester);
    await _openSession(tester);
    await tester.tap(_label(t.setDone));
    await tester.pump();
    fit.finishSession();
    await _settle(tester);
    await _reveal(tester, find.text(t.keepTraining));
    await tester.tap(find.text(t.keepTraining));
    await _settle(tester);
    expect(fit.isSessionActive, isTrue);
    expect(fit.sessions, isEmpty);
    fit.saveAndExit();
    await _settle(tester);
  });

  testWidgets('backing out parks the workout and home offers to continue', (tester) async {
    _push();
    fit.startRoutine(fit.routines.first);
    await _pump(tester);
    expect(fit.route, 'session');

    fit.parkSession();
    await _settle(tester);
    expect(fit.route, 'home');
    expect(fit.session, isNotNull);
    expect(_label(t.continueBtn), findsOneWidget);

    await tester.tap(_label(t.continueBtn));
    await _settle(tester);
    expect(fit.route, 'session');
    fit.saveAndExit();
    await _settle(tester);
  });

  testWidgets('settings on the watch change units, rest, goal and screen', (tester) async {
    await _pump(tester);
    await _reveal(tester, _label(t.settings));
    await tester.tap(_label(t.settings));
    await _settle(tester);
    expect(fit.route, 'settings');

    await tester.tap(find.text('lb'));
    await tester.pump();
    expect(fit.units, 'lb');

    final rest = fit.restSeconds;
    await tester.tap(find.bySemanticsLabel(t.increase).first);
    await tester.pump();
    expect(fit.restSeconds, rest + 15);

    final goal = fit.profile.weeklyGoal;
    await _reveal(tester, find.bySemanticsLabel(t.increase).last);
    await tester.tap(find.bySemanticsLabel(t.increase).last);
    await tester.pump();
    expect(fit.profile.weeklyGoal, goal < 7 ? goal + 1 : goal);

    await _reveal(tester, find.text(t.keepScreenOn));
    await tester.tap(find.text(t.keepScreenOn));
    await tester.pump();
    expect(fit.keepScreenOn, isFalse);
    await _settle(tester);
  });

  testWidgets('the crown scrolls the page', (tester) async {
    await _pump(tester);
    await tester.tap(_label(t.startWorkout));
    await _settle(tester);
    fit.applyTemplate(kProgramTemplates.firstWhere((p) => p.id == 'ppl'));
    await _settle(tester);
    final list = tester.state<ScrollableState>(find.byType(Scrollable).last);
    final before = list.position.pixels;
    WearRotary.turn(60);
    await tester.pump();
    expect(list.position.pixels, greaterThan(before));
  });

  testWidgets('the screen dims after a while and wakes on touch', (tester) async {
    _push();
    fit.startRoutine(fit.routines.first);
    fit.endCountdown();
    await _pump(tester);
    expect(find.byType(WearDim), findsNothing);

    await tester.pump(const Duration(seconds: 16));
    expect(find.byType(WearDim), findsOneWidget);

    await tester.tap(find.byType(WearDim));
    await tester.pump();
    expect(find.byType(WearDim), findsNothing);
    fit.saveAndExit();
    await _settle(tester);
  });

  test('a plan that repeats the same day makes a single routine', () {
    fit.applyTemplate(kProgramTemplates.firstWhere((p) => p.id == 'fullbody'));
    expect(fit.routines, hasLength(1));
    expect(fit.weeklyPlan.values.toSet(), {fit.routines.single.id});
    expect(fit.weeklyPlan.keys, containsAll([1, 3, 5]));
  });

  group('datos entre el móvil y el reloj', () {
    Map<String, dynamic> session(String d) => {
      'd': d,
      'dur': 1800,
      'ex': [
        {
          'id': 'EIeI8Vf',
          'n': 'Bench',
          's': [
            {'r': 8, 'w': 60},
          ],
        },
      ],
    };

    test('el reloj copia lo del móvil, guarda sus entrenos y sincroniza solo notas fijadas o planes', () {
      final watch = {
        'units': 'lb',
        'keepAwake': false,
        'recoveryLive': {'session': 'watch'},
        'routines': [
          {'id': 'old', 'name': 'Borrada en el móvil'},
        ],
        'sessions': [session('2026-11-10T10:00:00.000'), session('2026-11-12T10:00:00.000')],
      };
      final phone = {
        'units': 'kg',
        'keepAwake': true,
        'profile': {'name': 'Ana', 'photo': 'AAAA', 'banner': 'BBBB', 'goal': 4},
        'routines': [
          {'id': 'r1', 'name': 'Push'},
        ],
        'sessions': [session('2026-11-10T10:00:00.000'), session('2026-11-11T10:00:00.000')],
        'notes': [
          {
            'id': 'n1',
            'x': 'bench',
            'd': '2026-11-12',
            'k': NoteKind.note.index,
            't': 'regular note',
            'c': '2026-11-12',
          },
          {
            'id': 'n2',
            'x': 'bench',
            'd': '2026-11-12',
            'k': NoteKind.note.index,
            't': 'pinned note',
            'c': '2026-11-12',
            'p': true,
            'm': ['media/notes/n2.jpg'],
          },
          {
            'id': 'n3',
            'x': 'bench',
            'd': '2026-11-12',
            'k': NoteKind.plan.index,
            't': 'plan',
            'c': '2026-11-12',
          },
        ],
        detailedMusclesKey: {'assignments': []},
        'nutrition': {'x': 1},
        'noteMedia': {'a.jpg': 'media/notes/a.jpg'},
      };
      final out = mirrorPhone(watch, phone);
      expect(out['units'], 'kg');
      expect(out['keepAwake'], false, reason: 'la pantalla encendida es cosa del reloj');
      expect((out['routines'] as List).map((r) => (r as Map)['id']), [
        'r1',
      ], reason: 'lo borrado en el móvil se va');
      expect((out['sessions'] as List).map(sessionKey), [
        '2026-11-10T10:00:00.000',
        '2026-11-11T10:00:00.000',
        '2026-11-12T10:00:00.000',
      ]);
      expect(out['profile'], {'name': 'Ana', 'goal': 4});
      expect((out['notes'] as List).map((n) => (n as Map)['id']), ['n2', 'n3']);
      expect((out['notes'] as List).first, isNot(contains('m')));
      expect(out['recoveryLive'], {'session': 'watch'});
      expect(out.containsKey('nutrition'), isFalse);
      expect(out.containsKey('noteMedia'), isFalse);
      expect(out['onboarded'], true);
    });

    test('al móvil solo van los entrenos hechos en el reloj', () {
      final watch = {
        'units': 'kg',
        'routines': [
          {'id': 'r1'},
        ],
        'sessions': [session('2026-11-10T10:00:00.000'), session('2026-11-12T10:00:00.000')],
      };
      final out = watchExport(watch, ['2026-11-12T10:00:00.000']);
      expect(out.keys, ['sessions']);
      expect((out['sessions'] as List).map(sessionKey), ['2026-11-12T10:00:00.000']);
    });

    test('el móvil junta el entreno del reloj sin tocar nada más', () {
      final phone = {
        'units': 'kg',
        'routines': [
          {'id': 'r1', 'name': 'Push'},
        ],
        'sessions': [session('2026-11-10T10:00:00.000')],
      };
      final fromWatch = watchExport(
        {
          'sessions': [session('2026-11-10T10:00:00.000'), session('2026-11-12T10:00:00.000')],
        },
        ['2026-11-12T10:00:00.000'],
      );
      for (final newer in [true, false]) {
        final merged = mergeStates(phone, fromWatch, incomingNewer: newer);
        expect((merged['sessions'] as List).map(sessionKey), [
          '2026-11-10T10:00:00.000',
          '2026-11-12T10:00:00.000',
        ]);
        expect(merged['units'], 'kg');
        expect((merged['routines'] as List).single, {'id': 'r1', 'name': 'Push'});
      }
    });

    test('lo que el reloj copia del móvil se puede cargar', () {
      _reset();
      final id = _push();
      fit.persistNow();
      final phone = fit.toJson();
      fit.routines.clear();
      final next = mirrorPhone(
        fit.toJson(),
        jsonDecode(jsonEncode(Store.finite(phone))) as Map<String, dynamic>,
      );
      expect(fit.tryApplyBackup(next), isTrue);
      expect(fit.routines.single.id, id);
      expect(fit.onboarded, isTrue);
    });

    test('lo que viaja por Bluetooth va comprimido, sin fotos ni notas, y llega igual', () {
      final phone = {
        'units': 'kg',
        'profile': {'name': 'Ana', 'photo': 'AAAA'},
        'routines': [
          {'id': 'r1', 'name': 'Push'},
        ],
        'sessions': [for (var i = 1; i <= 9; i++) session('2026-11-0${i}T10:00:00.000')],
        detailedMusclesKey: {'assignments': []},
        'notes': [
          {
            'id': 'n1',
            'x': 'bench',
            'd': '2026-11-12',
            'k': NoteKind.note.index,
            't': 'free note',
            'c': '2026-11-12',
          },
          {
            'id': 'n2',
            'x': 'bench',
            'd': '2026-11-12',
            'k': NoteKind.note.index,
            't': 'pinned meal',
            'c': '2026-11-12',
            'p': true,
          },
        ],
        'noteMedia': {'a': 'b'},
        'live': {'x': 1},
      };
      final message = {'role': 'phone', 'state': slimForWatch(phone)};
      final bytes = packLink(message);
      expect(bytes.length, lessThan(utf8.encode(jsonEncode(message)).length));
      final back = unpackLink(bytes)!;
      expect(back['role'], 'phone');
      final state = back['state'] as Map<String, dynamic>;
      expect(state['profile'], {'name': 'Ana'});
      expect((state['notes'] as List).map((n) => (n as Map)['id']), ['n2']);
      expect((state['notes'] as List).first, isNot(contains('m')));
      expect(state.containsKey('noteMedia'), isFalse);
      expect(state.containsKey(detailedMusclesKey), isFalse);
      expect(state.containsKey('live'), isFalse);
      expect((state['sessions'] as List).length, 9);
      expect(unpackLink(Uint8List.fromList([1, 2, 3])), isNull);
    });
  });
}
