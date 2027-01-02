import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/screens/about_screen.dart';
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
  });

  testWidgets('about page retains Jesselicious identity and local information', (tester) async {
    setAppLanguage('en');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: AboutScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jesselicious'), findsOneWidget);
    expect(find.text(t.aboutBlurb), findsOneWidget);
    expect(find.text(t.aboutMedicalDevice), findsOneWidget);
    expect(find.text(t.aboutMedicalDeviceWhy), findsOneWidget);
    expect(find.text(t.whatsInside), findsOneWidget);
    expect(find.text('ko-fi.com/inlitx'), findsOneWidget);
  });
}
