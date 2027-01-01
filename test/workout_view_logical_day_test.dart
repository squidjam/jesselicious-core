import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/app/jesselicious_app.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart' as day_clock;
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    day_clock.dayCutoffHour = 0;
    fit.resetAllData();
    fit.onboarded = true;
    setAppLanguage('en');
  });

  tearDown(() {
    fit.saveAndExit();
    fit.sessions.clear();
    day_clock.dayCutoffHour = 0;
  });

  testWidgets('workout detail labels the logical session day', (tester) async {
    day_clock.dayCutoffHour = 6;
    final end = DateTime(2026, 12, 30, 2, 16);
    final session = LoggedSession(end, 60, [
      LoggedExercise('EIeI8Vf', 'Barbell Bench Press', 'chest', [LoggedSet(5, 60)]),
    ]);
    fit.sessions.add(session);
    fit.openWorkout(session);

    await tester.pumpWidget(const JesseliciousApp());
    await tester.pumpAndSettle();

    expect(find.text(t.longDate(session.dayKey).toUpperCase()), findsOneWidget);
  });
}