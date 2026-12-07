import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/profile.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  test('both and none persist independently of the body variant', () {
    for (final sex in ['both', 'none']) {
      final profile = Profile(sex: sex, bodyVariant: 'b');
      final restored = Profile.fromJson(profile.toJson());
      expect(restored.sex, sex);
      expect(restored.bodyVariant, 'b');
    }
  });

  test('legacy neither normalizes to none', () {
    expect(Profile.fromJson({'sex': 'neither'}).sex, 'none');
  });

  test('calculator estimates are invariant across gender choices', () {
    final state = FitState();
    state.calActivity = 1;
    final calories = <int>[];
    final bodyFat = <double>[];
    final dots = <double>[];
    final wilks = <double>[];
    final ffmi = <int>[];

    for (final sex in ['male', 'female', 'both', 'none']) {
      state.setCalSex(sex);
      state.setBfSex(sex);
      state.setDotsSex(sex);
      state.setFfmiSex(sex);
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
    for (final sex in ['male', 'female', 'both', 'none']) {
      state.profile.sex = sex;
      expect(state.ironGoal(state.activeGoals), 13);
      expect(state.potassiumGoal(state.activeGoals), 3000);
    }
  });
}
