import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart' show dayCutoffHour, todayDate;
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  setUp(() {
    fit.sessions.clear();
    fit.bodyweight.clear();
    fit.route = 'home';
    dayCutoffHour = 0;
  });

  tearDown(() => dayCutoffHour = 0);

  test('strength-to-weight uses logical today for bodyweight lookup', () {
    final now = DateTime.now();
    dayCutoffHour = now.hour < 23 ? now.hour + 1 : 23;
    final today = todayDate();
    fit.bodyweight
      ..add(BodyweightEntry(DateTime(today.year, today.month, today.day - 1, 12), 60))
      ..add(BodyweightEntry(DateTime(today.year, today.month, today.day, 0, 1), 70));

    final id = fit.matchExerciseByName('Bench Press')!.id;
    fit.sessions.add(
      LoggedSession(DateTime.now(), 0, [
        LoggedExercise(id, 'Bench Press', 'chest', [LoggedSet(1, 120)]),
      ]),
    );

    final record = fit.exerciseRecord(id)!;
    final expected = (record.oneRm / 60 * 100).round() / 100;
    expect(fit.strengthToWeight(id, record), closeTo(expected, 0.01));
  });

  test('a single non-lift session heading uses its exercise name', () {
    final exercise = fit.allExercises.firstWhere((exercise) => fit.isCardio(exercise.id));
    final session = LoggedSession(DateTime.now(), 0, [
      LoggedExercise(exercise.id, exercise.name, exercise.primary, []),
    ]);

    expect(fit.sessionHeading(session), t.catalogName(exercise.id, exercise.name));
  });

  test('workout text formats the logical session day', () {
    dayCutoffHour = 2;
    final session = LoggedSession(DateTime(2026, 12, 29, 1, 30), 0, [
      LoggedExercise('sample', 'Sample', 'chest', []),
    ]);

    expect(fit.workoutText(session).split('\n').first, t.longDate(session.dayKey));
  });
}