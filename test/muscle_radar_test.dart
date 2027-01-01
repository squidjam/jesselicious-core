import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/muscle_radar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    fit.resetAllData();
    fit.onboarded = true;
    setAppLanguage('en');
  });

  testWidgets('muscle radar handles empty history and selects a loaded axis', (tester) async {
    Future<void> pumpCard(Key key) async => tester.pumpWidget(MaterialApp(
          theme: ThemeData(extensions: const [GymColors.dark]),
          home: Scaffold(body: SingleChildScrollView(child: MuscleRadarCard(key: key))),
        ));

    await pumpCard(const ValueKey('empty'));
    expect(tester.takeException(), isNull);
    expect(find.text(t.radarEmpty), findsOneWidget);

    final bench = fit.matchExerciseByName('Bench Press')!;
    fit.sessions.add(LoggedSession(DateTime.now().subtract(const Duration(days: 1)), 0, [
      LoggedExercise(bench.id, bench.name, bench.primary, [LoggedSet(5, 60)]),
    ]));
    fit.persistNow();
    expect(fit.muscleSetsBetween(shiftDays(todayDate(), -29), DateTime.now().add(const Duration(minutes: 1)))['chest'], 1);
    await pumpCard(const ValueKey('loaded'));
    expect(tester.takeException(), isNull);
    expect(find.text(t.radarEmpty), findsNothing);
    final chest = find.bySemanticsLabel(RegExp('${t.muscle('chest')} ·'));
    expect(chest, findsOneWidget);
    await tester.tap(chest);
    await tester.pumpAndSettle();
    expect(find.textContaining('${t.muscle('chest')} ·'), findsOneWidget);
  });
}