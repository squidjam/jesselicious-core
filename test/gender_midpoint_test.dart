import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/profile.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  test('neither persists independently of the body variant', () {
    final profile = Profile(sex: 'neither', bodyVariant: 'b');
    final restored = Profile.fromJson(profile.toJson());
    expect(restored.sex, 'neither');
    expect(restored.bodyVariant, 'b');
  });

  test('calculator estimates use the midpoint of both formulas', () {
    final state = FitState();
    state.calActivity = 1;
    state.calSex = 'male';
    final maleCalories = state.tdee;
    state.calSex = 'female';
    final femaleCalories = state.tdee;
    state.calSex = 'neither';
    expect(state.tdee, (maleCalories + femaleCalories) / 2);

    state.bfSex = 'male';
    final maleFat = state.bfVal;
    state.bfSex = 'female';
    final femaleFat = state.bfVal;
    state.bfSex = 'neither';
    expect(state.bfVal, closeTo((maleFat + femaleFat) / 2, 0.1));

    state.dotsSex = 'male';
    final maleDots = state.dotsScore;
    final maleWilks = state.wilksScore;
    state.dotsSex = 'female';
    final femaleDots = state.dotsScore;
    final femaleWilks = state.wilksScore;
    state.dotsSex = 'neither';
    expect(state.dotsScore, closeTo((maleDots + femaleDots) / 2, 0.1));
    expect(state.wilksScore, closeTo((maleWilks + femaleWilks) / 2, 0.1));
  });

  test('default mineral targets are midpoint values', () {
    final state = FitState();
    state.profile.sex = 'neither';
    expect(state.ironGoal(state.activeGoals), 13);
    expect(state.potassiumGoal(state.activeGoals), 3000);
  });
}
