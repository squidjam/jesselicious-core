import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/exercise_history_sheet.dart';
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

  testWidgets('exercise history uses fading scroll and keeps heart-rate details', (tester) async {
    final exercise = fit.matchExerciseByName('Bench Press')!;
    fit.sessions.add(LoggedSession(
      DateTime.now().subtract(const Duration(days: 1)),
      0,
      [LoggedExercise(exercise.id, exercise.name, exercise.primary, [LoggedSet(5, 80)])],
      hrAvg: 142,
    ));
    fit.persistNow();
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showExerciseHistorySheet(context, exercise.id),
            child: const Text('Open history'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open history'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SheetScroll), findsOneWidget);
    expect(find.textContaining('142'), findsOneWidget);
  });
}