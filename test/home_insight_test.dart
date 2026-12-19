import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/app/desktop.dart';
import 'package:jesselicious/app/jesselicious_app.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/widgets/ruler_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.onboarded = true;
    fit.resetRoute('home');
    setAppLanguage('en');
  });

  testWidgets('hides the insight without sufficient history', (tester) async {
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('home-insight')), findsNothing);
  });

  for (final (name, size, desktop, trackersEnabled) in [
    ('mobile with optional trackers disabled', const Size(390, 844), false, false),
    ('mobile with optional trackers enabled', const Size(390, 844), false, true),
    ('desktop with optional trackers enabled', const Size(1280, 900), true, true),
  ]) {
    testWidgets('opens weight logging on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      DesktopScope.forceWide = desktop;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(() => DesktopScope.forceWide = false);
      fit.moodTrackingEnabled = trackersEnabled;
      fit.periodTrackingEnabled = trackersEnabled;
      await tester.pumpWidget(const JesseliciousApp());
      await tester.pump(const Duration(seconds: 1));

      final weight = find.byKey(const ValueKey('home-log-weight'));
      expect(weight, findsOneWidget);
      expect(find.byKey(const ValueKey('home-log-mood')), trackersEnabled ? findsOneWidget : findsNothing);
      expect(find.byKey(const ValueKey('home-log-period')), trackersEnabled ? findsOneWidget : findsNothing);
      await tester.ensureVisible(weight);
      await tester.tap(weight);
      await tester.pumpAndSettle();
      expect(find.byType(RulerPicker), findsOneWidget);
      expect(find.text('Read from a Bluetooth scale'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 4));
    });
  }

  Future<void> checkInsight(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final exercise = fit.allExercises.firstWhere(
        (exercise) => exercise.primary == 'quads' && fit.modeOf(exercise.id).isEmpty && !fit.isAssisted(exercise.id));
    for (final days in [40, 30]) {
      fit.sessions.add(LoggedSession(DateTime.now().subtract(Duration(days: days)), 600, [
        LoggedExercise(exercise.id, exercise.name, 'quads', [LoggedSet(5, 60)]),
      ]));
    }
    final insight = fit.homeInsight;
    expect(insight, isNotNull);
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('home-insight')), findsOneWidget);
    expect(find.text(insight!.text), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('home-insight')));
    await tester.tap(find.byKey(const ValueKey('home-insight')));
    await tester.pumpAndSettle();
    expect(fit.route, 'home');
    expect(find.text('Weekly coaching debrief'), findsOneWidget);
  }

  testWidgets('shows one insight and opens debrief on mobile', (tester) async {
    await checkInsight(tester, const Size(390, 844));
  });

  testWidgets('shows one insight and opens debrief on desktop', (tester) async {
    await checkInsight(tester, const Size(1280, 900));
  });
}