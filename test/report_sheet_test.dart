import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/models/day_clock.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/report_sheet.dart';
import 'package:jesselicious/widgets/ui_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    dayCutoffHour = 0;
    fit.resetAllData();
  });

  test('preset report ranges end on the logical date', () {
    dayCutoffHour = 4;
    final range = ReportSheet.lastDaysRange(7, now: DateTime(2026, 12, 14, 2));
    expect(range.end, DateTime(2026, 12, 13));
    expect(range.start, DateTime(2026, 12, 7));
    expect(range.duration.inDays, 6);
  });

  testWidgets('ReportSheet uses the shared fading scroll container', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark,
      home: const Scaffold(body: ReportSheet()),
    ));
    expect(tester.takeException(), isNull);
    expect(find.byType(SheetScroll), findsOneWidget);
  });
}