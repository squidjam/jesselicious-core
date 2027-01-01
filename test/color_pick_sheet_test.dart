import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/color_pick_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('color picker adjusts HSV and returns the selected color', (tester) async {
    Color? selected;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => selected = await askColor(context, Colors.teal),
            child: const Text('Pick color'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Pick color'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final drags = find.byWidgetPredicate((widget) => widget is GestureDetector && widget.onPanDown != null);
    expect(drags, findsNWidgets(2));
    final square = drags.first;
    final origin = tester.getTopLeft(square);
    final size = tester.getSize(square);
    await tester.tapAt(origin + Offset(size.width * 0.72, size.height * 0.28));
    await tester.pump();
    await tester.tap(find.text(t.useValue));
    await tester.pumpAndSettle();

    expect(selected, isNotNull);
    expect(selected, isNot(Colors.teal));
  });
}