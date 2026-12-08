import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/app/jesselicious_app.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app renders its home screen', (tester) async {
    fit.resetAllData();
    fit.onboarded = true;
    fit.route = 'home';

    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
  });
}
