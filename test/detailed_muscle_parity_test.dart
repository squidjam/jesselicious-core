import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/detailed_muscles.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/progress_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/detailed_muscle_targets.dart';
import 'package:jesselicious/widgets/detailed_muscle_breakdown.dart';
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

  tearDown(() => fit.resetAllData());

  test('custom detailed targets create, rename, delete, and survive JSON round trips', () {
    final bench = fit.matchExerciseByName('Bench Press')!.id;
    final labelId = fit.newDetailedLabelId();

    fit.setDetailedMuscleTargets(bench, [labelId], labels: {labelId: '  Grip   support  '});
    expect(fit.detailedLabels[labelId], 'Grip support');

    final saved = fit.toJson()[detailedMusclesKey];
    final restored = DetailedMuscleData()..load(saved);
    expect(restored.labelFor(labelId), 'Grip support');
    expect(restored.targetsFor(bench), [labelId]);

    fit.renameDetailedLabel(labelId, 'Hand grip');
    expect(fit.detailedLabels[labelId], 'Hand grip');

    fit.deleteDetailedLabel(labelId);
    expect(fit.detailedLabels.containsKey(labelId), isFalse);
    expect(fit.isDetailedLabelDeleted(labelId), isTrue);
    expect(fit.detailedMuscles.targetsFor(bench), isEmpty);

    final afterDelete = DetailedMuscleData()..load(fit.toJson()[detailedMusclesKey]);
    expect(afterDelete.isDeleted(labelId), isTrue);
    expect(afterDelete.labels, isEmpty);
  });

  test('duplicate and stock-colliding custom labels have distinct display names', () {
    final labels = {
      'custom:c-grip': 'Grip',
      'custom:one': 'Grip',
      'custom:two': 'Grip',
      'custom:pec': 'Pectoralis major',
    };

    final names = detailedCustomLabelNames(labels);
    expect(names['custom:c-grip'], 'Grip (1)');
    expect(names['custom:one'], 'Grip (2)');
    expect(names['custom:two'], 'Grip (3)');
    expect(names['custom:pec'], 'Pectoralis major (yours)');
    expect(labels['custom:pec'], 'Pectoralis major');
  });

  test('built-in detailed target and region labels follow the selected language', () {
    final id = 'muscle:pectoralis-major';
    final target = detailedMuscleTargetById[id]!;

    setAppLanguage('en');
    expect(detailedTargetLabel(id, {}), 'Pectoralis major');
    expect(target.region, 'Chest');

    setAppLanguage('es');
    expect(detailedTargetLabel(id, {}), 'Pectoral mayor');
    expect(target.region, 'Pecho');
  });

  test('custom labels avoid English and translated built-in names', () {
    setAppLanguage('es');
    expect(
      detailedCustomLabelNames({'custom:en-pec': 'Pectoralis major', 'custom:es-pec': 'Pectoral mayor'}),
      {'custom:en-pec': 'Pectoralis major (tuya)', 'custom:es-pec': 'Pectoral mayor (tuya)'},
    );
  });

  test('detailed set stats use the weekly and rolling-month working-set contract', () {
    final now = DateTime(2026, 1, 7, 12);
    final bench = fit.matchExerciseByName('Bench Press')!;
    final groupOnly = fit.addCustomExercise(name: 'Hip flexion', primary: 'quads', equipment: 'Other');
    final unclassified = fit.addCustomExercise(
      name: 'Unclassified lift',
      primary: 'chest',
      equipment: 'Other',
    );
    final cardio = fit.addCustomExercise(name: 'Run', primary: 'quads', equipment: 'Other', kind: 'cardio');

    fit.setDetailedMuscleTargets(bench.id, ['muscle:pectoralis-major', 'group:hip-flexors']);
    fit.setDetailedMuscleTargets(groupOnly, ['group:hip-flexors']);
    fit.setDetailedMuscleTargets(cardio, ['muscle:pectoralis-major']);

    fit.sessions.addAll([
      LoggedSession(now, 900, [
        LoggedExercise(bench.id, bench.name, bench.primary, [LoggedSet(8, 60), LoggedSet(8, 60)]),
        LoggedExercise(groupOnly, 'Hip flexion', 'quads', [
          LoggedSet(10, 20),
          LoggedSet(10, 20),
          LoggedSet(10, 20),
        ]),
        LoggedExercise(unclassified, 'Unclassified lift', 'chest', [LoggedSet(8, 30)]),
        LoggedExercise(cardio, 'Run', 'quads', [LoggedSet(1, 0, sec: 60), LoggedSet(1, 0, sec: 60)]),
      ]),
      LoggedSession(now.subtract(const Duration(days: 31)), 900, [
        LoggedExercise(bench.id, bench.name, bench.primary, [LoggedSet(8, 60)]),
      ]),
    ]);

    final month = fit.detailedMuscleStats(week: false, now: now);
    expect(month.explicitlyTagged, 2);
    expect(month.groupClassifiedOnly, 3);
    expect(month.unclassified, 1);
    expect(month.exact['muscle:pectoralis-major'], 2);
    expect(month.exact['group:hip-flexors'], 5);

    final week = fit.detailedMuscleStats(week: true, now: now);
    expect(week.explicitlyTagged, month.explicitlyTagged);
    expect(week.groupClassifiedOnly, month.groupClassifiedOnly);
    expect(week.unclassified, month.unclassified);
    expect(week.exact, month.exact);
  });

  testWidgets('exercise detail target picker creates and persists a custom target', (tester) async {
    final bench = fit.matchExerciseByName('Bench Press')!.id;
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: SingleChildScrollView(child: DetailedMuscleTargets(exerciseId: bench)),
        ),
      ),
    );

    await tester.tap(find.byType(DetailedMuscleTargets));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Grip support');
    await tester.pumpAndSettle();
    final create = find.byKey(const ValueKey('create-detailed-target-label'));
    expect(create, findsOneWidget);
    await tester.tap(create);
    await tester.pumpAndSettle();

    final save = find.byKey(const ValueKey('save-detailed-targets'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final labelId = fit.detailedLabels.entries.singleWhere((entry) => entry.value == 'Grip support').key;
    expect(fit.detailedMuscles.targetsFor(bench), contains(labelId));
  });

  testWidgets('exercise target search supports GymMane common aliases', (tester) async {
    final bench = fit.matchExerciseByName('Bench Press')!.id;
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: SingleChildScrollView(child: DetailedMuscleTargets(exerciseId: bench)),
        ),
      ),
    );
    await tester.tap(find.byType(DetailedMuscleTargets));
    await tester.pumpAndSettle();

    for (final (query, id, label) in [
      ('pecs', 'muscle:pectoralis-major', t.detailTargetPectoralisMajor),
      ('SIDE DELTS', 'muscle:deltoid-lateral', t.detailTargetDeltoidLateral),
      ('upper traps', 'muscle:trapezius-upper', t.detailTargetTrapeziusUpper),
      ('peroneus', 'muscle:fibularis-longus', t.detailTargetFibularisLongus),
      ('gastroc', 'muscle:gastrocnemius', t.detailTargetGastrocnemius),
    ]) {
      await tester.enterText(find.byType(TextField).first, query);
      await tester.pumpAndSettle();
      final target = find.byKey(ValueKey(id));
      expect(target, findsOneWidget, reason: query);
      expect(
        find.descendant(of: target, matching: find.text(label)),
        findsOneWidget,
        reason: query,
      );
    }
  });

  testWidgets('progress breakdown renders anatomy, groups, custom rows, and zero targets', (tester) async {
    final now = DateTime.now();
    final bench = fit.matchExerciseByName('Bench Press')!;
    fit.setDetailedMuscleTargets(
      bench.id,
      ['muscle:pectoralis-major', 'group:hip-flexors', 'custom:grip'],
      labels: const {'custom:grip': 'Grip'},
    );
    fit.sessions.add(
      LoggedSession(now, 900, [
        LoggedExercise(bench.id, bench.name, bench.primary, [LoggedSet(8, 60), LoggedSet(8, 60)]),
      ]),
    );
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: SingleChildScrollView(child: DetailedMuscleBreakdown(week: true))),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(t.detailSets), findsOneWidget);
    expect(find.textContaining(t.detailTargetPectoralisMajor), findsOneWidget);
    await tester.tap(find.byType(DetailedMuscleBreakdown));
    await tester.pumpAndSettle();
    expect(find.text(t.thisWeek), findsOneWidget);
    expect(find.text(t.detailAnatomy.toUpperCase()), findsOneWidget);
    expect(find.text(t.detailGroups.toUpperCase()), findsOneWidget);
    expect(find.text(t.detailCustom.toUpperCase()), findsOneWidget);
    expect(find.text(t.detailTargetHipFlexors), findsOneWidget);
    expect(find.text('Grip'), findsOneWidget);
    expect(find.text(t.detailTargetPectoralisMajor), findsWidgets);
    final zeroTargets = find.text(t.detailShowZero);
    expect(zeroTargets, findsOneWidget);
    await tester.ensureVisible(zeroTargets);
    await tester.tap(zeroTargets);
    await tester.pumpAndSettle();
    expect(find.text(t.detailTargetPectoralisMinor), findsOneWidget);
  });

  testWidgets('progress muscle card includes the detailed breakdown when training data exists', (
    tester,
  ) async {
    final bench = fit.matchExerciseByName('Bench Press')!;
    fit.sessions.add(
      LoggedSession(DateTime.now(), 900, [
        LoggedExercise(bench.id, bench.name, bench.primary, [LoggedSet(8, 60)]),
      ]),
    );
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: ProgressScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DetailedMuscleBreakdown), findsOneWidget);
  });
}
