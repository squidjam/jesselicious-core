import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/gymmane_detailed_muscles.dart' as gymmane;
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/backup_zip.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/detailed_muscle_breakdown.dart';
import 'package:jesselicious/widgets/detailed_muscle_targets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sync/sync.dart' as sync;

const _legPress = '7zdxRTl';
const _vasti = 'group:vasti';
const _medialis = 'muscle:vastus-medialis';
const _unknown = 'muscle:future-fixture';

LoggedExercise _exercise(String id, {List<LoggedSet>? sets}) {
  final exercise = fit.exerciseById(id);
  return LoggedExercise(id, exercise?.name ?? id, exercise?.primary ?? 'quads', sets ?? [LoggedSet(8, 60)]);
}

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

  test('spinal column targets keep exact IDs and explicit-tag coverage', () {
    const ids = ['muscle:iliocostalis', 'muscle:longissimus', 'muscle:spinalis'];
    for (final id in ids) {
      expect(gymmane.DetailedTarget.byId[id]?.type, gymmane.DetailedTargetType.column);
    }
    fit.setDetailedMuscleTargets(_legPress, ids);
    fit.sessions.add(LoggedSession(DateTime(2026, 12, 10, 18), 0, [_exercise(_legPress)]));

    final stats = fit.detailedMuscleStats(week: false, now: DateTime(2026, 12, 10, 18));
    expect((stats.explicitlyTagged, stats.groupClassifiedOnly, stats.unclassified), (1, 0, 0));
    expect(stats.exact, {for (final id in ids) id: 1});
  });

  test('group/member overlaps and unknown labels retain the detailed totals contract', () {
    final custom = fit.addCustomExercise(name: 'Custom', primary: 'quads', equipment: 'Barbell');
    fit.setDetailedMuscleTargets(custom, [_vasti, _medialis, _medialis, _unknown]);
    fit.setDetailedMuscleTargets(_legPress, [_vasti]);
    fit.setDetailedMuscleTargets('leg-extension', [_unknown]);
    final now = DateTime(2026, 12, 10, 18);
    fit.sessions.add(LoggedSession(now, 1000, [_exercise(custom), _exercise(_legPress), _exercise('leg-extension')]));
    final stats = fit.detailedMuscleStats(week: true, now: now);

    expect((stats.explicitlyTagged, stats.groupClassifiedOnly, stats.unclassified), (1, 1, 1));
    expect(stats.exact, {_vasti: 2, _medialis: 1});
    expect(fit.detailedMuscles.targetsFor(custom), contains(_unknown));
    fit.deleteCustomExercise(custom);
    expect(fit.detailedMuscleStats(week: true, now: now).exact, stats.exact);
  });

  test('custom-label tombstones survive stale state merges in both directions', () {
    const shared = 'custom:shared';
    const keep = 'custom:keep';
    fit.setDetailedMuscleTargets(_legPress, [shared, keep], labels: const {shared: 'Before', keep: 'Keep'});
    fit.setDetailedMuscleTargets('leg-extension', [shared]);
    fit.sessions.add(LoggedSession(DateTime(2026, 12, 10, 18), 0, [_exercise(_legPress), _exercise('leg-extension')]));
    final sessions = fit.sessions.map((session) => session.toJson()).toList();
    final stale = fit.toJson();
    fit.renameDetailedLabel(shared, 'Shared intent');
    fit.deleteDetailedLabel(shared);
    final deleted = fit.toJson();

    for (final incomingNewer in [false, true]) {
      final restored = FitState()..applyBackup(sync.mergeStates(deleted, stale, incomingNewer: incomingNewer));
      expect(restored.detailedLabels, {keep: 'Keep'});
      expect(restored.detailedMuscles.targetsFor(_legPress), [keep]);
      expect(restored.detailedMuscles.targetsFor('leg-extension'), isEmpty);
      expect(restored.detailedMuscles.inherits('leg-extension'), isFalse);
      expect(restored.sessions.map((session) => session.toJson()).toList(), sessions);
      expect(restored.detailedMuscleStats(week: false).exact, {keep: 1});
      expect(restored.isDetailedLabelDeleted(shared), isTrue);
      restored.dispose();
    }
  });

  test('detailed assignments survive backup restore and invalid backups roll back', () async {
    const custom = 'custom:grip';
    fit.setDetailedMuscleTargets(_legPress, [custom, _unknown], labels: const {custom: 'Grip'});
    fit.setDetailedMuscleTargets('goJ6ezq', []);
    final date = DateTime(2026, 12, 10, 18);
    fit.sessions.add(LoggedSession(date, 1800, [_exercise(_legPress), _exercise('goJ6ezq')]));
    final details = fit.toJson()['detailedMuscles'];
    final sessions = fit.sessions.map((session) => session.toJson()).toList();
    final backup = await buildBackupZip();

    fit.resetAllData();
    expect(await restoreBackupZip(backup), isTrue);
    expect(fit.toJson()['detailedMuscles'], details);
    expect(fit.sessions.map((session) => session.toJson()).toList(), sessions);
    expect(fit.tryApplyBackup({'sessions': ['invalid']}), isFalse);
    expect(fit.toJson()['detailedMuscles'], details);
  });

  testWidgets('breakdown presents empty state, overlap explanation, and zero targets', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: SingleChildScrollView(child: DetailedMuscleBreakdown(week: false))),
      ),
    );
    await tester.tap(find.text(t.detailSets));
    await tester.pumpAndSettle();
    expect(find.text(t.detailNoSets), findsNWidgets(2));
    Navigator.of(tester.element(find.text(t.detailNoSets).last)).pop();
    await tester.pumpAndSettle();

    fit.setDetailedMuscleTargets(_legPress, [_vasti, _medialis]);
    fit.sessions.add(LoggedSession(DateTime(2026, 12, 10, 18), 0, [_exercise(_legPress)]));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: SingleChildScrollView(child: DetailedMuscleBreakdown(week: false))),
      ),
    );
    await tester.tap(find.text(t.detailSets));
    await tester.pumpAndSettle();
    final explanation = tester.getTopLeft(find.text(t.detailExplain)).dy;
    expect(explanation, lessThan(tester.getTopLeft(find.text(t.detailAnatomy.toUpperCase())).dy));
    expect(explanation, lessThan(tester.getTopLeft(find.text(t.detailGroups.toUpperCase())).dy));
    expect(find.text(t.detailTargetVastusMedialis), findsWidgets);
    final zero = find.text(t.detailShowZero);
    await tester.ensureVisible(zero);
    await tester.tap(zero);
    await tester.pumpAndSettle();
    expect(find.text(t.detailTargetVastusLateralis), findsOneWidget);
  });

  testWidgets('resetting an explicit target returns the exercise to inherited defaults', (tester) async {
    final bench = fit.matchExerciseByName('Bench Press')!.id;
    final defaults = fit.detailedMuscles.targetsFor(bench);
    fit.setDetailedMuscleTargets(bench, ['muscle:deltoid-lateral']);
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
    expect(find.text(t.detailReset), findsOneWidget);
    final reset = find.text(t.detailReset);
    await tester.ensureVisible(reset);
    await tester.tap(reset);
    await tester.pumpAndSettle();

    expect(fit.detailedMuscles.inherits(bench), isTrue);
    expect(fit.detailedMuscles.targetsFor(bench), defaults);
  });
}