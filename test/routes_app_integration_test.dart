import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/app/jesselicious_app.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    setAppLanguage('en');
    fit.onboarded = true;
    fit.sessions.clear();
    fit.savedRoutes.clear();
    fit.viewedSavedRouteId = null;
    fit.resetRoute('home');
  });

  testWidgets('History opens the route catalog from its route action', (tester) async {
    fit.route = 'history';

    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.bySemanticsLabel(t.routesTitle).first);
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(t.routeLibraryEmpty), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
