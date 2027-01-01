import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/home_screen.dart';
import 'package:jesselicious/screens/recap_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    setAppLanguage('en');
  });

  tearDown(() => fit.persistNow());

  testWidgets('recap screen can render an empty annual recap', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: RecapScreen(year: 2026)));
    await tester.pump(const Duration(seconds: 2));

    expect(find.text(t.recapEmpty('2026')), findsOneWidget);
  });

  testWidgets('home does not show the removed festive shortcut', (tester) async {
    fit.nutritionBeta = false;
    fit.sessions.add(LoggedSession(DateTime(2026, 5, 1), 1800, const []));
    final now = DateTime(2026, 12, 1);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: HomeScreen(now: () => now)),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    expect(find.byKey(const ValueKey('home-year-recap')), findsNothing);
    expect(find.image(const AssetImage('assets/seasonal/santa_hat.webp')), findsNothing);
  });
}
