import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/catalog/exercise_catalog.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart' as day_clock;
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/progress_screen.dart';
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
    day_clock.dayCutoffHour = 0;
    fit.resetAllData();
    fit.onboarded = true;
    setAppLanguage('en');
  });

  tearDown(() {
    fit.saveAndExit();
    day_clock.dayCutoffHour = 0;
  });

  testWidgets('weekly progress counts working sets but excludes stretch exercises', (tester) async {
    final stretchId = kStretchIds.first;
    final stretch = fit.exerciseById(stretchId)!;
    expect(fit.countsForMuscles(stretchId), isFalse);
    fit.sessions.add(
      LoggedSession(DateTime.now(), 0, [
        LoggedExercise('EIeI8Vf', 'Barbell Bench Press', 'chest', [LoggedSet(5, 60)]),
        LoggedExercise(stretchId, stretch.name, stretch.primary, [LoggedSet(1, 1)]),
      ]),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: AnimatedBuilder(
          animation: fit,
          builder: (_, _) => const Scaffold(body: ProgressScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final weeklySets = find.text(t.setsThisWeek(1));
    await tester.scrollUntilVisible(weeklySets, 200);
    expect(weeklySets, findsOneWidget);
  });

  for (final mode in ['weekly', 'recovery', 'untrained']) {
    testWidgets('$mode muscle map opens the filtered exercise library', (tester) async {
      fit.setExSearch('press');
      fit.toggleFavouritesFilter();
      fit.pushRoute('progress');
      await tester.binding.setSurfaceSize(const Size(360, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: ProgressScreen()),
      ));
      await tester.pumpAndSettle();
      final initialMap = find.byType(BodyHeatMap);
      await tester.ensureVisible(initialMap);
      await tester.pumpAndSettle();
      if (mode != 'weekly') {
        await tester.tap(find.text(mode == 'recovery' ? t.recoveryTab : t.untrainedTab));
        await tester.pumpAndSettle();
      }
      if (mode == 'weekly') {
        tester.widget<BodyHeatMap>(find.byType(BodyHeatMap)).onTap!('shoulders');
      } else if (mode == 'recovery') {
        tester.widget<BodyRecoveryMap>(find.byType(BodyRecoveryMap)).onTap!('shoulders');
      } else {
        tester.widget<BodyUntrainedMap>(find.byType(BodyUntrainedMap)).onTap!('shoulders');
      }
      await tester.pumpAndSettle();

      final browse = find.widgetWithText(TextButton, t.exercises);
      await tester.ensureVisible(browse);
      await tester.pumpAndSettle();
      await tester.tap(browse);
      await tester.pumpAndSettle();
      expect(fit.route, 'exercises');
      expect(fit.exMuscleFilter, 'shoulders');
      expect(fit.exSearch, isEmpty);
      expect(fit.exFavouritesOnly, isFalse);
      expect(fit.exercisesFiltered, isNotEmpty);
      expect(fit.canBrowseMuscle('shoulders'), isTrue);
      expect(fit.canBrowseMuscle('neck-made-up'), isFalse);
      fit.clearExFilters();
    });
  }
}