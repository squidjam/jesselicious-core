import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/profile.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  test('both and none persist independently of the body variant', () {
    for (final gender in ['both', 'none']) {
      final profile = Profile(gender: gender, bodyVariant: 'b');
      final restored = Profile.fromJson(profile.toJson());
      expect(restored.gender, gender);
      expect(restored.bodyVariant, 'b');
    }
  });

  test('legacy neither normalizes to none', () {
    expect(Profile.fromJson({'gender': 'neither'}).gender, 'none');
  });

  test('calculator estimates are invariant across gender choices', () {
    final state = FitState();
    state.calActivity = 1;
    final calories = <int>[];
    final bodyFat = <double>[];
    final dots = <double>[];
    final wilks = <double>[];
    final ffmi = <int>[];

    for (final gender in ['male', 'female', 'both', 'none']) {
      state.setCalGender(gender);
      state.setBfGender(gender);
      state.setDotsGender(gender);
      state.setFfmiGender(gender);
      calories.add(state.tdee);
      bodyFat.add(state.bfVal);
      dots.add(state.dotsScore);
      wilks.add(state.wilksScore);
      ffmi.add(state.ffmiLevel);
    }

    expect(calories.toSet(), hasLength(1));
    expect(bodyFat.toSet(), hasLength(1));
    expect(dots.toSet(), hasLength(1));
    expect(wilks.toSet(), hasLength(1));
    expect(ffmi.toSet(), hasLength(1));
  });

  test('default mineral targets are goal based and gender neutral', () {
    final state = FitState();
    for (final gender in ['male', 'female', 'both', 'none']) {
      state.profile.gender = gender;
      expect(state.ironGoal(state.activeGoals), 13);
      expect(state.potassiumGoal(state.activeGoals), 3000);
    }
  });
}
