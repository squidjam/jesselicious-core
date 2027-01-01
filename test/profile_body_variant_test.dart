import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/profile.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  test('legacy profiles keep their previous artwork by gender', () {
    expect(Profile(gender: 'female').bodyVariant, 'a');
    expect(Profile().bodyVariant, 'a');
    expect(Profile(gender: 'male').bodyVariant, 'c');
    expect(Profile(gender: 'neither').bodyVariant, 'b');
    expect(Profile(gender: 'both').bodyVariant, 'b');
    expect(Profile(gender: 'none').bodyVariant, 'b');
    expect(Profile.fromJson({'gender': 'female'}).bodyVariant, 'a');
    expect(Profile.fromJson({'gender': 'male'}).bodyVariant, 'c');
    expect(Profile.fromJson({'gender': 'other'}).bodyVariant, 'b');
    expect(Profile.fromJson({'sex': 'female'}).gender, 'female');
    expect(Profile.fromJson({}).gender, 'female');
  });

  test('explicit variants round trip independently of gender', () {
    for (final variant in ['a', 'b', 'c', 'd']) {
      final profile = Profile(gender: 'female', bodyVariant: variant);
      profile.gender = 'male';
      final restored = Profile.fromJson(profile.toJson());
      expect(restored.bodyVariant, variant);
      expect(restored.gender, 'male');
      expect(profile.toJson().containsKey('sex'), isFalse);
    }
  });

  test('profile updates persist variant without seeding calculator gender', () {
    final state = FitState();
    state.updateProfile(gender: 'female', bodyVariant: 'b');
    expect(state.profile.bodyVariant, 'b');
    expect(state.profile.gender, 'female');
    final compatibilityGender = state.calGender;
    state.updateProfile(gender: 'male');
    expect(state.profile.bodyVariant, 'b');
    expect(state.calGender, compatibilityGender);
    state.updateProfile(bodyVariant: 'd');
    expect(state.profile.bodyVariant, 'd');
    expect(Profile.fromJson(state.profile.toJson()).bodyVariant, 'd');
  });
}
