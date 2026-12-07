import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/screens/mood_screen.dart';
import 'package:jesselicious/screens/period_screen.dart';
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
  });

  Widget host(Widget child) => MaterialApp(theme: AppTheme.dark, home: Scaffold(body: child));

  testWidgets('mood screen saves, replaces, and deletes the day entry', (tester) async {
    await tester.pumpWidget(host(const MoodScreen()));
    await tester.tap(find.byKey(const ValueKey('mood-5')));
    await tester.enterText(find.byType(TextField), 'Good session');
    await tester.scrollUntilVisible(find.byType(PrimaryButton), 300, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(find.byType(PrimaryButton));
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();
    if (find.text('Cancel').evaluate().isNotEmpty) {
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }
    await tester.pump();
    expect(fit.moodEntries, hasLength(1));
    expect(fit.todayMood!.mood, 5);
    expect(fit.todayMood!.notes, 'Good session');

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(const MoodScreen()));
    await tester.pump();
    await tester.scrollUntilVisible(find.byKey(const ValueKey('mood-delete')), 300, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.tap(find.byKey(const ValueKey('mood-delete')));
    await tester.pump();
    expect(fit.moodEntries, isEmpty);
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('period screen saves and deletes the local cycle entry', (tester) async {
    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.enterText(find.byType(TextField), 'Mild cramps');
    await tester.tap(find.text('Cramps'));
    await tester.scrollUntilVisible(find.byType(PrimaryButton), 300, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(find.byType(PrimaryButton));
    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();
    expect(fit.periodEntries, hasLength(1));
    expect(fit.periodEntries.single.symptoms, ['Cramps']);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(const PeriodScreen()));
    await tester.pump();
    await tester.scrollUntilVisible(find.byKey(const ValueKey('period-delete')), 300, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.tap(find.byKey(const ValueKey('period-delete')));
    await tester.pump();
    expect(fit.periodEntries, isEmpty);
    await tester.pump(const Duration(milliseconds: 500));
  });
}
