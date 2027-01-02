import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/services/app_icon.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/app_icon_sheet.dart';
import 'package:jesselicious/widgets/ui_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app-icon sheet keeps every local icon option inside SheetScroll', (tester) async {
    setAppLanguage('en');
    AppIcon.current.value = 'default';
    AppIcon.available = false;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => showAppIconSheet(context), child: const Text('Open app icons')),
        ),
      ),
    ));
    await tester.tap(find.text('Open app icons'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SheetScroll), findsOneWidget);
    expect(find.byType(FadedStrip), findsNWidgets(2));
    expect(find.byType(AppIconThumb).evaluate().length, lessThanOrEqualTo(AppIcon.styles.length));
    expect(AppIcon.styles.map((style) => style.id), containsAll(['verticons', 'monoicons']));
    expect(appIconName('verticons'), t.appIconVerticons);
    expect(appIconName('monoicons'), t.appIconMonoicons);
    expect(find.text(t.appIconNote), findsOneWidget);
  });
}