import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart' as day_clock;
import 'package:jesselicious/models/nutrition.dart';
import 'package:jesselicious/screens/nutrition_screen.dart';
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
    setAppLanguage('en');
    day_clock.dayCutoffHour = 4;
  });

  tearDown(() => day_clock.dayCutoffHour = 0);

  testWidgets('fast date picker uses logical days and preserves the wall-clock time', (tester) async {
    final record = FastRecord(DateTime(2026, 6, 13, 22, 30), DateTime(2026, 6, 16, 1, 30), 16);
    fit.fasts.add(record);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showFastEditor(context, record: record, now: () => DateTime(2026, 6, 15, 12)),
              child: const Text('Open editor'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open editor'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(t.nutritionToday), findsOneWidget);
    await tester.tap(find.text(t.nutritionToday));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final picker = tester.widget<DatePickerDialog>(find.byType(DatePickerDialog));
    expect(picker.initialDate, DateTime(2026, 6, 15));
    expect(picker.firstDate, DateTime(2026, 3, 17));
    await tester.tap(find.descendant(of: find.byType(DatePickerDialog), matching: find.text('14')));
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(t.nutritionYesterday), findsOneWidget);
    final save = find.byWidgetPredicate((w) => w is PrimaryButton && w.label == t.save);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(fit.fasts.single.end, DateTime(2026, 6, 15, 1, 30));
  });

  testWidgets('fast time picker keeps the logical day when crossing the cutoff', (tester) async {
    final record = FastRecord(DateTime(2026, 6, 13, 22, 30), DateTime(2026, 6, 16), 16);
    fit.fasts.add(record);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: (context, child) =>
            MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showFastEditor(context, record: record, now: () => DateTime(2026, 6, 15, 12)),
              child: const Text('Open editor'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open editor'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text(t.clockTime(record.end)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TimePickerDialog), findsOneWidget);
    final fields = find.descendant(of: find.byType(TimePickerDialog), matching: find.byType(TextField));
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.first, '22');
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final save = find.byWidgetPredicate((w) => w is PrimaryButton && w.label == t.save);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(fit.fasts.single.end, DateTime(2026, 6, 15, 22));
  });
}
