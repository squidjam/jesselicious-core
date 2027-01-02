import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/services/health_metrics.dart';
import 'package:jesselicious/services/host.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/models/period.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/health_cards.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.onboarded = true;
    setAppLanguage('en');
  });

  double at(int daysAgo, int hour) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day - daysAgo, hour).millisecondsSinceEpoch.toDouble();
  }

  String key(int daysAgo) {
    final n = DateTime.now();
    return HealthMetrics.dayKey(DateTime(n.year, n.month, n.day - daysAgo));
  }

  group('#281 datos de salud por día', () {
    test('las medidas sueltas se promedian por día', () {
      final days = HealthMetrics.byDay(HealthMetric.spo2, [
        [at(0, 8), 96],
        [at(0, 20), 98],
        [at(1, 9), 95],
      ]);
      expect(days[key(0)], [97]);
      expect(days[key(1)], [95]);
    });

    test('la tensión promedia la alta y la baja por separado', () {
      final days = HealthMetrics.byDay(HealthMetric.bloodPressure, [
        [at(0, 8), 120, 80],
        [at(0, 21), 130, 84],
      ]);
      expect(days[key(0)], [125, 82]);
    });

    test('el sueño de un día se suma y cuenta en el día en que acaba', () {
      final days = HealthMetrics.byDay(HealthMetric.sleep, [
        [at(0, 7), 420],
        [at(0, 16), 30],
      ]);
      expect(days[key(0)], [450]);
      expect(days.containsKey(key(1)), isFalse);
    });

    test('deep and REM sleep merge overlapping watch records', () {
      final rows = <List<double>>[
        [at(0, 7), 120],
        [at(0, 7), 120],
        [at(0, 7) + 30 * 60000, 30],
      ];
      expect(HealthMetrics.byDay(HealthMetric.deepSleep, rows)[key(0)], [150]);
      expect(HealthMetrics.byDay(HealthMetric.remSleep, rows)[key(0)], [150]);
    });

    test('#426 la misma noche de dos fuentes no se suma dos veces', () {
      final days = HealthMetrics.byDay(HealthMetric.sleep, [
        [at(0, 7), 418],
        [at(0, 7), 418],
        [at(0, 6), 340],
        [at(0, 16), 30],
      ]);
      expect(days[key(0)], [448]);
    });

    test('los totales diarios se quedan tal cual', () {
      final days = HealthMetrics.byDay(HealthMetric.floors, [
        [at(1, 0), 12],
        [at(0, 0), 4],
      ]);
      expect(days[key(1)], [12]);
      expect(days[key(0)], [4]);
    });
  });

  group('#281 estado de salud', () {
    test('lo elegido y los datos se guardan y vuelven al reabrir', () {
      fit.healthShown.addAll({HealthMetric.sleep, HealthMetric.restingHr});
      fit.healthByDay[HealthMetric.restingHr] = {
        key(0): [58],
        key(2): [61],
      };
      fit.persistNow();
      expect(Store.instance.load()['health'], isNotNull);
      fit.healthShown.clear();
      fit.healthByDay.clear();
      fit.loadFromStore();

      expect(fit.healthMetrics, [HealthMetric.restingHr, HealthMetric.sleep]);
      expect(fit.healthOnDay(HealthMetric.restingHr, DateTime.now()), [58]);
      expect(fit.healthLatest(HealthMetric.restingHr)!.values, [58]);
      final week = fit.healthSeries(HealthMetric.restingHr, 7);
      expect(week.length, 7);
      expect(week.last, 58);
      expect(week[4], 61);
      expect(week[5], isNull);
    });

    test('borrar todo deja la salud vacía', () {
      fit.healthShown.add(HealthMetric.hrv);
      fit.healthByDay[HealthMetric.hrv] = {
        key(0): [42],
      };
      fit.resetAllData();
      expect(fit.healthShown, isEmpty);
      expect(fit.healthByDay, isEmpty);
    });

    test('lo último es el día más reciente con datos', () {
      fit.healthByDay[HealthMetric.spo2] = {
        key(5): [95],
        key(1): [97],
        key(3): [96],
      };
      final last = fit.healthLatest(HealthMetric.spo2)!;
      expect(last.values, [97]);
      expect(HealthMetrics.dayKey(last.day), key(1));
    });
    test('con 3 en la tarjeta, tocar otra cambia la más antigua', () {
      fit.healthShown
        ..clear()
        ..addAll([HealthMetric.restingHr, HealthMetric.sleep, HealthMetric.activeKcal, HealthMetric.spo2]);
      fit.healthPinned.clear();
      fit.toggleHealthPin(HealthMetric.restingHr);
      expect(fit.healthTop, [HealthMetric.sleep, HealthMetric.activeKcal]);
      fit.toggleHealthPin(HealthMetric.restingHr);
      expect(fit.healthTop, [HealthMetric.sleep, HealthMetric.activeKcal, HealthMetric.restingHr]);
      fit.toggleHealthPin(HealthMetric.spo2);
      expect(fit.healthTop, [HealthMetric.activeKcal, HealthMetric.restingHr, HealthMetric.spo2]);
    });
  });

  group('#281 cómo se enseñan', () {
    test('sueño en horas y minutos, tensión alta/baja', () {
      expect(healthValue(HealthMetric.sleep, [452]), '7:32');
      expect(healthValue(HealthMetric.bloodPressure, [121.4, 79.6]), '121/80');
      expect(healthValue(HealthMetric.restingHr, [57.6]), '58');
      expect(healthValue(HealthMetric.deepSleep, [82]), '1:22');
      expect(healthValue(HealthMetric.vo2Max, [47.6]), '48');
      expect(healthUnit(HealthMetric.vo2Max), 'mL/kg/min');
      expect(healthUnit(HealthMetric.skinTemperatureDelta), '°C');
      expect(healthUnit(HealthMetric.totalKcal), 'kcal');
    });

    test('distancia, desnivel y temperatura siguen las unidades', () {
      fit.setUnits('kg');
      expect(healthValue(HealthMetric.distance, [5230]), '5.23');
      expect(healthUnit(HealthMetric.distance), 'km');
      expect(healthValue(HealthMetric.temperature, [36.64]), '36.6');
      expect(healthUnit(HealthMetric.temperature), '°C');
      fit.setUnits('lb');
      expect(healthUnit(HealthMetric.distance), 'mi');
      expect(healthValue(HealthMetric.temperature, [37]), '98.6');
      expect(healthUnit(HealthMetric.elevation), 'ft');
      expect(healthValue(HealthMetric.elevation, [100]), '328');
    });
  });

  group('Health Connect con tus entrenos', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
    });

    test('los pesajes de otras apps entran una vez y no pisan los tuyos', () {
      final n = DateTime(2026, 10, 20, 8);
      fit.bodyweight.add(BodyweightEntry(n, 80));
      final rows = <List<double>>[
        [n.add(const Duration(minutes: 30)).millisecondsSinceEpoch.toDouble(), 80.02],
        [n.add(const Duration(days: 1)).millisecondsSinceEpoch.toDouble(), 79.6],
        [n.add(const Duration(days: 2)).millisecondsSinceEpoch.toDouble(), 900.0],
      ];
      expect(fit.importWeighIns(rows), isTrue);
      expect(fit.bodyweight.map((b) => b.kg), [80, 79.6]);
      fit.bodyweight.removeLast();
      expect(fit.importWeighIns(rows), isFalse, reason: 'uno que borraste no vuelve');
      expect(fit.bodyweight.length, 1);
    });

    test('external workouts import once, skip short/unknown rows and persist seen ids', () {
      final start = DateTime.now().subtract(const Duration(hours: 2));
      final row = [
        start.millisecondsSinceEpoch.toDouble(),
        start.add(const Duration(minutes: 30)).millisecondsSinceEpoch.toDouble(),
        HealthState.hcWorkoutKinds.indexOf('outdoor-run').toDouble(),
      ];
      expect(fit.importWatchWorkouts([row, row]), 1);
      expect(fit.sessions.single.durationSec, 1800);
      expect(fit.sessions.single.exercises.single.id, 'outdoor-run');
      expect(fit.isWatchImport(fit.sessions.single), isTrue);
      expect(fit.importWatchWorkouts([row]), 0, reason: 'the start minute is deduplicated');

      final short = [row[0], row[0] + 179000, row[2]];
      final unknown = [row[0], row[1], 999.0];
      expect(fit.importWatchWorkouts([short, unknown]), 0);

      fit.hcWorkouts = true;
      final saved = fit.healthJson();
      fit.loadHealth(null);
      expect(fit.hcWorkouts, isFalse);
      fit.loadHealth(saved);
      expect(fit.hcWorkouts, isTrue);
      expect(fit.hcSeenWorkouts, isNotEmpty);
    });

    test('external period records import once and preserve local notes', () {
      final localStart = DateTime(2026, 10, 20);
      final local = fit.addPeriodEntry(
        startDate: localStart,
        endDate: DateTime(2026, 10, 22),
        cycleLength: 27,
        notes: 'Keep my note',
      );
      final records = [
        HealthPeriodRecord(id: 'remote-1', start: DateTime(2026, 10, 1), end: DateTime(2026, 10, 4)),
        HealthPeriodRecord(id: 'remote-copy', start: DateTime(2026, 10, 20), end: DateTime(2026, 10, 23)),
      ];

      expect(fit.importHealthConnectPeriods(records), isTrue);
      expect(fit.periodEntries, hasLength(2));
      final imported = fit.periodEntries.singleWhere((entry) => entry.id == 'hc-period-remote-1');
      expect(imported.startDate, DateTime(2026, 10, 1));
      expect(imported.endDate, DateTime(2026, 10, 3), reason: 'Health Connect end times are exclusive');
      expect(fit.periodEntries.singleWhere((entry) => entry.id == local.id).notes, 'Keep my note');
      expect(fit.importHealthConnectPeriods(records), isFalse);
      expect(fit.periodEntries, hasLength(2));
    });

    test('previously recorded workout heart rates survive serialization', () {
      final end = DateTime(2026, 10, 20, 19);
      final s = LoggedSession(end, 3600, const [])
        ..hrAvg = 145
        ..hrMax = 165;
      final back = LoggedSession.fromJson(s.toJson());
      expect((back.hrAvg, back.hrMax), (145, 165));
    });

    test('workout heart sync and other health settings are retained', () {
      fit.hcWeights = true;
      fit.hcHeart = true;
      fit.hcSeenWeights.add(42);
      final j = fit.healthJson();
      fit.loadHealth(null);
      expect((fit.hcHeart, fit.hcWeights), (false, false));
      fit.loadHealth(j);
      expect((fit.hcHeart, fit.hcWeights), (true, true));
      expect(fit.hcSeenWeights, {42});
      expect(fit.healthJson()['hr'], isTrue);
    });

    test('workout heart imports only in-range samples in the supported BPM range', () {
      final end = DateTime(2026, 10, 20, 19);
      final start = end.subtract(const Duration(hours: 1));
      final rows = <List<double>>[
        [start.subtract(const Duration(milliseconds: 1)).millisecondsSinceEpoch.toDouble(), 220],
        [start.millisecondsSinceEpoch.toDouble(), 120],
        [start.add(const Duration(minutes: 1)).millisecondsSinceEpoch.toDouble(), 150],
        [start.add(const Duration(minutes: 2)).millisecondsSinceEpoch.toDouble(), 165],
        [end.add(const Duration(milliseconds: 1)).millisecondsSinceEpoch.toDouble(), 80],
        [start.add(const Duration(minutes: 5)).millisecondsSinceEpoch.toDouble(), 30],
        [start.add(const Duration(minutes: 6)).millisecondsSinceEpoch.toDouble(), 240],
      ];
      final session = LoggedSession(end, 3600, const []);

      expect(fit.applyWorkoutHeart(session, rows), isTrue);
      expect((session.hrAvg, session.hrMax), (145, 165));

      final tooFew = LoggedSession(end, 3600, const []);
      expect(fit.applyWorkoutHeart(tooFew, rows.sublist(1, 3)), isFalse);
      expect((tooFew.hrAvg, tooFew.hrMax), (null, null));
    });

    test('workout heart opt-in stays off when Health Connect is unavailable', () async {
      expect(await fit.setHcHeart(true), isFalse);
      expect(fit.hcHeart, isFalse);
      expect(fit.healthJson().containsKey('hr'), isFalse);
    });

    test('heart-rate imports are unavailable but saved readings are preserved', () async {
      fit.loadHealth({
        'on': ['restingHr', 'heartRate', 'hrv'],
        'days': {
          'restingHr': {
            '2026-10-20': [58],
          },
          'hrv': {
            '2026-10-20': [42],
          },
        },
      });
      expect(HealthMetric.restingHr.available, isFalse);
      expect(HealthMetric.heartRate.available, isFalse);
      expect(HealthMetric.hrv.available, isTrue);
      expect(await fit.setHealthMetric(HealthMetric.heartRate, true), isFalse);
      expect((fit.healthJson()['days'] as Map)['restingHr'], {
        '2026-10-20': [58.0],
      });
      expect((fit.healthJson()['days'] as Map)['hrv'], {
        '2026-10-20': [42.0],
      });
    });

    test('un entreno guardado en Salud lleva un id fijo y el tipo que toca', () {
      final end = DateTime(2026, 11, 2, 19);
      LoggedExercise ex(String id) => LoggedExercise(id, id, 'legs', [LoggedSet(0, 0, sec: 1200, km: 3)]);
      final lift = LoggedSession(end, 3600, [ex('barbell-squat'), ex('running')]);
      final run = LoggedSession(end, 1800, [ex('running')]);
      final walk = LoggedSession(end, 1800, [ex('treadmill-incline-walk')]);
      expect(fit.healthWorkoutType(lift), 'strength');
      expect(fit.healthWorkoutType(run), 'running');
      expect(fit.healthWorkoutType(walk), 'treadmill');
      expect(fit.healthWorkoutType(LoggedSession(end, 60, const [])), 'strength');
      expect(HealthState.healthWorkoutId(lift), 'jesselicious-${end.millisecondsSinceEpoch}');
      expect(
        HealthState.healthWorkoutId(lift),
        HealthState.healthWorkoutId(run),
        reason: 'mismo final, mismo registro: al reanudarlo se actualiza en vez de duplicarse',
      );
      expect(fit.healthWorkoutNotes(lift), contains(' · '));
    });

    test('#595 each exercise exports to Health Connect with its kind and repetitions', () {
      final end = DateTime(2026, 12, 14, 20);
      LoggedSet set(int reps) => LoggedSet(reps, 100);
      final legs = LoggedSession(end, 3000, [
        LoggedExercise('a', 'Leg Press', 'quads', [set(10), set(10), set(8)]),
        LoggedExercise('b', 'Barbell Front Squat', 'quads', [set(5), set(5)]),
        LoggedExercise('c', 'Lying Leg Curl', 'hamstrings', [set(12)]),
        LoggedExercise('d', 'Romanian Deadlift', 'hamstrings', [set(8), set(8)]),
        LoggedExercise('e', 'Hip Adduction Machine', 'adductors', const []),
        LoggedExercise('f', 'Barbell Seated Calf Raise', 'calves', [LoggedSet(0, 0, left: 12, right: 12)]),
      ]);
      final parts = fit.healthWorkoutSegments(legs);
      expect(parts.map((p) => p['type']), ['legPress', 'squat', 'legCurl', 'deadlift', 'weightlifting']);
      expect(parts.map((p) => p['reps']), [28, 10, 12, 16, 24]);
      expect(parts.first['start'], legs.day.millisecondsSinceEpoch);
      expect(parts.last['end'], end.millisecondsSinceEpoch);
      for (var i = 1; i < parts.length; i++) {
        expect(parts[i]['start'], parts[i - 1]['end'], reason: 'segments touch without overlapping');
      }
      expect((parts[0]['end'] as int) - (parts[0]['start'] as int), 3000 * 1000 * 3 ~/ 9);
      final run = LoggedSession(end, 1800, [
        LoggedExercise('running', 'Running', 'cardio', [LoggedSet(0, 0, sec: 1800)]),
      ]);
      expect(
        fit.healthWorkoutSegments(run),
        isEmpty,
        reason: 'cardio workouts do not contain strength segments',
      );
      expect(fit.healthWorkoutSegments(LoggedSession(end, 60, const [])), isEmpty);
      expect(HealthState.healthSegmentKind('Seated Dumbbell Curl'), 'armCurl');
      expect(HealthState.healthSegmentKind('Bulgarian Split Squat'), 'lunge');
      expect(HealthState.healthSegmentKind('Wide-Grip Lat Pulldown'), 'latPullDown');
      expect(HealthState.healthSegmentKind('Rope Tricep Pushdown'), 'doubleArmTricepsExtension');
      expect(HealthState.healthSegmentKind('Barbell Overhead Press'), 'barbellShoulderPress');
      expect(HealthState.healthSegmentKind('Hamstring Stretch'), 'unknown');
    });

    test('guardar en Salud se recuerda al reabrir', () {
      fit.hcWrite = true;
      final j = fit.healthJson();
      fit.loadHealth(null);
      expect(fit.hcWrite, isFalse);
      fit.loadHealth(j);
      expect(fit.hcWrite, isTrue);
    });
  });

  test('Health Connect exports and deletes nutrition records through the channel', () async {
    const channel = MethodChannel('jesselicious/health');
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return true;
    });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    final record = {'id': 'gymmane-food-f1', 'kcal': 240};
    expect(await HealthMetrics.writeFoods([record]), isTrue);
    expect(await HealthMetrics.deleteFoods(['gymmane-food-f1']), isTrue);
    expect(calls.map((call) => call.method), ['writeFoods', 'deleteFoods']);
    expect((calls.first.arguments as Map)['foods'], [record]);
    expect((calls.last.arguments as Map)['ids'], ['gymmane-food-f1']);
  }, skip: !onMobile);

  test('Health Connect-imported period records are not shared back', () async {
    fit.hcPeriodsWrite = true;
    final imported = PeriodEntry(
      id: 'hc-period-source-record',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 4),
    );

    expect(await fit.sharePeriodEntry(imported), isFalse);
  });

  testWidgets('health dashboard shows period history and opens its log', (tester) async {
    fit.periodTrackingEnabled = true;
    final start = DateTime.now().subtract(const Duration(days: 3));
    fit.addPeriodEntry(
      startDate: start.subtract(const Duration(days: 28)),
      endDate: start.subtract(const Duration(days: 24)),
    );
    fit.addPeriodEntry(startDate: start, endDate: start.add(const Duration(days: 2)));
    fit.periodDayLogs.add(
      PeriodDayLog(id: 'health-summary-day', date: start, painLevel: 2, symptoms: const ['cramps']),
    );
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(body: HealthScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(t.periodTracking), findsOneWidget);
    expect(find.byKey(const ValueKey('period-health-summary-card')), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.text('1'), findsWidgets);
    expect(find.text(t.periodDays(28)), findsOneWidget);
    expect(find.byKey(const ValueKey('period-health-evidence')), findsOneWidget);
    expect(find.byKey(const ValueKey('period-daily-comparison-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('period-daily-comparison-chart')), findsOneWidget);
    final sevenDays = find.text(t.days7);
    await tester.ensureVisible(sevenDays);
    await tester.tap(sevenDays);
    await tester.pump();
    expect(find.byKey(const ValueKey('period-daily-window-toggle')), findsOneWidget);
    final periodLink = find.text(t.periodTracking);
    await tester.ensureVisible(periodLink);
    await tester.tap(periodLink);
    expect(fit.route, 'period');
  });

  testWidgets('health picker excludes heart-rate imports but keeps other options', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) =>
                TextButton(onPressed: () => showHealthPicker(context), child: const Text('Open health')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open health'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Resting heart rate'), findsNothing);
    expect(find.text('Average heart rate'), findsNothing);
    expect(find.text('Heart rate from your watch'), findsNothing);
    expect(find.text('Heart rate variability'), findsOneWidget);
  });
}
