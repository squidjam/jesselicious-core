import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/app/jesselicious_app.dart';
import 'package:jesselicious/catalog/exercise_catalog.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/exercise.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/exercise_detail_screen.dart';
import 'package:jesselicious/screens/exercises_screen.dart';
import 'package:jesselicious/services/exercise_match.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/detailed_muscle_targets.dart';
import 'package:jesselicious/widgets/ui_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('routine exercise filter includes repeated slots and clears on reset', () async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.clearExFilters();
    final bench = fit.matchExerciseByName('Bench Press')!.id;
    final squat = fit.matchExerciseByName('Squat')!.id;
    final id = fit.createRoutine('Example');
    fit.toggleRoutineExercise(id, bench);
    fit.addRoutineSlot(id, bench);
    fit.toggleRoutineExercise(id, squat);
    fit.toggleInRoutinesFilter();
    expect(fit.exercisesMatching('').map((e) => e.id).toSet(), {bench, squat});
    expect(fit.exercisesMatching('bench').map((e) => e.id), contains(bench));
    fit.clearExFilters();
    expect(fit.exInRoutinesOnly, isFalse);
    fit.toggleInRoutinesFilter();
    fit.resetAllData();
    expect(fit.exInRoutinesOnly, isFalse);
  });

  test('detailed target filter limits the exercise library to matching assignments', () async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.clearExFilters();
    fit.detailedMuscles.setTargets('EIeI8Vf', ['custom:grip']);
    fit.setDetailedMuscleFilter('custom:grip');

    expect(fit.exercisesFiltered.map((exercise) => exercise.id), ['EIeI8Vf']);

    fit.clearDetailedMuscleFilter();
    expect(fit.exercisesFiltered, isNotEmpty);
    fit.resetAllData();
  });

  testWidgets('detailed targets can be pinned, reopened, and applied as an exercise filter', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.clearExFilters();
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

    showDetailedMuscleFilters(context);
    await tester.pumpAndSettle();
    final pin = find.byTooltip(t.detailPinTarget).first;
    await tester.ensureVisible(pin);
    await tester.tap(pin);
    await tester.pumpAndSettle();
    expect(fit.detailedMuscleFilters.isPinned('muscle:pectoralis-major'), isTrue);
    expect(fit.toJson()['detailedMuscleFilters'], {
      'pinned': ['muscle:pectoralis-major'],
    });

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    showDetailedMuscleFilters(context);
    await tester.pumpAndSettle();
    expect(find.text(t.detailPinnedTargets.toUpperCase()), findsOneWidget);
    await tester.tap(find.text(t.detailTargetPectoralisMajor).first);
    await tester.pumpAndSettle();
    expect(fit.exDetailedMuscleFilter, 'muscle:pectoralis-major');
    expect(fit.exercisesFiltered.map((exercise) => exercise.id), contains('EIeI8Vf'));

    fit.clearExFilters();
    fit.resetAllData();
  });

  testWidgets('exercise detailed targets can be edited without narrow-screen overflow', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: DetailedMuscleTargets(exerciseId: 'EIeI8Vf')),
      ),
    );

    await tester.tap(find.text(t.detailTargets));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final target = find.widgetWithText(FilterChip, t.detailTargetPectoralisMinor);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pump();
    final save = find.text(t.detailSaveTargets);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(fit.detailedMuscles.targetsFor('EIeI8Vf'), contains('muscle:pectoralis-minor'));
    expect(tester.takeException(), isNull);
    fit.resetAllData();
  });

  test('similar exercise suggestions prioritize custom exercises', () async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    final target = kExercises.firstWhere((exercise) => exercise.primary == 'chest');
    final custom = fit.addCustomExercise(name: 'My chest press', primary: 'chest', equipment: 'Barbell');

    expect(fit.similarExercises(target, 1).first.id, custom);

    fit.toggleArchived(custom);
    expect(fit.similarExercises(target, 20).map((exercise) => exercise.id), isNot(contains(custom)));
  });

  testWidgets('routine exercise filter is available from the filter sheet', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.clearExFilters();
    setAppLanguage('en');
    final id = fit.createRoutine('Example');
    fit.toggleRoutineExercise(id, fit.matchExerciseByName('Bench Press')!.id);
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
    showExerciseFilters(context);
    await tester.pumpAndSettle();
    final option = find.text(titleCase(t.yourRoutines));
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pumpAndSettle();
    expect(fit.exInRoutinesOnly, isTrue);
    fit.clearExFilters();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('pinned exercise filters persist and toggle without duplicate active chips', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.clearExFilters();
    setAppLanguage('en');
    await tester.binding.setSurfaceSize(const Size(1000, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(() {
      fit.clearExFilters();
      fit.resetAllData();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: ListenableBuilder(
          listenable: fit,
          builder: (_, _) => Scaffold(body: ExercisesScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(titleCase(t.filters)));
    await tester.pumpAndSettle();
    expect(find.text(t.exerciseFilterPinHint), findsOneWidget);

    final kind = kExerciseKinds.first;
    final label = titleCase(t.exerciseKind(kind));
    final option = find.text(label).last;
    await tester.ensureVisible(option);
    await tester.longPress(option);
    await tester.pumpAndSettle();
    expect(fit.isFilterPinned('kind:$kind'), isTrue);
    expect(fit.exKindFilter, isNull);

    Navigator.of(tester.element(option)).pop();
    await tester.pumpAndSettle();
    fit.persistNow();
    fit.exPins.clear();
    fit.loadFromStore();
    fit.clearExFilters();
    await tester.pumpAndSettle();
    expect(fit.isFilterPinned('kind:$kind'), isTrue);
    expect(find.text(label), findsOneWidget);

    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    expect(fit.exKindFilter, kind);
    expect(find.text(label), findsOneWidget);
    expect(find.text('${titleCase(t.filters)} · 1'), findsNothing);
    expect(find.text(titleCase(t.clearFilters)), findsOneWidget);

    await tester.tap(find.text(titleCase(t.clearFilters)));
    await tester.pumpAndSettle();
    expect(fit.exKindFilter, isNull);
    expect(fit.isFilterPinned('kind:$kind'), isTrue);
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    expect(fit.exKindFilter, kind);
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    expect(fit.exKindFilter, isNull);
    await tester.longPress(find.text(label));
    await tester.pumpAndSettle();
    expect(fit.isFilterPinned('kind:$kind'), isFalse);
    expect(find.widgetWithText(Pill, label), findsNothing);
    await tester.tap(find.text(t.undo));
    await tester.pumpAndSettle();
    expect(fit.isFilterPinned('kind:$kind'), isTrue);
  });

  test('exercise filter pin messages resolve in every supported locale', () {
    setAppLanguage('en');
    final english = [t.exerciseFilterPinHint, t.exerciseFilterPin, t.exerciseFilterUnpin];
    for (final language in appLanguages) {
      setAppLanguage(language);
      final messages = [t.exerciseFilterPinHint, t.exerciseFilterPin, t.exerciseFilterUnpin];
      expect(messages.every((message) => message.isNotEmpty), isTrue, reason: language);
      if (language != 'en') {
        expect(messages, isNot(english), reason: language);
      }
    }
    setAppLanguage('en');
  });

  testWidgets('filter pins expose localized accessibility actions', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.clearExFilters();
    setAppLanguage('en');
    await tester.binding.setSurfaceSize(const Size(1000, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(fit.resetAllData);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: ListenableBuilder(
          listenable: fit,
          builder: (_, _) => Scaffold(body: ExercisesScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(titleCase(t.filters)));
    await tester.pumpAndSettle();

    final kind = kExerciseKinds.first;
    final label = titleCase(t.exerciseKind(kind));
    final option = find.text(label).last;
    final pinSemantics = tester.widget<Semantics>(
      find
          .ancestor(
            of: option,
            matching: find.byWidgetPredicate(
              (widget) => widget is Semantics && widget.properties.customSemanticsActions != null,
            ),
          )
          .first,
    );
    final pinAction = pinSemantics.properties.customSemanticsActions!.entries.single;
    expect(pinAction.key.label, t.exerciseFilterPin);
    pinAction.value();
    await tester.pumpAndSettle();
    expect(fit.isFilterPinned('kind:$kind'), isTrue);
    expect(fit.exKindFilter, isNull);

    final unpinSemantics = tester.widget<Semantics>(
      find
          .ancestor(
            of: find.text(label).last,
            matching: find.byWidgetPredicate(
              (widget) => widget is Semantics && widget.properties.customSemanticsActions != null,
            ),
          )
          .first,
    );
    final unpinAction = unpinSemantics.properties.customSemanticsActions!.entries.single;
    expect(unpinAction.key.label, t.exerciseFilterUnpin);
    unpinAction.value();
    await tester.pumpAndSettle();
    expect(fit.isFilterPinned('kind:$kind'), isFalse);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  group('#179 filtro de trapecio', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
      fit.onboarded = true;
    });

    test('trapecio, antebrazo y oblicuos salen en el filtro y encuentran ejercicios', () {
      for (final m in ['trapezius', 'forearm', 'obliques']) {
        expect(kFilterMuscles, contains(m));
        fit.setMuscleFilter(m);
        expect(fit.exercisesFiltered, isNotEmpty, reason: m);
        expect(fit.exercisesFiltered.every((e) => e.primary == m || e.secondary.contains(m)), isTrue);
        fit.setMuscleFilter(m);
      }
    });
  });

  group('suggestions', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
      fit.setUnits('kg');
    });

    tearDown(() {
      if (fit.session != null) fit.saveAndExit();
    });

    String idOf(String name) => fit.matchExerciseByName(name)!.id;

    test('an exercise switched off never lands in the picks but stays searchable', () {
      fit.selectedMuscles
        ..clear()
        ..add('chest');
      fit.trainContinue();
      final first = fit.sessionPicks.first;
      fit.toggleSuggest(first);
      fit.trainContinue();
      expect(fit.sessionPicks.contains(first), isFalse);
      expect(fit.trainSearchResults(fit.exerciseById(first)!.name).map((e) => e.id), contains(first));
      expect(fit.recommendedExercises(20).map((e) => e.id), isNot(contains(first)));
    });

    test('the suggested picks come first in the review list', () {
      fit.selectedMuscles
        ..clear()
        ..addAll(['chest', 'triceps']);
      fit.trainContinue();
      final list = fit.reviewExercises();
      final seeded = list.take(fit.pickSeed.length).map((e) => e.id).toSet();
      expect(seeded, fit.pickSeed);
    });

    test('hidden exercises survive a restart', () {
      fit.toggleSuggest(idOf('Barbell Bench Press'));
      fit.persistNow();
      fit.loadFromStore();
      expect(fit.suggests(idOf('Barbell Bench Press')), isFalse);
    });
  });

  group('#237 buscador', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
      fit.onboarded = true;
      setAppLanguage('en');
    });

    List<String> search(String q) => kExercises.where(exerciseSearch(q)).map((e) => e.name).toList();

    test('gemelos en plural, por músculo y con palabras desordenadas', () {
      expect(search('Calf raises'), contains('Bodyweight Standing Calf Raise'));
      expect(search('calves'), contains('Donkey Calf Raise'));
      expect(search('machine calf raise'), contains('Lever Standing Calf Raise'));
      expect(search('seated calf raises'), contains('Dumbbell Seated One Leg Calf Raise'));
      expect(search('calf ra'), contains('Smith Calf Raise'));
    });

    test('el nombre del músculo en castellano también busca', () {
      setAppLanguage('es');
      expect(search('gemelos'), contains('Donkey Calf Raise'));
      setAppLanguage('en');
    });

    test('no se cuelan resultados de más', () {
      expect(search('calf raise').every((n) => n.toLowerCase().contains('calf')), isTrue);
      expect(search('bench press'), isNot(contains('Donkey Calf Raise')));
      expect(search('ch'), isNot(contains('Donkey Calf Raise')));
    });
  });

  group('ejercicios por zona', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
      fit.onboarded = true;
      fit.setUnits('kg');
      setAppLanguage('en');
    });

    group('ejercicios por zona', () {
      test('piernas trae los de pierna primero y se limpia con el resto', () {
        fit.setZoneFilter('Legs');
        final list = fit.exercisesFiltered;
        final legs = kBodyZones['Legs']!;
        expect(list, isNotEmpty);
        expect(legs.contains(list.first.primary), isTrue);
        expect(list.every((e) => legs.contains(e.primary) || e.secondary.any(legs.contains)), isTrue);
        expect(fit.zoneCount('Legs'), list.where((e) => legs.contains(e.primary)).length);
        fit.setMuscleFilter('chest');
        expect(fit.exZoneFilter, isNull);
        fit.setZoneFilter('Arms');
        expect(fit.exMuscleFilter, isNull);
        fit.clearExFilters();
        expect(fit.exZoneFilter, isNull);
      });

      test('cada músculo del filtro cae en una zona', () {
        final all = kBodyZones.values.expand((m) => m).toSet();
        expect(all, containsAll(kFilterMuscles));
      });
    });

    test('#238 side bend: oblicuos primero', () {
      for (final name in ['Dumbbell Side Bend', 'Weighted Side Bend (On Stability Ball)']) {
        final ex = kExercises.firstWhere((e) => e.name == name);
        expect(ex.primary, 'obliques');
        expect(ex.secondary, ['abdomen']);
      }
    });
  });

  group('biblioteca de ejercicios', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
      fit.setUnits('kg');
    });

    tearDown(() {
      if (fit.session != null) fit.saveAndExit();
    });

    String idOf(String name) => fit.matchExerciseByName(name)!.id;

    Routine routineOf(List<String> names) {
      final id = fit.createRoutine('Push');
      for (final name in names) {
        fit.toggleRoutineExercise(id, idOf(name));
      }
      return fit.routines.firstWhere((r) => r.id == id);
    }

    group('#115 sin material', () {
      tearDown(fit.clearExFilters);

      test('no enseña lo que necesita barra', () {
        fit.toggleNoGearFilter();
        final ids = fit.exercisesMatching('').map((e) => e.id).toSet();
        expect(ids, isNot(contains(idOf('Pull-up'))));
        expect(ids, isNot(contains('seal-jack')), reason: 'su dibujo es una estación de fondos');
        expect(ids, isNot(contains('outdoor-run')), reason: 'el dibujo es una cinta');
        expect(ids, contains(idOf('Push-up')));
      });

      test('elegir material lo apaga y al revés', () {
        fit.toggleNoGearFilter();
        fit.setEquipmentFilter('Barbell');
        expect(fit.exNoGearOnly, isFalse);
        fit.toggleNoGearFilter();
        expect(fit.exEquipmentFilter, isNull);
      });
    });

    test('#89 solo los creados por ti', () {
      final id = fit.addCustomExercise(name: 'Mi press', primary: 'chest', equipment: 'Dumbbell');
      fit.toggleMineFilter();
      expect(fit.exercisesMatching('').map((e) => e.id), [id]);
      fit.clearExFilters();
    });

    group('#120 calentamiento y #106 cardio', () {
      test('los ejercicios sin peso también calientan', () {
        fit.startRoutine(routineOf(['Push-up']));
        fit.addWarmupSets(0);
        expect(fit.hasWarmup(0), isTrue);
      });

      test('el calentamiento propone movilidad y el cardio solo cardio', () {
        fit.startWorkout();
        fit.startKindWorkout('warmup');
        expect(fit.sessionPicks, isNotEmpty);
        expect(fit.reviewExercises().where((e) => const ['Machine', 'Cable'].contains(e.equipment)), isEmpty);
        fit.startKindWorkout('cardio');
        final cardio = fit.reviewExercises().map((e) => e.id).toSet();
        expect(cardio, containsAll(['skierg', 'battle-ropes', 'running']));
        expect(cardio.every((id) => fit.isCardio(id) || kCardioExtras.contains(id)), isTrue);
        fit.closeTrain();
      });
    });

    group('#119 archivar', () {
      test('un archivado desaparece de todo y vuelve al restaurarlo', () {
        final id = idOf('Pull-up');
        fit.toggleArchived(id);
        expect(fit.exercisesMatching('').map((e) => e.id), isNot(contains(id)));
        expect(fit.trainSearchResults('pull').map((e) => e.id), isNot(contains(id)));
        expect(fit.getFilteredExercises(['back']).map((e) => e.id), isNot(contains(id)));
        expect(fit.recommendedExercises(40).map((e) => e.id), isNot(contains(id)));

        fit.toggleArchivedFilter();
        expect(fit.exercisesMatching('').map((e) => e.id), [id]);

        fit.toggleArchived(id);
        expect(fit.exArchivedOnly, isFalse, reason: 'sin archivados el filtro se apaga');
        expect(fit.exercisesMatching('').map((e) => e.id), contains(id));
      });

      test('se guarda en la copia', () {
        fit.toggleArchived(idOf('Pull-up'));
        expect(fit.toJson()['archived'], [idOf('Pull-up')]);
      });
    });

    test('#95 los recomendados se pueden quitar y se guarda', () {
      expect(fit.showRecommended, isTrue);
      fit.toggleRecommended();
      expect(fit.toJson()['showRecs'], isFalse);
    });

    test('#111 las marcas del vídeo se guardan y se van con el vídeo', () {
      final id = idOf('Barbell Bench Press');
      fit.setVideoMark(id, 1, 40000);
      expect(fit.videoMark(id, 1), 40000);
      expect(fit.toJson()['marks'], {
        id: {'1': 40000},
      });
      fit.setVideoMark(id, 1, null);
      expect(fit.videoMarks, isEmpty);
      fit.setVideoMark(id, 0, 1000);
      fit.clearExerciseMedia(id);
      expect(fit.videoMark(id, 0), isNull);
    });

    test('#105 las notas de un ejercicio se abren en lista y atrás vuelve', () {
      fit.openExercise(idOf('Plank'));
      fit.goNotes(exerciseId: idOf('Plank'), all: true);
      expect(fit.notesAllView, isTrue);
      fit.backFromNotes();
      expect(fit.route, 'exercise-detail');
    });
  });

  group('hoja de filtros', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
      fit.onboarded = true;
      setAppLanguage('en');
    });

    tearDown(fit.clearExFilters);

    testWidgets('lo elegido en la hoja sale arriba como chip y se quita al tocarlo', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      fit.route = 'exercises';
      await tester.pumpWidget(const JesseliciousApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text(t.filters));
      await tester.pumpAndSettle();
      expect(find.text(titleCase(t.muscleFilter)), findsNothing, reason: 'el músculo va en Zona');
      await tester.tap(find.text(titleCase(t.difficulty('Beginner'))));
      await tester.pumpAndSettle();
      expect(fit.exDifficultyFilter, 'Beginner');

      await tester.tap(find.text(t.libraryCount(fit.exercisesFiltered.length)).last);
      await tester.pumpAndSettle();
      expect(find.text('${t.filters} · 1'), findsOneWidget);

      await tester.ensureVisible(find.text(titleCase(t.difficulty('Beginner'))));
      await tester.pumpAndSettle();
      await tester.tap(find.text(titleCase(t.difficulty('Beginner'))));
      await tester.pumpAndSettle();
      expect(fit.exDifficultyFilter, isNull);
      expect(find.text(t.filters), findsOneWidget);
      fit.persistNow();
    });
  });

  group('favourites filter', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      fit.resetAllData();
      fit.onboarded = true;
      setAppLanguage('en');
    });

    test('marking a star and filtering leaves only that exercise', () {
      final a = kExercises[0], b = kExercises[1];
      fit.toggleFavorite(a.id);
      expect(fit.favouriteCount, 1);

      fit.toggleFavouritesFilter();
      final list = fit.exercisesFiltered;
      expect(list.map((e) => e.id), [a.id]);
      expect(list.contains(b), false);
    });

    test('the filter stacks with the muscle one instead of replacing it', () {
      final chest = kExercises.firstWhere((e) => e.primary == 'chest');
      final back = kExercises.firstWhere((e) => e.primary == 'back');
      fit.toggleFavorite(chest.id);
      fit.toggleFavorite(back.id);

      fit.toggleFavouritesFilter();
      fit.setMuscleFilter('chest');
      expect(fit.exercisesFiltered.map((e) => e.id), contains(chest.id));
      expect(fit.exercisesFiltered.map((e) => e.id), isNot(contains(back.id)));
    });

    test('un-starring drops it out of the filtered list', () {
      final a = kExercises[0];
      fit.toggleFavorite(a.id);
      fit.toggleFavouritesFilter();
      expect(fit.exercisesFiltered, isNotEmpty);

      fit.toggleFavorite(a.id);
      expect(fit.favouriteCount, 0);
      expect(fit.exercisesFiltered, isEmpty);
    });

    test('clearing filters brings the whole library back', () {
      fit.toggleFavouritesFilter();
      fit.setMuscleFilter('chest');
      fit.setExSearch('press');
      fit.clearExFilters();
      expect(fit.exercisesFiltered.length, fit.allExercises.length);
    });

    test('the muscle filter leads with the exercises that actually train it', () {
      fit.setMuscleFilter('back');
      final list = fit.exercisesFiltered;
      expect(list, isNotEmpty);
      final firstSecondary = list.indexWhere((e) => e.primary != 'back');
      final lastPrimary = list.lastIndexWhere((e) => e.primary == 'back');
      expect(
        firstSecondary == -1 || firstSecondary > lastPrimary,
        true,
        reason: 'los de espalda van antes que los que solo la tocan de apoyo',
      );
      fit.clearExFilters();
    });

    test('search finds exercises by their Spanish name too', () {
      setAppLanguage('es');
      fit.setExSearch('sentadilla');
      expect(fit.exercisesFiltered, isNotEmpty);
      fit.clearExFilters();
    });
  });

  testWidgets('exercise settings sheet uses the shared scroll fade', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    setAppLanguage('en');
    final exercise = kExercises.first;
    fit.openExercise(exercise.id);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: ExerciseDetailScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final settings = find.text(t.exerciseSettings).first;
    await tester.ensureVisible(settings);
    await tester.tap(settings);
    await tester.pumpAndSettle();
    final sheetScroll = find.byType(SheetScroll);
    expect(sheetScroll, findsOneWidget);

    Navigator.of(tester.element(sheetScroll)).pop();
    await tester.pumpAndSettle();
  });
}
