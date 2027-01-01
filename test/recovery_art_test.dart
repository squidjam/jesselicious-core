import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/home_folder.dart';
import 'package:jesselicious/widgets/recovery_art.dart';

void main() {
  testWidgets('compact recovery preview uses the shared fan and keeps the full preview by default', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: const Scaffold(body: Center(child: RecoveryPeek())),
    ));
    expect(tester.takeException(), isNull);
    expect(find.byType(Image), findsNWidgets(5));
    expect(find.byType(FolderFan), findsNothing);

    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: const Scaffold(body: Center(child: RecoveryPeek(compact: true))),
    ));
    expect(tester.takeException(), isNull);
    expect(find.byType(FolderFan), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(3));
  });
}