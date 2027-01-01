import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/year_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => setAppLanguage('en'));

  testWidgets('year recap pill is a neutral, artwork-free control', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: YearPill(year: 2026)),
      ),
    );

    expect(find.text('2026'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });
}
