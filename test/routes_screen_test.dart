import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/route_track.dart';
import 'package:jesselicious/models/saved_route.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/routes_screen.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/route_trace.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    setAppLanguage('en');
    fit.onboarded = true;
    fit.sessions.clear();
    fit.savedRoutes.clear();
    fit.viewedSavedRouteId = null;
    fit.resetRoute('home');
  });

  testWidgets('route catalog renders its import action and empty state', (tester) async {
    await tester.pumpWidget(_localizedApp(const RoutesScreen()));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(t.routesTitle), findsWidgets);
    expect(find.bySemanticsLabel(t.routesImport), findsOneWidget);
    expect(find.text(t.routeLibraryEmpty), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved route detail renders track summary and management actions', (tester) async {
    final route = SavedRoute(
      id: 'route-smoke',
      name: 'Riverside loop',
      activityType: 'Outdoor Run',
      recordedAt: DateTime(2026, 12, 30),
      durationSec: 600,
      track: RouteTrack(
        const [
          RoutePoint(40, -3, t: 0, ele: 15),
          RoutePoint(40.001, -3, t: 300, ele: 21),
          RoutePoint(40.002, -3, t: 600, ele: 18),
        ],
        climb: 6,
        kmSplits: const [300, 300],
      ),
    );
    fit.savedRoutes.add(route);
    fit.openSavedRoute(route.id);

    await tester.pumpWidget(_localizedApp(const RouteDetailScreen()));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(route.name), findsWidgets);
    expect(find.byType(RouteTrace), findsOneWidget);
    expect(find.text(t.healthElevation), findsOneWidget);
    expect(find.text('6 m'), findsOneWidget);
    expect(find.text('1 km'), findsOneWidget);
    expect(find.text('2 km'), findsOneWidget);
    expect(find.bySemanticsLabel(t.routesAttachWorkout), findsOneWidget);
    expect(find.bySemanticsLabel(t.routesRename), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('route catalog shows monthly totals and rolling running bests', (tester) async {
    final now = DateTime.now();
    fit.sessions.add(
      LoggedSession(now.copyWith(hour: 12), 1500, [
          LoggedExercise('run', 'Run', 'cardio', [LoggedSet(0, 0, km: 5, sec: 1500)]),
        ])
        ..route = RouteTrack(
          const [RoutePoint(40, -3, t: 0), RoutePoint(40.005, -3, t: 1500)],
          kmSplits: const [300, 320, 310, 290, 280],
        ),
    );

    await tester.pumpWidget(_localizedApp(const RoutesScreen()));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(t.healthDistance), findsOneWidget);
    expect(find.text(t.timeCaps), findsOneWidget);
    expect(find.text(t.recapBest), findsOneWidget);
    expect(find.text('1 km'), findsOneWidget);
    expect(find.text('5 km'), findsOneWidget);
    expect(find.text('25:00'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

Widget _localizedApp(Widget home) => MaterialApp(
  theme: AppTheme.dark,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: home,
);
