import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/health_metrics.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.setUnits('kg');
  });

  LoggedSession bench(int daysAgo, double kg) {
    final s = LoggedSession(
      DateTime.now().subtract(Duration(days: daysAgo)),
      3600,
      [LoggedExercise('EIeI8Vf', 'Barbell Bench Press', 'chest', [LoggedSet(5, kg)])],
    );
    fit.sessions.add(s);
    fit.sessions.sort((a, b) => a.date.compareTo(b.date));
    return s;
  }

  test('sueño y energía se guardan con el entreno y vuelven al cargar', () {
    final s = bench(1, 100);
    fit.rateSession(s, sleep: true, value: 2);
    fit.rateSession(s, sleep: false, value: 9);
    expect(s.sleep, 2);
    expect(s.energy, 5, reason: 'la escala acaba en 5');
    final back = LoggedSession.fromJson(s.toJson());
    expect(back.sleep, 2);
    expect(back.energy, 5);
    fit.rateSession(s, sleep: true, value: null);
    expect(LoggedSession.fromJson(s.toJson()).sleep, isNull);
  });

  test('sueño y energía puestos después de guardar el entreno no se pierden al recargar', () {
    final s = bench(1, 100);
    fit.persistNow();
    fit.rateSession(s, sleep: true, value: 4);
    fit.rateSession(s, sleep: false, value: 2);
    fit.persistNow();
    fit.loadFromStore();
    final back = fit.sessions.single;
    expect(back.sleep, 4);
    expect(back.energy, 2);
  });

  test('sin días buenos y malos suficientes no se inventa nada', () {
    final s = bench(1, 100);
    fit.rateSession(s, sleep: true, value: 1);
    expect(fit.readinessEffect, isNull);
    expect(fit.readinessRecent.rated, 1);
    expect(fit.readinessRecent.sleep, 1);
  });

  test('dormir mal se ve en las marcas', () {
    bench(20, 100);
    for (var i = 0; i < 6; i++) {
      final good = i.isEven;
      final s = bench(18 - i * 2, good ? 100 : 90);
      fit.rateSession(s, sleep: true, value: good ? 5 : 1);
    }
    final effect = fit.readinessEffect!;
    expect(effect.sleep, true);
    expect(effect.pct, -10);
    expect(effect.low, 3);
    expect(effect.high, 3);
  });

  test('se puede no preguntar al acabar', () {
    expect(fit.askCheckIn, true);
    fit.toggleAskCheckIn();
    expect(fit.askCheckIn, false);
  });

  test('routine readiness flags stale exact exercises but not new movements', () {
    fit.sessions.clear();
    fit.sessions.add(
      LoggedSession(
        DateTime.now().subtract(const Duration(days: 60)),
        3600,
        [LoggedExercise('EIeI8Vf', 'Barbell Bench Press', 'chest', [LoggedSet(5, 80)])],
      ),
    );
    final stale = Routine(
      'stale',
      'Stale',
      ['EIeI8Vf'],
      sets: {'EIeI8Vf': 3},
    );
    final fresh = Routine('new', 'New', ['new-exercise']);

    final advice = fit.readinessForRoutine(stale);
    expect(advice.needsReview, isTrue);
    expect(advice.staleExercises, 1);
    expect(advice.longestGapDays, greaterThanOrEqualTo(59));
    expect(fit.readinessForRoutine(fresh).needsReview, isFalse);
  });

  test('low recent sleep or energy requests a readiness review', () {
    final routine = Routine(
      'routine',
      'Routine',
      ['EIeI8Vf'],
      sets: {'EIeI8Vf': 3},
    );
    final session = bench(1, 80);
    fit.rateSession(session, sleep: true, value: 2);
    fit.rateSession(session, sleep: false, value: 4);

    final advice = fit.readinessForRoutine(routine);
    expect(advice.needsReview, isTrue);
    expect(advice.sleep, 2);
    expect(advice.energy, 4);
  });

  test('fresh Health Connect sleep can request a conservative start', () {
    final routine = Routine('routine', 'Routine', ['new-exercise']);
    fit.healthShown.add(HealthMetric.sleep);
    fit.healthByDay[HealthMetric.sleep] = {
      HealthMetrics.dayKey(DateTime.now()): [330],
    };

    final advice = fit.readinessForRoutine(routine);

    expect(advice.needsReview, isTrue);
    expect(advice.healthSleepMinutes, 330);
  });

  test('stale or sufficient Health Connect sleep does not alter readiness', () {
    final routine = Routine('routine', 'Routine', ['new-exercise']);
    final stale = DateTime.now().subtract(const Duration(days: 4));
    fit.healthShown.add(HealthMetric.sleep);
    fit.healthByDay[HealthMetric.sleep] = {
      HealthMetrics.dayKey(stale): [300],
      HealthMetrics.dayKey(DateTime.now()): [420],
    };

    expect(fit.readinessHealthSleep?.minutes, 420);
    expect(fit.readinessForRoutine(routine).needsReview, isFalse);
    fit.healthByDay[HealthMetric.sleep] = {
      HealthMetrics.dayKey(stale): [300],
    };
    expect(fit.readinessHealthSleep, isNull);
  });

  test('conservative routine start lightens session without changing routine', () {
    final bench = fit.exerciseById('EIeI8Vf')!;
    final routine = Routine(
      'routine',
      'Routine',
      [bench.id],
      sets: {bench.id: 4},
    );
    fit.sessions.add(
      LoggedSession(
        DateTime.now().subtract(const Duration(days: 10)),
        3600,
        [LoggedExercise(bench.id, bench.name, bench.primary, [LoggedSet(8, 100)])],
      ),
    );

    fit.startRoutine(routine, conservative: true);

    final working = fit.session!.exercises.single.sets.where((set) => set.kind != SetKind.warmup);
    expect(fit.session!.lightened, isTrue);
    expect(working.length, 2);
    expect(working.first.weight, 90);
    expect(fit.routines, isEmpty);
  });
}
