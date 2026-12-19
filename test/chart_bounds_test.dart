import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/charts.dart';

void main() {
  testWidgets('chart axis labels omit floating-point noise', (tester) async {
    final bounds = niceBounds([61.9, 62.6]);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Scaffold(
        body: SizedBox(
          height: 200,
          child: ChartScale(
            bounds: bounds,
            stops: const (0.1, 0.9),
            label: fmt,
            child: const SizedBox(),
          ),
        ),
      ),
    ));

    expect(find.text('61.8'), findsOneWidget);
    expect(find.text('62.2'), findsOneWidget);
    expect(find.text('62.6'), findsOneWidget);
    expect(bounds.$1, lessThanOrEqualTo(61.9));
    expect(bounds.$2, greaterThanOrEqualTo(62.6));
  });

  testWidgets('chart axis labels preserve meaningful precision', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Scaffold(
        body: SizedBox(
          height: 200,
          child: ChartScale(
            bounds: const (123456789012.6, 123456789013.6),
            stops: const (0.1, 0.9),
            label: fmt,
            child: const SizedBox(),
          ),
        ),
      ),
    ));

    expect(find.text('123456789012.6'), findsOneWidget);
    expect(find.text('123456789013.6'), findsOneWidget);
  });
}
