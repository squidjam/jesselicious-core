import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/app/jesselicious_app.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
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