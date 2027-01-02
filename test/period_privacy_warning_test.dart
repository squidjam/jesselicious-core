import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/screens/settings_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/dialogs.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    setAppLanguage('en');
  });

  Widget host(Widget child, {double textScale = 1}) => MaterialApp(
    theme: AppTheme.dark,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(body: child),
    ),
  );

  testWidgets('period tracking warning requires an explicit confirmation', (tester) async {
    var accepted = true;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => accepted = await askPeriodTrackingPrivacyWarning(context),
            child: const Text('Enable period tracking'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Enable period tracking'));
    await tester.pumpAndSettle();
    expect(find.text(t.periodTrackingPrivacyTitle), findsOneWidget);
    expect(find.text(t.periodTrackingPrivacyBody), findsOneWidget);
    await tester.tap(find.text(t.cancel));
    await tester.pumpAndSettle();

    expect(accepted, isFalse);
  });

  testWidgets('Health Connect write warning explains the share before continuing', (tester) async {
    var accepted = false;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => accepted = await askPeriodHealthConnectWriteWarning(context),
            child: const Text('Enable Health Connect writes'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Enable Health Connect writes'));
    await tester.pumpAndSettle();
    expect(find.text(t.periodHealthConnectWriteWarningTitle), findsOneWidget);
    expect(find.text(t.periodHealthConnectWriteWarningBody), findsOneWidget);
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();

    expect(accepted, isTrue);
  });

  testWidgets('Beta settings exposes period controls without coupling other features', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(host(const SettingsScreen(section: 'beta'), textScale: 2));
    await tester.pumpAndSettle();

    expect(find.text(t.periodTracking), findsOneWidget);
    expect(find.bySemanticsLabel(t.periodTracking), findsOneWidget);
    expect(find.text(t.moodTracking), findsOneWidget);
    expect(fit.periodTrackingEnabled, isFalse);

    final periodTracking = find.text(t.periodTracking);
    await tester.ensureVisible(periodTracking);
    await tester.tap(periodTracking);
    await tester.pumpAndSettle();
    expect(find.text(t.periodTrackingPrivacyTitle), findsOneWidget);
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    expect(fit.periodTrackingEnabled, isTrue);
    await tester.pumpWidget(host(const SettingsScreen(section: 'beta')));
    await tester.pumpAndSettle();
    expect(find.text(t.periodLogTitle), findsOneWidget);
    expect(find.bySemanticsLabel(t.periodLogTitle), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 401));
    semantics.dispose();
  });
}
