import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart' as day_clock;
import 'package:jesselicious/screens/start_sheet.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/ui_kit.dart' show SheetScroll;

void main() {
  setUp(() {
    fit.routines.clear();
    fit.weeklyPlan.clear();
    fit.planExtras.clear();
    fit.route = 'home';
    setAppLanguage('en');
  });

  testWidgets('start sheet uses logical today and shared fading scroll', (tester) async {
    final oldCutoff = day_clock.dayCutoffHour;
    addTearDown(() => day_clock.dayCutoffHour = oldCutoff);
    final now = DateTime.now();
    day_clock.dayCutoffHour = now.hour < 23 ? now.hour + 1 : 23;
    final today = day_clock.todayDate();

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark, home: const Scaffold(body: StartSheet())),
    );

    expect(find.text(t.longDate(today)), findsOneWidget);
    expect(find.byType(SheetScroll), findsOneWidget);
    expect(find.text(t.orStartFrom.toUpperCase()), findsNothing);
  });
}