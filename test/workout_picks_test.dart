import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  setUp(() {
    fit.sessions.clear();
    fit.favorites.clear();
    fit.sessionPicks.clear();
    fit.selectedMuscles.clear();
    fit.route = 'home';
  });

  tearDown(() {
    fit.sessions.clear();
    fit.route = 'home';
  });

  test('muscle picks prioritize favorites and recently trained exercises', () {
    final chest = fit
        .getFilteredExercises(const ['chest'])
        .where((exercise) => exercise.primary == 'chest' && fit.suggests(exercise.id))
        .toList();
    expect(chest.length, greaterThan(6));

    final favorite = chest.last;
    final recent = chest[chest.length - 2];
    fit.favorites[favorite.id] = true;
    fit.sessions.add(
      LoggedSession(DateTime.now(), 1800, [
        LoggedExercise(recent.id, recent.name, recent.primary, [LoggedSet(8, 60)]),
      ]),
    );

    fit.startWorkout();
    fit.toggleMuscle('chest');
    fit.trainContinue();

    expect(fit.sessionPicks.first, favorite.id);
    expect(fit.sessionPicks, contains(recent.id));
  });

  test('unfiltered exercise browsing starts with recent exercises and favorites', () {
    final recent = fit.allExercises.first;
    final favorite = fit.allExercises.firstWhere((exercise) => exercise.id != recent.id);
    fit.sessions.add(
      LoggedSession(DateTime.now(), 1800, [
        LoggedExercise(recent.id, recent.name, recent.primary, [LoggedSet(8, 60)]),
      ]),
    );
    fit.favorites[favorite.id] = true;

    fit.startPicking();

    expect(fit.reviewExercises().take(2).map((exercise) => exercise.id), [recent.id, favorite.id]);
  });
}