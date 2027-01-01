import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/day_off_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    dayCutoffHour = 0;
    setAppLanguage('en');
  });

  Future<void> open(WidgetTester tester, DateTime day, DateTime today) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showDayOffSheet(context, day, today: today),
            child: const Text('Open day off'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open day off'));
    await tester.pumpAndSettle();
  }

  testWidgets('a date before the configured cutoff remains today, not future', (tester) async {
    setAppLanguage('en');
    dayCutoffHour = 4;
    await open(tester, DateTime(2026, 1, 1, 2), DateTime(2026, 1, 1, 1));
    expect(tester.takeException(), isNull);
    expect(find.text(t.dayOffTrained), findsOneWidget);
  });

  testWidgets('a date after the logical day remains future', (tester) async {
    setAppLanguage('en');
    dayCutoffHour = 4;
    await open(tester, DateTime(2026, 1, 1, 8), DateTime(2026, 1, 1, 1));
    expect(tester.takeException(), isNull);
    expect(find.text(t.dayOffTrained), findsNothing);
  });
}