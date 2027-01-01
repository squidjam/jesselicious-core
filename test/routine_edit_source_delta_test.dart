import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/screens/routine_edit_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/body_map.dart';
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

  tearDown(() {
    if (fit.activeRoutineId != null) fit.closeRoutineEdit();
    fit.persistNow();
  });

  Future<void> pumpEditor(WidgetTester tester, String id) async {
    fit.openRoutine(id);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: AnimatedBuilder(
          animation: fit,
          builder: (_, _) => const Scaffold(body: RoutineEditScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('routine editor exposes its collapsed muscle summary', (tester) async {
    final id = fit.createRoutine('Body map');
    fit.toggleRoutineExercise(id, 'EIeI8Vf');
    await pumpEditor(tester, id);

    final trigger = find.text(t.muscleMap);
    expect(trigger, findsOneWidget);
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(find.byType(MiniBody), findsOneWidget);
  });

  testWidgets('alternate exercise picker can search the full catalog', (tester) async {
    final id = fit.createRoutine('Alternatives');
    fit.toggleRoutineExercise(id, 'EIeI8Vf');
    await pumpEditor(tester, id);
    final exercise = fit.exerciseById('EIeI8Vf')!;
    await tester.ensureVisible(find.text(exercise.name).first);
    await tester.tap(find.text(exercise.name).first);
    await tester.pumpAndSettle();

    final trigger = find.text(t.altsTitle);
    expect(trigger, findsOneWidget);
    await tester.ensureVisible(trigger);
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(find.text(t.searchAllExercises), findsOneWidget);

    final searchAll = find.text(t.searchAllExercises);
    await tester.ensureVisible(searchAll);
    await tester.tap(searchAll);
    await tester.pumpAndSettle();
    expect(find.text(t.circuitPickExercise), findsNothing);
  });
}
