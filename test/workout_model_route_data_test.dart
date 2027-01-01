import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
  });

  test('logged-set power survives JSON round-trip and remains optional', () {
    final powered = LoggedSet(0, 0, sec: 60, km: 1.5, watts: 280);
    final restored = LoggedSet.fromJson(powered.toJson());

    expect(powered.toJson()['p'], 280);
    expect(restored.watts, 280);
    expect(LoggedSet.fromJson({'r': 0, 'w': 0}).watts, isNull);
  });

  test('workout-set edits and duplication preserve power', () {
    final exercise = LoggedExercise('bike', 'Bike', 'cardio', [
      LoggedSet(0, 0, sec: 60, km: 1.5, watts: 280),
    ]);
    fit.setLoggedReps(exercise, 0, 5);
    expect(exercise.sets.first.watts, 280);

    fit.addLoggedSet(exercise);
    expect(exercise.sets.last.watts, 280);

    fit.setAllWarmup(LoggedSession(DateTime(2026, 12, 30), 120, [exercise]), true);
    expect(exercise.sets.map((set) => set.watts), [280, 280]);
  });
}
