import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/app/jesselicious_app.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/routine_draft.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/widgets/ui_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Set<RoutineDraftIssue> validate(RoutineDraft draft) => draft.validate(
    exerciseExists: (id) => id == 'available' || id == 'unavailable',
    equipmentAvailable: (id) => id == 'available',
  );

  test('accepts a complete draft with available equipment', () {
    const draft = RoutineDraft(
      name: 'Full body',
      exercises: [RoutineDraftExercise(id: 'available', sets: 3)],
    );
    expect(validate(draft), isEmpty);
  });

  test('reports missing names, exercises, references, equipment, duplicates and set limits', () {
    expect(validate(const RoutineDraft(name: ' ', exercises: [])), {
      RoutineDraftIssue.emptyName,
      RoutineDraftIssue.emptyExercises,
    });
    const draft = RoutineDraft(
      name: 'Draft',
      exercises: [
        RoutineDraftExercise(id: 'missing', sets: 0),
        RoutineDraftExercise(id: 'unavailable', sets: 13),
        RoutineDraftExercise(id: 'unavailable', sets: 1),
      ],
    );
    expect(validate(draft), {
      RoutineDraftIssue.unknownExercise,
      RoutineDraftIssue.unavailableEquipment,
      RoutineDraftIssue.invalidSets,
      RoutineDraftIssue.duplicateExercise,
    });
  });

  test('saving validates before mutation and persists an approved draft', () async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    final exercise = fit.allExercises.firstWhere((item) => fit.fitsHere(item));
    const invalid = RoutineDraft(
      name: 'Invalid',
      exercises: [RoutineDraftExercise(id: 'missing', sets: 3)],
    );
    expect(fit.saveRoutineDraft(invalid), isNull);
    expect(fit.routines, isEmpty);

    final draft = RoutineDraft(
      name: 'Draft',
      exercises: [RoutineDraftExercise(id: exercise.id, sets: 4)],
    );
    expect(fit.routines, isEmpty);
    final id = fit.saveRoutineDraft(draft)!;
    final routine = fit.routines.single;
    expect(routine.id, id);
    expect(routine.exerciseIds, [exercise.id]);
    expect(fit.routineSets(routine, exercise.id), 4);
    fit.persistNow();
    fit.loadFromStore();
    expect(fit.routines.single.id, id);
    expect(fit.routineSets(fit.routines.single, exercise.id), 4);
    final backup = fit.toJson();
    fit.resetAllData();
    expect(fit.tryApplyBackup(backup), isTrue);
    expect(fit.routines.single.id, id);
    expect(fit.routineSets(fit.routines.single, exercise.id), 4);
  });

  test('equipment changes reject a draft before any routine is created', () async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    final exercise = fit.allExercises.firstWhere((item) => item.equipment == 'Barbell');
    final draft = RoutineDraft(
      name: 'Draft',
      exercises: [RoutineDraftExercise(id: exercise.id, sets: 3)],
    );
    fit.activePlaceId = fit.addPlace('Demo home', equipment: {'Bodyweight'});
    expect(fit.validateRoutineDraft(draft), contains(RoutineDraftIssue.unavailableEquipment));
    expect(fit.saveRoutineDraft(draft), isNull);
    expect(fit.routines, isEmpty);
  });

  testWidgets('a draft can be cancelled without creating a routine', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.onboarded = true;
    setAppLanguage('en');
    fit.resetRoute('routines');
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(find.text('Draft routine'));
    await tester.tap(find.text('Draft routine'));
    await tester.pumpAndSettle();
    expect(fit.routines, isEmpty);
    expect(find.text(t.trainingDay), findsOneWidget);
    await tester.ensureVisible(find.text(t.cancel).last);
    await tester.tap(find.text(t.cancel).last);
    await tester.pumpAndSettle();
    expect(fit.routines, isEmpty);
  });

  testWidgets('saving a valid draft creates exactly one editable routine', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.onboarded = true;
    setAppLanguage('en');
    fit.resetRoute('routines');
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(find.text('Draft routine'));
    await tester.tap(find.text('Draft routine'));
    await tester.pumpAndSettle();
    expect(fit.routines, isEmpty);
    final save = find.text(titleCase(t.save)).last;
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(fit.routines, hasLength(1));
    expect(fit.routines.single.exerciseIds, isNotEmpty);
    expect(fit.activeRoutineId, fit.routines.single.id);
  });

  testWidgets('changing the goal asks before replacing edited contents', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.onboarded = true;
    setAppLanguage('en');
    fit.resetRoute('routines');
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(find.text('Draft routine'));
    await tester.tap(find.text('Draft routine'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'My edited draft');
    await tester.pump();
    await tester.tap(find.text(t.paceGain));
    await tester.pumpAndSettle();
    expect(find.text(t.discard), findsWidgets);
    await tester.tap(find.text(t.cancel).last);
    await tester.pumpAndSettle();
    expect(find.text('My edited draft'), findsOneWidget);
    expect(fit.routines, isEmpty);
  });
}
