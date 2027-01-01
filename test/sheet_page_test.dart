import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/sheet_page.dart';

void main() {
  testWidgets('SheetPage badge remains visible beside a one-line ellipsized eyebrow', (tester) async {
    const eyebrow =
        'A VERY LONG SECTION LABEL THAT MUST NOT WRAP UNDER THE BADGE OR PUSH THE PAGE TITLE BELOW ITS HEADER';
    const badge = SizedBox(key: Key('sheet-badge'), width: 42, height: 15);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [GymColors.dark]),
        home: SizedBox(
          width: 320,
          height: 700,
          child: SheetPage(title: 'History', eyebrow: eyebrow, badge: badge, onBack: () {}, children: const []),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('sheet-badge')), findsOneWidget);
    final text = tester.widget<Text>(find.text(eyebrow.toUpperCase()));
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
    final paragraph = tester.renderObject<RenderParagraph>(find.text(eyebrow.toUpperCase()));
    expect(paragraph.didExceedMaxLines, isTrue);
  });

  testWidgets('SheetPage badge remains optional for existing pages', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [GymColors.dark]),
        home: SheetPage(title: 'Settings', eyebrow: 'ACCOUNT', onBack: () {}, children: const []),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('ACCOUNT'), findsOneWidget);
    expect(find.byKey(const Key('sheet-badge')), findsNothing);
  });
}