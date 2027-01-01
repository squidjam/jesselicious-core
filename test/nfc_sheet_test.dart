import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/nfc_sheet.dart';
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
  });

  tearDown(() {
    dayCutoffHour = 0;
    fit.resetAllData();
  });

  testWidgets('NFC today preview chooses the routine for the logical day', (tester) async {
    dayCutoffHour = 4;
    final sunday = fit.createRoutine('Sunday plan');
    fit.toggleRoutineExercise(sunday, fit.allExercises.first.id);
    fit.weeklyPlan[DateTime.sunday] = sunday;
    final monday = fit.createRoutine('Monday plan');
    fit.toggleRoutineExercise(monday, fit.allExercises[1].id);
    fit.weeklyPlan[DateTime.monday] = monday;
    final logicalDay = dayOf(DateTime(2026, 12, 14, 2));
    expect(fit.routinesOn(logicalDay).map((r) => r.name), ['Sunday plan']);
    expect(fit.pendingRoutinesOn(logicalDay).map((r) => r.name), ['Sunday plan']);

    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => openTodayFromTag(context, tag: false, now: DateTime(2026, 12, 14, 2)),
            child: const Text('Preview today'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Preview today'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Sunday plan'), findsOneWidget);
    expect(find.text('Monday plan'), findsNothing);
  });

  testWidgets('NFC writer sheet uses the shared fading scroll container', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => showNfcSheet(context), child: const Text('Open NFC')),
        ),
      ),
    ));
    await tester.tap(find.text('Open NFC'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(SheetScroll), findsOneWidget);
  });
}