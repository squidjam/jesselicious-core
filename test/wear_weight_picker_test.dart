import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/wear/wear_weight_picker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('metric and imperial parts, rounding, rollover, and bounds are stable', () {
    expect(WearWeightPicker.partsFor(false), [0, 25, 50, 75]);
    expect(WearWeightPicker.partsFor(true), [0, 50]);
    expect(WearWeightPicker.valueOf(102, 75), 102.75);
    expect(WearWeightPicker.split(102.75, false), (102, 3));
    expect(WearWeightPicker.split(102.88, false), (103, 0));
    expect(WearWeightPicker.split(102.74, true), (102, 1));
    expect(WearWeightPicker.split(102.75, true), (103, 0));
    expect(WearWeightPicker.split(-4, false), (0, 0));
    expect(WearWeightPicker.split(999, true), (500, 0));
  });

  testWidgets('wear wheel starts on the shown weight and returns its selected value', (tester) async {
    setAppLanguage('en');
    double? picked;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => WearWeightPicker(shown: 68.75, lb: false, onPick: (value) => picked = value),
            )),
            child: const Text('Open weight picker'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open weight picker'));
    await tester.pumpAndSettle();
    expect(find.text('68'), findsOneWidget);
    expect(find.text('75'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(picked, 68.75);
  });
}