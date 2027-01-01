import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/muscle_goals_sheet.dart';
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

  testWidgets('muscle-goal sheet keeps weekly/monthly controls and uses fading scroll', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 440));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => showMuscleGoalsSheet(context), child: const Text('Open goals')),
        ),
      ),
    ));
    await tester.tap(find.text('Open goals'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SheetScroll), findsOneWidget);
    expect(find.text(t.muscleGoalsAll), findsOneWidget);
    expect(find.text(t.muscleGoalsWeek), findsOneWidget);
    expect(find.text(t.muscleGoalsMonth), findsOneWidget);
  });
}