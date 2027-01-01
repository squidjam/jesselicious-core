import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/day_clock.dart';
import 'package:jesselicious/widgets/health_cards.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/ui_kit.dart';

void main() {
  tearDown(() {
    dayCutoffHour = 0;
    setAppLanguage('en');
  });

  test('health dates use the logical day across midnight and year boundaries', () {
    setAppLanguage('en');
    dayCutoffHour = 4;
    final now = DateTime(2026, 1, 1, 2);
    expect(healthWhen(DateTime(2026, 1, 1, 1), now: now), t.noteToday);
    expect(healthWhen(DateTime(2025, 12, 31, 2), now: now), t.noteYesterday);
    expect(healthWhen(DateTime(2025, 12, 29, 12), now: now), t.shortDate(DateTime(2025, 12, 29)));
  });

  testWidgets('health picker uses the shared fading scroll container', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => showHealthPicker(context), child: const Text('Open health picker')),
        ),
      ),
    ));
    await tester.tap(find.text('Open health picker'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(SheetScroll), findsOneWidget);
  });
}