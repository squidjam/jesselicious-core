import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/charts.dart';

void main() {
  group('#549 chart axis labels', () {
    const cases = [
      [61.9, 62.6],
      [61.8, 62.5],
      [62.2, 62.6],
      [70.3, 71.1],
      [0.31, 0.47],
      [1.2, 1.9],
      [80.0, 80.0],
      [4500.0, 12800.0],
    ];

    bool clean(String s) {
      final parts = s.split(RegExp('[.,]'));
      return parts.length == 1 || parts.last.length <= 3;
    }

    test('bounds and middle mark have no floating point noise', () {
      for (final values in cases) {
        final (lo, hi) = niceBounds(values);
        final middle = tidyNumber((lo + hi) / 2);
        for (final value in [lo, hi, middle]) {
          expect(clean(fmt(value)), isTrue, reason: '$values gave ${fmt(value)}');
        }
      }
    });

    test('bounds still contain every value', () {
      for (final values in cases) {
        final (lo, hi) = niceBounds(values);
        expect(lo, lessThanOrEqualTo(values.first));
        expect(hi, greaterThanOrEqualTo(values.last));
      }
    });

    test('the weight report reads 61.8, 62.2 and 62.6 cleanly', () {
      final (lo, hi) = niceBounds([61.9, 62.6]);
      expect(fmt(lo), '61.8');
      expect(fmt(hi), '62.6');
      expect(fmt(tidyNumber((lo + hi) / 2)), '62.2');
    });
  });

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
