import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/screens/ladder_sheet.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/ui_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
  });

  testWidgets('ladder sheet fades the reorderable list edges', (tester) async {
    final routineId = fit.createRoutine('Ladder');
    final exercise = fit.allExercises.first;
    fit.toggleRoutineExercise(routineId, exercise.id);
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );

    final sheet = showLadderSheet(context, routineId, exercise);
    await tester.pumpAndSettle();
    expect(find.byType(ScrollFade), findsOneWidget);

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await sheet;
  });
}
