import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/app/jesselicious_app.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/weekly_debrief.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/coaching_evidence_sheet.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/screens/weekly_debrief_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.onboarded = true;
    setAppLanguage('en');
  });

  test('empty debrief mirrors weekly totals without fabricating insights', () {
    final debrief = WeeklyDebrief.fromState(fit);
    expect(debrief.hasData, isFalse);
    expect(debrief.sessions, 0);
    expect(debrief.trainingDays, 0);
    expect(debrief.sets, 0);
    expect(debrief.volumeKg, 0);
    expect(debrief.goalPct, 0);
    expect(debrief.insights, isEmpty);
  });

  test('debrief reuses the same weekly metrics and ranked insight objects', () {
    final exercise = fit.matchExerciseByName('Barbell Squat')!;
    fit.sessions.add(
      LoggedSession(DateTime.now(), 600, [
        LoggedExercise(exercise.id, exercise.name, exercise.primary, [LoggedSet(5, 60), LoggedSet(5, 65)]),
      ]),
    );
    final debrief = WeeklyDebrief.fromState(fit);
    expect(debrief.hasData, isTrue);
    expect(debrief.sessions, fit.sessionsThisWeek);
    expect(debrief.trainingDays, fit.daysDoneThisWeek);
    expect(debrief.sets, fit.weekSetCount);
    expect(debrief.volumeKg, fit.volumeThisWeekKg);
    expect(debrief.goalPct, fit.goalPct);
    expect(debrief.insights, fit.weekInsights);
  });

  Future<void> openDebrief(WidgetTester tester) async {
    await tester.pumpWidget(const JesseliciousApp());
    fit.resetRoute('home');
    await tester.pump(const Duration(seconds: 1));
    final context = tester.element(find.byType(Scaffold).first);
    showWeeklyDebriefSheet(context);
    await tester.pumpAndSettle();
  }

  testWidgets('empty debrief explains that no workout exists', (tester) async {
    await openDebrief(tester);
    expect(find.text('Weekly coaching debrief'), findsOneWidget);
    expect(find.text(t.noHistory), findsOneWidget);
    expect(find.byKey(const ValueKey('debrief-draft')), findsNothing);
  });

  testWidgets('populated debrief can open a draft without mutating routines', (tester) async {
    final exercise = fit.matchExerciseByName('Barbell Squat')!;
    fit.sessions.add(
      LoggedSession(DateTime.now(), 600, [
        LoggedExercise(exercise.id, exercise.name, exercise.primary, [LoggedSet(5, 60)]),
      ]),
    );
    await openDebrief(tester);
    expect(find.byKey(const ValueKey('debrief-history')), findsOneWidget);
    expect(find.byKey(const ValueKey('debrief-draft')), findsOneWidget);
    expect(fit.routines, isEmpty);
    await tester.tap(find.byKey(const ValueKey('debrief-draft')));
    await tester.pumpAndSettle();
    expect(find.text('Draft routine'), findsNothing);
    expect(find.text(t.newRoutine), findsOneWidget);
    expect(fit.routines, isEmpty);
  });

  testWidgets('coaching evidence shows reviewed provenance and limitations', (tester) async {
    await tester.pumpWidget(const JesseliciousApp());
    fit.resetRoute('home');
    await tester.pump(const Duration(seconds: 1));
    final context = tester.element(find.byType(Scaffold).first);

    showCoachingEvidenceSheet(context, 'load');
    await tester.pumpAndSettle();

    expect(find.text(t.coachingEvidenceTitle), findsOneWidget);
    expect(find.text('Progression Models in Resistance Training for Healthy Adults'), findsOneWidget);
    expect(find.textContaining('not a diagnosis'), findsOneWidget);
    expect(find.byKey(const ValueKey('open-evidence-acsm-progression-2009')), findsOneWidget);
  });
}
