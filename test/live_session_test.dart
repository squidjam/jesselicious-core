import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/live_workout.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.saveAndExit();
    fit.sessions.clear();
  });

  tearDown(() {
    fit.saveAndExit();
    fit.sessions.clear();
  });

  void startAndLog() {
    fit.startWorkout();
    fit.toggleMuscle('chest');
    fit.trainContinue();
    fit.startSession();
    fit.setSessionReps(0, 0, 8);
    fit.setSessionWeight(0, 0, 72.5);
    fit.toggleSet(0, 0);
    fit.nextExercise();
  }

  void killAndReopen() {
    fit.persistNow();
    fit.session = null;
    fit.route = 'home';
    fit.loadFromStore();
  }

  int position() {
    final s = fit.session!;
    var p = 0;
    for (var i = 0; i < s.currentIndex; i++) {
      p += s.exercises[i].sets.length;
    }
    return p + s.exercises[s.currentIndex].sets.indexWhere((st) => !st.done);
  }

  Map<String, dynamic> pending(List<String> ids, {int? index, int? progress}) => {
    'session': fit.session!.sessionId,
    'index': index ?? fit.session!.currentIndex,
    'progress': progress ?? position(),
    'ids': ids,
  };

  test('a workout in progress survives the app being killed', () {
    startAndLog();
    killAndReopen();

    expect(fit.session, isNotNull, reason: 'el entreno no puede evaporarse');
    expect(fit.route, 'session', reason: 'vuelves justo donde estabas');
    expect(fit.session!.currentIndex, 1, reason: 'y en el ejercicio en el que ibas');

    final firstSet = fit.session!.exercises[0].sets[0];
    expect(firstSet.reps, 8);
    expect(firstSet.weight, 72.5);
    expect(firstSet.done, true, reason: 'la serie marcada sigue marcada');
  });

  test('a legacy live workout gets a persisted session ID when restored', () {
    startAndLog();
    fit.persistNow();
    final data = Store.instance.load();
    (data['live'] as Map).remove('sid');
    Store.instance.save(data);

    fit.session = null;
    fit.loadFromStore();

    final sessionId = fit.session!.sessionId;
    expect((Store.instance.load()['live'] as Map)['sid'], sessionId);
    fit.session = null;
    fit.loadFromStore();
    expect(fit.session!.sessionId, sessionId);
  });

  test('the clock keeps counting real time while the app is dead', () {
    startAndLog();

    fit.persistNow();
    final raw = Store.instance.load();
    raw['liveStart'] = DateTime.now().subtract(const Duration(minutes: 10)).toIso8601String();
    Store.instance.save(raw);

    fit.session = null;
    fit.loadFromStore();

    expect(fit.sessionElapsed, greaterThanOrEqualTo(600),
        reason: 'los 10 minutos pasaron aunque la app estuviera muerta');
    expect(fit.sessionPaused, false);
  });

  test('a paused workout comes back paused, not silently running', () {
    startAndLog();
    fit.toggleSessionPause();
    final frozen = fit.sessionElapsed;

    killAndReopen();

    expect(fit.sessionPaused, true);
    expect(fit.sessionElapsed, frozen, reason: 'en pausa el reloj no corre ni estando muerta');
  });

  test('a rest still running comes back with the time it really has left', () {
    startAndLog();
    fit.startRest();
    final left = fit.session!.restRemaining!;

    killAndReopen();

    expect(fit.session!.restRemaining, isNotNull,
        reason: 'la alarma sigue programada, así que la cuenta tiene que seguir en pantalla');
    expect(fit.session!.restRemaining, lessThanOrEqualTo(left),
        reason: 'el descanso cuenta por reloj, no se reinicia');
  });

  test('a rest whose time already passed is not resurrected', () {
    startAndLog();
    fit.startRest();
    fit.session!.restEndsAt = DateTime.now().subtract(const Duration(seconds: 1));

    killAndReopen();
    expect(fit.session!.restRemaining, isNull);
  });

  test('finishing clears the rescue copy so it does not reappear', () {
    startAndLog();
    fit.finishSession();
    fit.saveAndExit();

    expect(Store.instance.load().containsKey('live'), false);
    fit.loadFromStore();
    expect(fit.session, isNull);
    expect(fit.route, 'home');
  });

  test('discarding a workout leaves nothing to come back to', () {
    startAndLog();
    fit.discardSession();
    expect(Store.instance.load().containsKey('live'), false);
    fit.loadFromStore();
    expect(fit.session, isNull);
  });

  test('a finished-but-unsaved summary is not treated as live', () {
    startAndLog();
    fit.finishSession();
    fit.persistNow();
    expect(Store.instance.load().containsKey('live'), false,
        reason: 'la sesión completa ya está en el historial');
  });

  test('a set ticked off from the notification while the app was killed counts', () {
    startAndLog();
    final queued = pending(['done']);
    final sessionId = fit.session!.sessionId;
    killAndReopen();
    expect(fit.session!.sessionId, sessionId);
    final at = position();

    LiveWorkout.replayPending(queued);

    expect(fit.session!.exercises[1].sets[0].done, true);
    expect(position(), at + 1);
  });

  test('notification taps from an older point of the workout are dropped', () {
    startAndLog();
    final at = position();
    final oldPosition = pending(['done'], progress: at - 1);
    final oldIndex = pending(['done'], index: 0);
    killAndReopen();

    LiveWorkout.replayPending(oldPosition);
    LiveWorkout.replayPending(oldIndex);

    expect(fit.session!.exercises[1].sets[0].done, false,
        reason: 'the workout moved on since the tap, so it would tick the wrong set');
  });

  test('notification taps from an older session are dropped', () {
    startAndLog();
    final queued = pending(['done']);
    fit.discardSession();
    startAndLog();

    expect(fit.session!.sessionId, isNot(queued['session']));
    LiveWorkout.replayPending(queued);

    expect(fit.session!.exercises[1].sets[0].done, false);
  });

  test('skip rest from the notification ends the rest on reopen', () {
    startAndLog();
    fit.session!.restEndsAt = DateTime.now().add(const Duration(seconds: 60));
    final queued = pending(['skip']);
    killAndReopen();

    LiveWorkout.replayPending(queued);

    expect(fit.session!.restEndsAt, isNull);
  });

  test('pause and resume from the notification never flip the wrong way', () {
    startAndLog();
    final queuedPause = pending(['pause', 'pause']);
    killAndReopen();

    LiveWorkout.replayPending(queuedPause);
    expect(fit.sessionPaused, true, reason: 'a second pause tap is not a resume');

    LiveWorkout.replayPending(pending(['resume', 'resume']));
    expect(fit.sessionPaused, false, reason: 'a second resume tap is not a pause');

    LiveWorkout.replayPending(pending(['pause', 'resume']));
    expect(fit.sessionPaused, false, reason: 'a pause and resume queued while killed both count');
  });
}
