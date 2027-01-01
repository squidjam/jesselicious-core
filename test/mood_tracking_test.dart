import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/mood.dart';
import 'package:jesselicious/screens/home_screen.dart';
import 'package:jesselicious/screens/mood_screen.dart';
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

  Widget host(Widget child) => MaterialApp(
    theme: AppTheme.dark,
    home: Scaffold(body: child),
  );

  test('mood records round-trip and remain independently opt-in', () {
    final entry = MoodEntry(
      id: 'm1',
      date: DateTime(2026, 12, 1),
      mood: 4,
      notes: 'Quiet day',
      energy: 3,
      stress: 2,
      sleep: 5,
      pain: 1,
    );

    expect(MoodEntry.fromJson(entry.toJson()).toJson(), entry.toJson());
    expect(fit.moodTrackingEnabled, isFalse);
    fit.setMoodTrackingEnabled(true);
    fit.persistNow();
    expect(fit.toJson()['mood'], {'on': true});
  });

  test('mood load preserves valid entries and ignores malformed records', () {
    fit.loadMood({
      'on': true,
      'log': [
        {'id': 'valid', 'd': '2026-12-02', 'm': 5},
        {'id': '', 'd': 'not-a-date', 'm': 9},
      ],
    });

    expect(fit.moodTrackingEnabled, isTrue);
    expect(fit.moodEntries, hasLength(1));
    expect(fit.moodEntries.single.mood, 5);
  });

  testWidgets('mood screen saves and deletes the selected day', (tester) async {
    await tester.pumpWidget(host(const MoodScreen()));
    await tester.tap(find.byKey(const ValueKey('mood-5')));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.byType(PrimaryButton),
      300,
      scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
    );
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    expect(fit.moodEntries, hasLength(1));
    expect(fit.todayMood?.mood, 5);

    await tester.pumpWidget(host(const MoodScreen()));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('mood-delete')),
      300,
      scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
    );
    await tester.tap(find.byKey(const ValueKey('mood-delete')));
    await tester.pump();
    expect(fit.moodEntries, isEmpty);
    await tester.pump(const Duration(milliseconds: 401));
  });

  testWidgets('Home check-in is visible only while mood tracking is enabled', (tester) async {
    await tester.pumpWidget(host(const HomeScreen()));
    await tester.pump();
    expect(find.byKey(const ValueKey('home-mood-check-in')), findsNothing);

    fit.setMoodTrackingEnabled(true);
    await tester.pumpWidget(host(const HomeScreen()));
    await tester.pump();
    expect(find.byKey(const ValueKey('home-mood-check-in')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 401));
  });
}
