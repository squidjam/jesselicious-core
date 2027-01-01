import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/quick_tiles.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/quick_tiles_sheet.dart';
import 'package:jesselicious/widgets/ui_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.onboarded = true;
    setAppLanguage('en');
    QuickTiles.canAdd = false;
  });

  tearDown(() {
    dayCutoffHour = 0;
    QuickTiles.canAdd = false;
    fit.resetAllData();
  });

  test('quick-tile routine content follows the configured logical day', () {
    dayCutoffHour = 4;
    final logicalDay = DateTime(2026, 12, 13);
    final routine = fit.createRoutine('Sunday plan');
    fit.toggleRoutineExercise(routine, fit.allExercises.first.id);
    fit.weeklyPlan[logicalDay.weekday] = routine;
    final calendarRoutine = fit.createRoutine('Monday plan');
    fit.toggleRoutineExercise(calendarRoutine, fit.allExercises[1].id);
    fit.weeklyPlan[DateTime(2026, 12, 14).weekday] = calendarRoutine;

    expect(QuickTiles.state(now: DateTime(2026, 12, 14, 2))['today'], 'Sunday plan');
  });

  testWidgets('quick-tile sheet uses SheetScroll and shows the offline manual guidance', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => showQuickTilesSheet(context), child: const Text('Open tiles')),
        ),
      ),
    ));
    await tester.tap(find.text('Open tiles'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SheetScroll), findsOneWidget);
    expect(find.text(t.qsManual), findsOneWidget);
    expect(find.text(t.qsPassNone), findsOneWidget);
  });
}