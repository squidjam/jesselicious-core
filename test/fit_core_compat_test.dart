import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.detailedMuscles.load(null);
  });

  tearDown(() {
    fit.detailedMuscles.load(null);
    fit.persistNow();
  });

  test('FitCore exposes the pinned side hook and detailed-target accessors', () {
    expect(fit.sessionSided('EIeI8Vf'), isNull);
    expect(fit.pickSided, isNull);

    fit.setDetailedTargets('EIeI8Vf', (
      targets: ['muscle:pectoralis-major'],
      labels: const {},
      inherit: false,
    ));

    expect(fit.detailedTargetsOf('EIeI8Vf'), ['muscle:pectoralis-major']);
    expect(fit.hasDetailedOverride('EIeI8Vf'), isTrue);
  });
}
