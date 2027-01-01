import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/app/jesselicious_app.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/screens/session_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/progress_reminder.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/widgets/auto_backup_sheet.dart';
import 'package:jesselicious/widgets/liquid_notch.dart';
import 'package:jesselicious/widgets/sheet_page.dart';
import 'package:jesselicious/widgets/ui_kit.dart';
import 'package:jesselicious/widgets/widget_glass_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    ProgressReminder.instance.enabled = false;
    setAppLanguage('de');
    fit.onboarded = true;
    fit.session = null;
    fit.sessions.clear();
    fit.awards.clear();
    fit.pendingAwards.clear();
    fit.resetRoute('home');
  });

  void phone(WidgetTester tester, Size size, {double top = 20, double bottom = 0}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.viewPadding = FakeViewPadding(top: top, bottom: bottom);
    tester.view.padding = FakeViewPadding(top: top, bottom: bottom);
    addTearDown(tester.view.reset);
  }

  testWidgets('the backup sheet fits and reaches its last button on a small phone', (tester) async {
    phone(tester, const Size(375, 667));
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump();
    showAutoBackupSheet(tester.element(find.byType(Scaffold).first));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    final done = find.descendant(of: find.byType(AppSheet), matching: find.byType(PrimaryButton));
    await tester.ensureVisible(done);
    await tester.pump();
    expect(tester.getBottomLeft(done).dy, lessThanOrEqualTo(667));
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('leaving a workout never paints an empty session', (tester) async {
    await tester.pumpWidget(const JesseliciousApp());
    fit.pushRoute('session');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SessionScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    fit.resetRoute('home');
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('pages with a panel run to the bottom edge of an iPhone', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    phone(tester, const Size(402, 874), top: 62, bottom: 34);
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump();
    for (final route in ['history', 'awards', 'passes']) {
      fit.resetRoute('home');
      fit.pushRoute(route);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getBottomLeft(find.byType(SheetPage)).dy, 874, reason: route);
    }
    fit.resetRoute('home');
    await tester.pump(const Duration(seconds: 3));
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('without a notch the notice comes from above the screen', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    phone(tester, const Size(375, 667));
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox.expand())));
    showNotchToast(tester.element(find.byType(SizedBox).first), 'Jesselicious', sound: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    final notch = tester.widget<LiquidNotch>(find.byType(LiquidNotch));
    expect(notch.sourceRect.bottom, lessThanOrEqualTo(0));
    expect(tester.getTopLeft(find.text('Jesselicious')).dy, greaterThan(20));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a long notice fits with large text', (tester) async {
    phone(tester, const Size(375, 667));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox.expand())));
    showNotchToast(tester.element(find.byType(SizedBox).first), t.pinByHand,
        subtitle: t.pinIos, icon: Icons.add, sound: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 12));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('the glass widgets steps open on iPhone', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    phone(tester, const Size(375, 667));
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump();
    showWidgetGlassSheet(tester.element(find.byType(Scaffold).first));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(t.widgetGlassIosStep2), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 3));
    debugDefaultTargetPlatformOverride = null;
  });
}
