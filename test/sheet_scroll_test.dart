import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/widgets/ui_kit.dart';

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: const MediaQueryData(),
    child: ScrollConfiguration(behavior: const ScrollBehavior(), child: child),
  ),
);

void main() {
  testWidgets('SheetScroll does not fade content that fits', (tester) async {
    await tester.pumpWidget(
      _host(
        const Center(
          child: SizedBox(height: 120, child: SheetScroll(child: SizedBox(height: 80))),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ShaderMask), findsNothing);
  });

  testWidgets('SheetScroll fades overflowing content and scrolls', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _host(
        Center(
          child: SizedBox(
            height: 120,
            child: SheetScroll(controller: controller, child: const SizedBox(height: 500)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.position.maxScrollExtent, greaterThan(0));
    controller.jumpTo(controller.position.maxScrollExtent / 2);
    await tester.pumpAndSettle();

    expect(controller.offset, greaterThan(0));
    expect(find.byType(ShaderMask), findsOneWidget);
  });
}
