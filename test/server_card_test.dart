import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/services/server/server_link.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/server_card.dart';
import 'package:jesselicious/widgets/ui_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('server card exposes the self-host guide as a semantic link button', (tester) async {
    ServerLink.instance.available = false;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: const Scaffold(body: SingleChildScrollView(child: ServerCard())),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(t.webPhoneGuide), findsOneWidget);
    expect(find.byType(LinkButton), findsOneWidget);
    expect(find.text(t.webSignOut), findsNothing);
    expect(find.byWidgetPredicate((w) => w is Semantics && w.properties.button == true), findsWidgets);
  });
}