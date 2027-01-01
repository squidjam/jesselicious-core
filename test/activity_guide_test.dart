import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/activity_guide.dart';

void main() {
  setUp(() {
    fit.sessions.clear();
    fit.calActivity = 1.2;
    setAppLanguage('en');
  });

  tearDown(() {
    fit.sessions.clear();
    setAppLanguage('en');
  });

  testWidgets('hides the suggestion when there is no recent workout history', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: ActivityGuide(value: fit.calActivity, onPick: fit.setCalActivity),
        ),
      ),
    );

    expect(find.text('Desk work and little or no training · ×1.2'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('a workout-based suggestion applies the selected activity level', (tester) async {
    final now = DateTime.now();
    for (var i = 0; i < 6; i++) {
      fit.sessions.add(LoggedSession(now.subtract(Duration(days: i)), 1800, const []));
    }
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: ActivityGuide(value: fit.calActivity, onPick: fit.setCalActivity),
        ),
      ),
    );

    final suggestion = find.text('Use Light, suggested from your workouts');
    expect(suggestion, findsOneWidget);
    await tester.tap(suggestion);
    await tester.pump();
    expect(fit.calActivity, 1.375);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: ActivityGuide(value: fit.calActivity, onPick: fit.setCalActivity),
        ),
      ),
    );
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('describes each selected activity level', (tester) async {
    final descriptions = {
      1.375: 'Training 1–2 days per week · ×1.375',
      1.55: 'Training 3–5 days per week · ×1.55',
      1.725: 'Training 6–7 days per week or a physical job · ×1.725',
    };
    for (final entry in descriptions.entries) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: ActivityGuide(value: entry.key, onPick: (_) {}),
          ),
        ),
      );
      expect(find.text(entry.value), findsOneWidget);
    }
  });

  testWidgets('formats the activity factor for the selected locale', (tester) async {
    setAppLanguage('de');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: ActivityGuide(value: 1.375, onPick: (_) {})),
      ),
    );
    expect(find.text('Training an 1–2 Tagen pro Woche · ×1,375'), findsOneWidget);
  });
}
