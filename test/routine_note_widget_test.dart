import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/note.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/plan_import_sheet.dart';
import 'package:jesselicious/screens/routine_edit_screen.dart';
import 'package:jesselicious/screens/routines_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/workout_notes.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('rotation menu adds and removes individual repeated steps', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.onboarded = true;
    setAppLanguage('en');
    final id = fit.createRoutine('Rotation example');
    fit.setRotation(true);
    fit.toggleRotationRoutine(id);
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: AnimatedBuilder(
          animation: fit,
          builder: (_, _) => Scaffold(body: RoutinesScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('rot-$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.routineAddAgain));
    await tester.pumpAndSettle();
    final repeat = fit.rotationSteps.last;
    expect(repeat, isNot(id));
    expect(find.byKey(ValueKey('rot-$repeat')), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('rot-$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.rotationRemove));
    await tester.pumpAndSettle();
    expect(fit.rotationSteps, [repeat]);
    expect(find.byKey(ValueKey('rot-$repeat')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    fit.resetAllData();
  });

  group('routine notes in the UI', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
      fit.onboarded = true;
      setAppLanguage('en');
    });

    testWidgets('create a note in the routine and see it only in that workout', (tester) async {
      final ex = fit.matchExerciseByName('Dumbbell Hammer Curl')!;
      final id = fit.createRoutine('Arms');
      fit.toggleRoutineExercise(id, ex.id);
      fit.openRoutine(id);
      await tester.binding.setSurfaceSize(const Size(400, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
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
      await tester.tap(find.text(ex.name).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.routineExerciseNote));
      await tester.pumpAndSettle();
      const cue = 'Log reps per arm.';
      await tester.enterText(find.byType(TextField).last, cue);
      await tester.tap(find.widgetWithText(TextButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text(cue), findsOneWidget);

      Widget strip() => MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: WorkoutNoteStrip(exerciseId: ex.id)),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      fit.startRoutine(fit.routineById(id)!);
      await tester.pumpWidget(strip());
      expect(find.text(cue), findsOneWidget);
      fit.resetAllData();
      final other = fit.createRoutine('Other');
      fit.toggleRoutineExercise(other, ex.id);
      fit.startRoutine(fit.routineById(other)!);
      await tester.pumpWidget(strip());
      expect(find.text(cue), findsNothing);
      fit.resetAllData();
      await tester.pumpAndSettle();
    });

    testWidgets('the empty strip offers an inline note for recent exercises only', (tester) async {
      final ex = fit.matchExerciseByName('Dumbbell Hammer Curl')!;
      final id = fit.createRoutine('Arms');
      fit.toggleRoutineExercise(id, ex.id);
      fit.startRoutine(fit.routineById(id)!);
      Widget strip() => MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: WorkoutNoteStrip(exerciseId: ex.id)),
      );

      expect(WorkoutNoteStrip.offers(ex.id), isTrue);
      await tester.pumpWidget(strip());
      expect(find.text(t.workoutNoteAdd), findsOneWidget);

      fit.saveAndExit();
      for (var day = 1; day <= 3; day++) {
        fit.sessions.add(
          LoggedSession(DateTime(2026, 1, day), 600, [
            LoggedExercise(ex.id, ex.name, ex.primary, [LoggedSet(8, 20)]),
          ]),
        );
      }
      fit.startRoutine(fit.routineById(id)!);
      await tester.pumpWidget(strip());
      expect(WorkoutNoteStrip.offers(ex.id), isFalse);
      expect(find.text(t.workoutNoteAdd), findsNothing);
      fit.resetAllData();
    });

    testWidgets('the workout note sheet labels pinned and current-day plans', (tester) async {
      final ex = fit.matchExerciseByName('Dumbbell Hammer Curl')!;
      fit.saveNote(exerciseId: ex.id, date: DateTime.now(), kind: NoteKind.note, text: 'Grip', pinned: true);
      fit.saveNote(exerciseId: ex.id, date: DateTime.now(), kind: NoteKind.plan, text: 'Next session');
      late BuildContext context;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: Builder(builder: (value) {
          context = value;
          return const SizedBox();
        })),
      ));

      showWorkoutNotesSheet(context, ex.id);
      await tester.pumpAndSettle();
      expect(find.text(t.workoutNoteEvery), findsOneWidget);
      expect(find.text(t.workoutNoteNext), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });

    testWidgets('an owned routine offers to import missing notes without a copy', (tester) async {
      final ex = fit.matchExerciseByName('Dumbbell Hammer Curl')!;
      final id = fit.createRoutine('Arms');
      fit.toggleRoutineExercise(id, ex.id);
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (ctx) {
                context = ctx;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      showPlanImportSheet(
        context,
        text: '''
        {"name":"Arms","exercises":[
          {"name":"Dumbbell Hammer Curl","logging_note":"Log reps per arm."}
        ]}
      ''',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.importRoutineNotes));
      await tester.pumpAndSettle();
      expect(fit.routines.single.id, id);
      expect(fit.routineExerciseNote(id, ex.id), 'Log reps per arm.');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 3));
    });
  });

  group('#378 repetir un ejercicio desde el editor', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
      fit.onboarded = true;
      setAppLanguage('en');
    });

    testWidgets('anadir otra vez crea el segundo bloque con su etiqueta y su nota propia', (tester) async {
      final bench = fit.matchExerciseByName('Barbell Bench Press')!;
      final ext = fit.matchExerciseByName('Leg Extension')!;
      final id = fit.createRoutine('Blocks');
      fit.toggleRoutineExercise(id, bench.id);
      fit.toggleRoutineExercise(id, ext.id);
      fit.openRoutine(id);
      await tester.binding.setSurfaceSize(const Size(400, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: AnimatedBuilder(
            animation: fit,
            builder: (_, _) => Scaffold(body: RoutineEditScreen(key: ValueKey(fit.activeRoutineId))),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(bench.name).first);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(t.routineAddAgain),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text(t.routineAddAgain));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      final r = fit.routineById(id)!;
      expect(r.exerciseIds, [bench.id, ext.id, '${bench.id}#2']);
      expect(find.text(t.routineRepeatTag(1, 2).toUpperCase()), findsOneWidget);
      expect(find.text(t.routineRepeatTag(2, 2).toUpperCase()), findsOneWidget);
      final card = find
          .ancestor(of: find.text(t.routineRepeatTag(2, 2).toUpperCase()), matching: find.byType(Column))
          .first;
      await tester.tap(find.descendant(of: card, matching: find.text(bench.name)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.routineExerciseNote));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Lighter');
      await tester.tap(find.widgetWithText(TextButton, 'Save'));
      await tester.pumpAndSettle();
      expect(fit.routineExerciseNote(id, '${bench.id}#2'), 'Lighter');
      expect(fit.routineExerciseNote(id, bench.id), isNull);
      await tester.pump(const Duration(seconds: 5));
      fit.resetAllData();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  });
}
