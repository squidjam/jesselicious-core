import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/progression_sheet.dart';
import 'package:jesselicious/widgets/ui_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.onboarded = true;
  });

  tearDown(() {
    if (fit.session != null) fit.saveAndExit();
  });

  Future<void> open(WidgetTester tester, String id) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => showProgressionSheet(context, id), child: const Text('Open progression')),
        ),
      ),
    ));
    await tester.tap(find.text('Open progression'));
    await tester.pumpAndSettle();
  }

  testWidgets('progression sheet uses the shared scroll fade', (tester) async {
    final id = fit.matchExerciseByName('Bench Press')!.id;
    await open(tester, id);
    expect(tester.takeException(), isNull);
    expect(find.byType(SheetScroll), findsOneWidget);
  });

  testWidgets('effort-cap steps start at the shared default and reverse direction for RIR', (tester) async {
    final id = fit.matchExerciseByName('Bench Press')!.id;
    fit.setEffortMode('rir');
    fit.toggleProgress(id);
    await open(tester, id);

    final row = find.ancestor(of: find.text(t.rpeEffortLabel), matching: find.byType(Row)).first;
    final plus = find.descendant(of: row, matching: find.text('+')).last;
    await tester.ensureVisible(plus);
    await tester.tap(plus);
    await tester.pump();
    expect(fit.progressRule(id).maxRpe, 8.5);
    await tester.tap(plus);
    await tester.pump();
    expect(fit.progressRule(id).maxRpe, 8.0);
    expect(fit.effortLabel(fit.progressRule(id).maxRpe), contains('RIR'));
    await tester.pump(const Duration(milliseconds: 500));
  });
}