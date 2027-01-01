import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/tool_detail_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.setUnits('kg');
    fit.openTool('bf');
    setAppLanguage('en');
  });

  testWidgets('body-fat inputs follow the selected sex', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: AnimatedBuilder(
          animation: fit,
          builder: (_, _) => Scaffold(body: ToolDetailScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(t.bfAbdomen), findsOneWidget);
    expect(find.text(t.bfHipWide), findsNothing);
    expect(find.text(t.ageLabel), findsNothing);
    expect(find.text(t.weightLabel), findsNothing);

    final female = find.text(t.female);
    await tester.ensureVisible(female);
    await tester.tap(female);
    await tester.pumpAndSettle();

    expect(fit.bfSex, 'female');
    expect(find.text(t.bfWaistNarrow), findsOneWidget);
    expect(find.text(t.bfHipWide), findsOneWidget);
  });

  testWidgets('calorie activity recommendations can be applied', (tester) async {
    fit.openTool('cal');
    final now = DateTime.now();
    for (var i = 0; i < 6; i++) {
      fit.sessions.add(LoggedSession(now.subtract(Duration(days: i)), 1800, const []));
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: AnimatedBuilder(
          animation: fit,
          builder: (_, _) => Scaffold(body: ToolDetailScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final suggestion = find.text(t.activityWorkoutSuggestion(t.activityName('Light')));
    expect(suggestion, findsOneWidget);
    await tester.tap(suggestion);
    await tester.pumpAndSettle();
    expect(fit.calActivity, 1.375);
  });
}
