import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart' as day_clock;
import 'package:jesselicious/models/route_track.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/history_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/route_trace.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
  });

  testWidgets('history calendar marks the configured logical today', (tester) async {
    day_clock.dayCutoffHour = 6;
    addTearDown(() => day_clock.dayCutoffHour = 0);
    fit.historyMonth = DateTime(2026, 2);
    final now = DateTime(2026, 3, 1, 2);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: HistoryScreen(now: () => now)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final day = find.byKey(const ValueKey('history-day-2026-2-28'));
    await tester.ensureVisible(day);
    final cell = tester.widget<Container>(day).decoration! as BoxDecoration;
    expect(cell.border, isNotNull);
    expect((cell.border! as Border).top.width, 1.4);
  });

  testWidgets('history groups and labels a workout by its logical day across months', (tester) async {
    day_clock.dayCutoffHour = 6;
    addTearDown(() => day_clock.dayCutoffHour = 0);
    setAppLanguage('en');
    fit.historyMonth = DateTime(2026, 2);
    fit.sessions.add(LoggedSession(DateTime(2026, 3, 1, 2, 30), 0, [], name: 'Late workout'));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: HistoryScreen(now: () => DateTime(2026, 3, 1, 8))),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final day = find.byKey(const ValueKey('history-day-2026-2-28'));
    await tester.ensureVisible(day);
    final cell = tester.widget<Container>(day).decoration! as BoxDecoration;
    expect(cell.color, tester.element(day).gc.teal);

    final card = find.byType(WorkoutHistoryCard);
    expect(card, findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('28')), findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.text(t.weekdayShort(DateTime.saturday).toUpperCase())),
      findsOneWidget,
    );
    expect(find.descendant(of: card, matching: find.text('1')), findsNothing);
  });

  testWidgets('history shows an attached route without hiding workout details', (tester) async {
    setAppLanguage('en');
    final track = RouteTrack(const [RoutePoint(40, -3), RoutePoint(40.001, -3)]);
    final session = LoggedSession(DateTime(2026, 2, 28, 12), 600, [
      LoggedExercise('run', 'Outdoor Run', 'Legs', [LoggedSet(0, 0, km: 2)]),
    ], route: track);
    fit.sessions.add(session);
    fit.exerciseDistance['run'] = 'mi';

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: WorkoutHistoryCard(session: session)),
      ),
    );
    await tester.pump();

    expect(tester.widget<RouteTrace>(find.byType(RouteTrace)).track, same(track));
    expect(find.text(fit.distanceLabelFor('run', 2)), findsOneWidget);
    expect(find.text('8:03 /mi'), findsOneWidget);
    expect(find.text('Outdoor Run'), findsWidgets);

    await tester.tap(find.byType(WorkoutHistoryCard));
    expect(fit.viewedSession, same(session));
  });

  testWidgets('route preview displays cycling speed using the logged set duration', (tester) async {
    setAppLanguage('en');
    final session = LoggedSession(DateTime(2026, 2, 28, 12), 3600, [
      LoggedExercise('bike', 'Bike', 'Legs', [LoggedSet(0, 0, km: 10, sec: 1800)]),
    ], route: RouteTrack(const [RoutePoint(40, -3), RoutePoint(40.001, -3)]));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: WorkoutHistoryCard(session: session)),
      ),
    );
    expect(find.text('20.0 km/h'), findsOneWidget);

    fit.exerciseDistance['bike'] = 'mi';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: WorkoutHistoryCard(session: session)),
      ),
    );
    expect(find.text('12.4 mph'), findsOneWidget);
  });

  testWidgets('route preview omits pace for zero duration', (tester) async {
    final session = LoggedSession(DateTime(2026, 2, 28, 12), 0, [
      LoggedExercise('run', 'Run', 'Legs', [LoggedSet(0, 0, km: 2, sec: 0)]),
    ], route: RouteTrack(const [RoutePoint(40, -3), RoutePoint(40.001, -3)]));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: WorkoutHistoryCard(session: session)),
      ),
    );
    expect(find.textContaining('/km'), findsNothing);
    expect(find.textContaining('/mi'), findsNothing);
  });

  testWidgets('history previews only drawable tracks and falls back to track distance', (tester) async {
    final session = LoggedSession(DateTime(2026, 2, 28, 12), 600, [], route: RouteTrack([]));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: WorkoutHistoryCard(session: session)),
      ),
    );
    expect(find.byType(RouteTrace), findsNothing);

    session.route = null;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: WorkoutHistoryCard(session: session)),
      ),
    );
    expect(find.byType(RouteTrace), findsNothing);

    final track = RouteTrack(const [RoutePoint(40, -3), RoutePoint(40.001, -3)]);
    session.route = track;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: WorkoutHistoryCard(session: session)),
      ),
    );
    expect(find.byType(RouteTrace), findsOneWidget);
    expect(find.text(fit.distanceLabel(track.length / 1000)), findsOneWidget);
  });
}
