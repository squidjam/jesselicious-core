import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/theme/app_colors.dart';
import 'package:jesselicious/widgets/note_folder.dart';
import 'package:jesselicious/widgets/ui_kit.dart';

void main() {
  testWidgets('note-folder editor uses the shared fading scroll on short screens', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 420));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [GymColors.dark]),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showNoteFolderEditor(context),
            child: const Text('New folder'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('New folder'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SheetScroll), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}