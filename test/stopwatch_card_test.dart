import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/stopwatch_card.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(MaterialApp(
        theme: ThemeData(extensions: const [GymColors.dark]),
        home: Scaffold(body: Center(child: child)),
      ));

  testWidgets('compact and standard layouts keep their respective dimensions and colors', (tester) async {
    await pump(tester, const StopwatchCard(compact: true));
    final compactContainers = tester
        .widgetList<Container>(find.descendant(of: find.byType(StopwatchCard), matching: find.byType(Container)))
        .toList();
    expect(compactContainers.first.padding, const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6));
    expect((compactContainers.first.decoration! as BoxDecoration).color, GymColors.dark.bgRaised2);
    expect(tester.getSize(find.descendant(of: find.byType(StopwatchCard), matching: find.byType(Container)).last),
        const Size(38, 38));
    expect(tester.widget<Text>(find.text('00:00')).style!.fontSize, 20);
    expect((compactContainers.last.decoration! as BoxDecoration).color, GymColors.dark.magenta);

    await pump(tester, const StopwatchCard());
    final standardContainers = tester
        .widgetList<Container>(find.descendant(of: find.byType(StopwatchCard), matching: find.byType(Container)))
        .toList();
    expect(standardContainers.first.padding, const EdgeInsets.symmetric(horizontal: 18, vertical: 16));
    expect((standardContainers.first.decoration! as BoxDecoration).color, GymColors.dark.bgRaised);
    expect(tester.getSize(find.descendant(of: find.byType(StopwatchCard), matching: find.byType(Container)).last),
        const Size(44, 44));
    expect(tester.widget<Text>(find.text('00:00')).style!.fontSize, 28);
  });

  testWidgets('compact timer controls still toggle between play and pause', (tester) async {
    await pump(tester, const StopwatchCard(compact: true));
    expect(find.byIcon(PhosphorIconsFill.play), findsOneWidget);
    await tester.tap(find.byIcon(PhosphorIconsFill.play));
    await tester.pump();
    expect(find.byIcon(PhosphorIconsFill.pause), findsOneWidget);
    await tester.tap(find.byIcon(PhosphorIconsFill.pause));
    await tester.pump();
    expect(find.byIcon(PhosphorIconsFill.play), findsOneWidget);
  });
}