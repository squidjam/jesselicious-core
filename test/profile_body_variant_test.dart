import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/profile.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  test('legacy profiles keep their previous artwork by sex', () {
    expect(Profile(sex: 'female').bodyVariant, 'a');
    expect(Profile().bodyVariant, 'c');
    expect(Profile(sex: 'male').bodyVariant, 'c');
    expect(Profile(sex: 'neither').bodyVariant, 'b');
    expect(Profile(sex: 'both').bodyVariant, 'b');
    expect(Profile(sex: 'none').bodyVariant, 'b');
    expect(Profile.fromJson({'sex': 'female'}).bodyVariant, 'a');
    expect(Profile.fromJson({'sex': 'male'}).bodyVariant, 'c');
    expect(Profile.fromJson({'sex': 'other'}).bodyVariant, 'b');
  });

  test('explicit variants round trip independently of gender', () {
    for (final variant in ['a', 'b', 'c', 'd']) {
      final profile = Profile(sex: 'female', bodyVariant: variant);
      profile.sex = 'male';
      final restored = Profile.fromJson(profile.toJson());
      expect(restored.bodyVariant, variant);
      expect(restored.sex, 'male');
    }
  });

  test('profile updates persist variant without seeding calculator gender', () {
    final state = FitState();
    state.updateProfile(sex: 'female', bodyVariant: 'b');
    expect(state.profile.bodyVariant, 'b');
    expect(state.profile.sex, 'female');
    final compatibilitySex = state.calSex;
    state.updateProfile(sex: 'male');
    expect(state.profile.bodyVariant, 'b');
    expect(state.calSex, compatibilitySex);
    state.updateProfile(bodyVariant: 'd');
    expect(state.profile.bodyVariant, 'd');
    expect(Profile.fromJson(state.profile.toJson()).bodyVariant, 'd');
  });
}
