import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart' as day_clock;
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/strava_sheet.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/ui_kit.dart' show SheetScroll;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    day_clock.dayCutoffHour = 0;
    fit.resetAllData();
    setAppLanguage('en');
  });

  tearDown(() {
    fit.saveAndExit();
    fit.sessions.clear();
    day_clock.dayCutoffHour = 0;
  });

  testWidgets('Strava groups and labels early sessions by logical day', (tester) async {
    day_clock.dayCutoffHour = 6;
    final end = DateTime(2026, 12, 30, 2, 16);
    final session = LoggedSession(end, 60, [
      LoggedExercise('EIeI8Vf', 'Barbell Bench Press', 'chest', [LoggedSet(5, 60)]),
    ]);
    fit.sessions.add(session);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(onPressed: () => showStravaSheet(context), child: const Text('Open Strava')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open Strava'));
    await tester.pumpAndSettle();

    expect(find.text(t.longDate(session.dayKey)), findsOneWidget);
    expect(find.byType(SheetScroll), findsOneWidget);
  });
}