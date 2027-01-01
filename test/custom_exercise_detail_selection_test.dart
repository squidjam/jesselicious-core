import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/detailed_muscles.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/screens/exercises_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/detailed_muscle_targets.dart';
import 'package:jesselicious/widgets/ui_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.customExercises.clear();
    fit.detailedMuscles.load(null);
  });

  tearDown(() {
    fit.customExercises.clear();
    fit.detailedMuscles.load(null);
    fit.persistNow();
  });

  test('custom exercise creation and update accept detailed muscle selections', () {
    final id = fit.addCustomExercise(
      name: 'Grip support',
      primary: 'chest',
      equipment: 'Other',
      detail: (targets: ['custom:grip'], labels: {'custom:grip': 'Grip support'}, inherit: false),
    );
    expect(fit.detailedMuscles.targetsFor(id), ['custom:grip']);
    expect(fit.detailedLabels['custom:grip'], 'Grip support');

    fit.updateCustomExercise(
      id,
      name: 'Grip support revised',
      primary: 'chest',
      equipment: 'Other',
      difficulty: 'Beginner',
      steps: const [],
      mode: '',
      detail: (
        targets: ['muscle:pectoralis-major'],
        labels: {'custom:grip': 'Do not replace an existing label', 'custom:stabilizer': 'Chest stabilizer'},
        inherit: false,
      ),
    );
    expect(fit.detailedMuscles.targetsFor(id), ['muscle:pectoralis-major']);
    expect(fit.detailedLabels['custom:grip'], 'Grip support');
    expect(fit.detailedLabels['custom:stabilizer'], 'Chest stabilizer');

    final restored = DetailedMuscleData()..load(fit.toJson()[detailedMusclesKey]);
    expect(restored.targetsFor(id), ['muscle:pectoralis-major']);
    expect(restored.labels, fit.detailedLabels);
  });

  testWidgets('a new custom target stays staged until its exercise is saved', (tester) async {
    setAppLanguage('en');
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (value) {
              context = value;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    showCreateExerciseSheet(context, initialName: 'Grip support');
    await tester.pumpAndSettle();
    final advanced = find.text(titleCase(t.advanced));
    await tester.ensureVisible(advanced);
    await tester.tap(advanced);
    await tester.pumpAndSettle();
    final field = find.byType(DetailedMuscleSelectionField);
    await tester.ensureVisible(field);
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: find.byType(SearchField), matching: find.byType(TextField)),
      'Grip support unique',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('create-detailed-target-label')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('save-detailed-targets')));
    await tester.tap(find.byKey(const ValueKey('save-detailed-targets')));
    await tester.pumpAndSettle();
    expect(fit.detailedLabels.values, isNot(contains('Grip support unique')));
    expect(find.text('Grip support unique'), findsOneWidget);
    await tester.ensureVisible(field);
    await tester.tap(field);
    await tester.pumpAndSettle();
    final selected = tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Grip support unique'));
    expect(selected.selected, isTrue);
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    expect(fit.detailedLabels.values, isNot(contains('Grip support unique')));
    final add = find.text(titleCase(t.addExercise));
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    final id = fit.customExercises.single.id;
    final target = fit.detailedTargetsOf(id).single;
    expect(fit.detailedLabels[target], 'Grip support unique');
  });

  testWidgets('dismissing the exercise leaves staged targets unsaved', (tester) async {
    setAppLanguage('en');
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (value) {
              context = value;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    showCreateExerciseSheet(context, initialName: 'Draft');
    await tester.pumpAndSettle();
    final advanced = find.text(titleCase(t.advanced));
    await tester.ensureVisible(advanced);
    await tester.tap(advanced);
    await tester.pumpAndSettle();
    final field = find.byType(DetailedMuscleSelectionField);
    await tester.ensureVisible(field);
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: find.byType(SearchField), matching: find.byType(TextField)),
      'Draft only',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('create-detailed-target-label')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('save-detailed-targets')));
    await tester.tap(find.byKey(const ValueKey('save-detailed-targets')));
    await tester.pumpAndSettle();
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    expect(fit.customExercises, isEmpty);
    expect(fit.detailedLabels.values, isNot(contains('Draft only')));
  });

  testWidgets('copying an exercise preserves its detailed targets', (tester) async {
    setAppLanguage('en');
    final id = fit.addCustomExercise(name: 'Original', primary: 'chest', equipment: 'Other');
    fit.setDetailedMuscleTargets(id, ['muscle:pectoralis-major']);
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (value) {
              context = value;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    showCreateExerciseSheet(context, copyOf: fit.exerciseById(id)!);
    await tester.pumpAndSettle();
    final add = find.text(titleCase(t.addExercise));
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    final copy = fit.customExercises.singleWhere((exercise) => exercise.id != id);
    expect(fit.detailedTargetsOf(copy.id), ['muscle:pectoralis-major']);
  });

  testWidgets('editing stages target changes and an unchanged picker preserves inheritance', (tester) async {
    setAppLanguage('en');
    final id = fit.addCustomExercise(name: 'Editable', primary: 'chest', equipment: 'Other');
    expect(fit.detailedMuscles.inherits(id), isTrue);
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (value) {
              context = value;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    Future<void> openEditor() async {
      showCreateExerciseSheet(context, editing: fit.exerciseById(id)!);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(titleCase(t.advanced)));
      await tester.tap(find.text(titleCase(t.advanced)));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(DetailedMuscleSelectionField));
      await tester.tap(find.byType(DetailedMuscleSelectionField));
      await tester.pumpAndSettle();
    }

    Future<void> savePicker() async {
      await tester.ensureVisible(find.byKey(const ValueKey('save-detailed-targets')));
      await tester.tap(find.byKey(const ValueKey('save-detailed-targets')));
      await tester.pumpAndSettle();
    }

    Future<void> saveExercise() async {
      await tester.ensureVisible(find.text(titleCase(t.saveChanges)));
      await tester.tap(find.text(titleCase(t.saveChanges)));
      await tester.pumpAndSettle();
    }

    await openEditor();
    await savePicker();
    await saveExercise();
    expect(fit.detailedMuscles.inherits(id), isTrue);

    await openEditor();
    final target = find.byKey(const ValueKey('muscle:pectoralis-major'));
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
    await savePicker();
    expect(fit.detailedMuscles.inherits(id), isTrue);
    await saveExercise();
    expect(fit.detailedMuscles.inherits(id), isFalse);
    expect(fit.detailedTargetsOf(id), contains('muscle:pectoralis-major'));
  });
}
