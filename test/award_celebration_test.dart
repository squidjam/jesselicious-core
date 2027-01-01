import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/award_celebration.dart';
import 'package:jesselicious/widgets/medal.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('award share card is built only after the entrance animation settles', (tester) async {
    final card = find.byWidgetPredicate((widget) => widget is Positioned && widget.left == -1400);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Scaffold(body: AwardCelebration(id: AwardId.workouts10, onClose: () {})),
    ));
    expect(tester.takeException(), isNull);
    expect(card, findsNothing);
    expect(Medal.paused, isTrue);

    await tester.pump(const Duration(milliseconds: 950));
    expect(card, findsOneWidget);
    expect(Medal.paused, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(Medal.paused, isFalse);
  });
}