import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/race_sheet.dart';
import 'package:jesselicious/widgets/rolling_text.dart';
import 'package:jesselicious/widgets/ui_kit.dart';

void main() {
  testWidgets('race sheet keeps Jesselicious positive tone and uses fading scrolling', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: const Scaffold(body: Center(child: RaceChip(delta: 0.1))),
    ));
    final rolling = tester.widget<RollingText>(find.byType(RollingText));
    expect(rolling.style.color, GymColors.dark.lavender);

    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => showRaceSheet(context), child: const Text('Open race')),
        ),
      ),
    ));
    await tester.tap(find.text('Open race'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(SheetScroll), findsOneWidget);
  });
}