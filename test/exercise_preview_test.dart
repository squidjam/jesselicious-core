import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/exercise_preview.dart';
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

  testWidgets('exercise settings CTA is opt-in and preview content fades while scrolling', (tester) async {
    final id = fit.addCustomExercise(name: 'Preview exercise', primary: 'chest', equipment: 'Bodyweight');
    final exercise = fit.exerciseById(id)!;
    Future<void> open({required bool details}) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(extensions: const [GymColors.dark]),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showExercisePreview(context, exercise, details: details),
              child: const Text('Open preview'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('Open preview'));
      await tester.pumpAndSettle();
    }

    await open(details: false);
    expect(tester.takeException(), isNull);
    expect(find.byType(SheetScroll), findsOneWidget);
    expect(find.text(t.exerciseSettings), findsNothing);
    Navigator.of(tester.element(find.text('Preview exercise'))).pop();
    await tester.pumpAndSettle();

    await open(details: true);
    expect(tester.takeException(), isNull);
    expect(find.text(t.exerciseSettings), findsOneWidget);
  });
}