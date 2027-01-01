import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/dialogs.dart';
import 'package:jesselicious/widgets/ui_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('numeric dialog titles ellipsize for both plain and switch variants', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const title = 'A very long exercise progress title that must never push the numeric input beyond its dialog boundary';
    final display = titleCase(title);

    for (final withSwitch in [false, true]) {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(extensions: const [GymColors.dark]),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                askNumberOr(
                  context,
                  title: title,
                  initial: '60',
                  decimal: false,
                  switchIcon: withSwitch ? Icons.swap_horiz : null,
                  switchLabel: withSwitch ? 'Switch mode' : null,
                );
              },
              child: const Text('Open numeric dialog'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('Open numeric dialog'));
      await tester.pumpAndSettle();

      final heading = tester.widget<Text>(find.text(display));
      expect(heading.maxLines, 2);
      expect(heading.overflow, TextOverflow.ellipsis);
      expect(tester.renderObject<RenderParagraph>(find.text(display)).didExceedMaxLines, isTrue);
      Navigator.of(tester.element(find.text(display))).pop();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 600));
    }
  });
}