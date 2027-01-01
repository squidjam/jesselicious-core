import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/widgets/celebration.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    fit.seasonalDecorations = true;
    fit.calmMotion = false;
  });

  tearDown(() {
    fit.seasonalDecorations = true;
    fit.calmMotion = false;
  });

  Future<void> trigger(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => celebrate(context, colors: [Colors.amber, Colors.pink]),
              child: const Text('Celebrate'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Celebrate'));
    await tester.pump();
  }

  testWidgets('celebrations use confetti', (tester) async {
    await trigger(tester);
    expect(find.byType(Confetti), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 4700));
    await tester.pump();
  });

  testWidgets('the legacy seasonal preference does not suppress confetti', (tester) async {
    fit.seasonalDecorations = false;
    await trigger(tester);
    expect(find.byType(Confetti), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 3500));
  });

  testWidgets('calm motion preserves confetti and haptics', (tester) async {
    final calls = <MethodCall>[];
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') calls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    fit.calmMotion = true;
    await trigger(tester);
    expect(find.byType(Confetti), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(calls.map((call) => call.arguments), [
      'HapticFeedbackType.heavyImpact',
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.lightImpact',
    ]);
    await tester.pump(const Duration(milliseconds: 3200));
  });

  testWidgets('reduced motion suppresses the celebration overlay', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => celebrate(context, colors: [Colors.amber]),
                child: const Text('Celebrate'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Celebrate'));
    await tester.pump();
    expect(find.byType(Confetti), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
  });
}
