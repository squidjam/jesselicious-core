import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/ui_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('TinySwitch honors reduce-motion without changing its local timing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [GymColors.dark]),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const Scaffold(body: Center(child: TinySwitch(on: true))),
        ),
      ),
    );
    final reduced = tester.widget<AnimatedContainer>(
      find.descendant(of: find.byType(TinySwitch), matching: find.byType(AnimatedContainer)),
    );
    expect(reduced.duration, Duration.zero);

    await pump(tester, const TinySwitch(on: false));
    final normal = tester.widget<AnimatedContainer>(
      find.descendant(of: find.byType(TinySwitch), matching: find.byType(AnimatedContainer)),
    );
    expect(normal.duration, const Duration(milliseconds: 140));
  });

  testWidgets('Pressable collapses motion under the system preference', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [GymColors.dark]),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Center(child: Pressable(onTap: () {}, child: const Text('Press'))),
          ),
        ),
      ),
    );
    final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    expect(scale.duration, Duration.zero);
  });

  testWidgets('OptionGroup keyboard mode is opt-in and keeps touch selection', (tester) async {
    var selected = 0;
    await pump(
      tester,
      OptionGroup([OptionItem('Choose', onTap: () => selected++)], keyboard: true, scroll: true),
    );
    expect(find.byType(InkWell), findsOneWidget);
    expect(find.byType(ScrollFade), findsOneWidget);
    await tester.tap(find.text('Choose'));
    expect(selected, 1);

    await pump(tester, OptionGroup([OptionItem('Default', onTap: () {})]));
    expect(find.byType(InkWell), findsNothing);
    expect(find.byType(ScrollFade), findsNothing);
  });

  testWidgets('GhostButton highlight uses the local teal palette', (tester) async {
    await pump(tester, GhostButton(label: 'Selected', icon: Icons.check, onTap: () {}, highlight: true));
    final container = tester.widget<Container>(
      find.descendant(of: find.byType(GhostButton), matching: find.byType(Container)),
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.color, GymColors.dark.tealSoft);
    expect(decoration.border, Border.all(color: GymColors.dark.teal, width: GymColors.dark.denseBorderWidth));
  });

  testWidgets('LinkButton exposes an accessible tap target', (tester) async {
    var taps = 0;
    await pump(tester, LinkButton('More information', onTap: () => taps++));
    expect(find.byWidgetPredicate((w) => w is Semantics && w.properties.button == true), findsOneWidget);
    await tester.tap(find.text('More information'));
    expect(taps, 1);
  });

  testWidgets('Pill supports an optional icon and long press', (tester) async {
    var longPresses = 0;
    await pump(
      tester,
      Pill(
        label: 'Example',
        bg: GymColors.dark.bgRaised2,
        fg: GymColors.dark.text,
        onTap: () {},
        icon: Icons.check,
        onLongPress: () => longPresses++,
      ),
    );
    expect(find.byIcon(Icons.check), findsOneWidget);
    await tester.longPress(find.text('Example'));
    expect(longPresses, 1);
  });

  testWidgets('SoftCard keeps its local border default and offers an explicit border', (tester) async {
    await pump(tester, const SoftCard(child: Text('Default')));
    Container card() => tester.widget<Container>(
      find.descendant(of: find.byType(SoftCard), matching: find.byType(Container)),
    );
    expect(
      (card().decoration! as BoxDecoration).border,
      Border.all(color: GymColors.dark.border.withValues(alpha: 0.16), width: GymColors.dark.cardBorderWidth),
    );

    await pump(tester, const SoftCard(child: Text('No border'), border: false));
    expect((card().decoration! as BoxDecoration).border, isNull);

    await pump(tester, const SoftCard(child: Text('Clipped'), border: true, clip: true));
    final border = tester.widget<DecoratedBox>(
      find.descendant(of: find.byType(SoftCard), matching: find.byType(DecoratedBox)),
    );
    expect(border.position, DecorationPosition.foreground);
    expect(find.descendant(of: find.byType(SoftCard), matching: find.byType(ClipRRect)), findsOneWidget);
  });

  test('light card decoration uses the sticker border and hard shadow tokens', () {
    final decoration = neoCardDecoration(GymColors.light, radius: 20);
    expect(
      decoration.border,
      Border.all(color: GymColors.light.border, width: GymColors.light.cardBorderWidth),
    );
    expect(decoration.boxShadow?.single.color, GymColors.light.cardShadow);
    expect(decoration.boxShadow?.single.offset, GymColors.light.cardShadowOffset);
    expect(decoration.boxShadow?.single.blurRadius, 0);
  });

  testWidgets('FadedStrip supports caller-selected gaps and horizontal scrolling', (tester) async {
    await pump(
      tester,
      const SizedBox(width: 120, height: 50, child: FadedStrip(itemCount: 4, gap: 18, itemBuilder: _tile)),
    );
    expect(tester.widget<FadedStrip>(find.byType(FadedStrip)).gap, 18);
    expect(tester.widget<ListView>(find.byType(ListView)).scrollDirection, Axis.horizontal);
    await tester.drag(find.byType(ListView), const Offset(-60, 0));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

Widget _tile(BuildContext context, int index) => SizedBox(width: 50, child: Text('$index'));
