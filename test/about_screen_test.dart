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

  test('privacy copy scopes offline use and connected features', () {
    setAppLanguage('en');

    expect(t.fullyOffline, 'Offline-ready');
    expect(t.fullyOfflineWhy, contains('off until you enable'));
    expect(t.stepsInfoLocal, contains('does not send it'));
    expect(t.onboardingFoodPrivacyWhy, contains('unknown barcode'));
    expect(t.scannerLookupBody, contains('outside Jesselicious'));
    expect(t.scannerCameraLocal, contains('nothing is sent unless you allow it'));
    expect(t.nutritionAboutLocal, contains('separate choices'));
    expect(t.aiIntro, contains('Connected AI is always opt-in'));
  });

  test('medical-device disclaimer is translated for every supported language', () {
    final englishDisclaimer = lookupAppLocalizations(const Locale('en')).aboutMedicalDevice;

    for (final locale in AppLocalizations.supportedLocales) {
      final disclaimer = lookupAppLocalizations(locale).aboutMedicalDevice;
      if (locale.languageCode == 'en') {
        expect(disclaimer, englishDisclaimer);
      } else {
        expect(
          disclaimer,
          isNot(englishDisclaimer),
          reason: 'Missing localized medical-device disclaimer for $locale',
        );
      }
    }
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
    expect(find.text(t.aboutBlurb), findsNothing);
    expect(find.text('made with love by squidjam'), findsOneWidget);
    expect(find.text('source code'), findsOneWidget);
    expect(find.text('based on GymMane by InlitX'), findsOneWidget);
    expect(find.text(t.aboutMedicalDevice), findsOneWidget);
    expect(find.text(t.aboutMedicalDeviceWhy), findsOneWidget);
    expect(find.text(t.whatsInside), findsOneWidget);
    expect(find.text('ko-fi.com/inlitx'), findsNothing);
  });
}
