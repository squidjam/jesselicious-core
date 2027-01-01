import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/screens/settings_screen.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/services/workout_import.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/hevy_paste_sheet.dart';
import 'package:jesselicious/widgets/import_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const workout = 'Push\nNov 19, 2026 at 8:08 PM\n\nBench Press\nSet 1: 60 kg x 8';
  var clipboardReads = 0;
  var failClipboard = false;
  ImportResult? imported;

  setUp(() {
    setAppLanguage('en');
    clipboardReads = 0;
    failClipboard = false;
    imported = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method != 'Clipboard.getData') return null;
        clipboardReads++;
        if (failClipboard) throw PlatformException(code: 'clipboard');
        return {'text': workout};
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => imported = await showHevyPasteSheet(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('reads clipboard only when requested and imports the parsed workout', (tester) async {
    await open(tester);
    expect(clipboardReads, 0);
    expect(find.text(t.import), findsNothing);

    await tester.tap(find.widgetWithText(TextButton, t.pasteAction));
    await tester.pumpAndSettle();
    expect(clipboardReads, 1);
    expect(find.text(t.exerciseCount(1)), findsNothing);
    expect(find.textContaining(t.exerciseCount(1)), findsOneWidget);
    expect(find.text('Push'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, t.import));
    await tester.pumpAndSettle();
    expect(imported?.format, ImportFormat.hevy);
    final session = imported!.sessions.single;
    expect(session.date, DateTime(2026, 11, 19, 20, 8));
    expect(session.exercises.single.name, 'Bench Press');
    expect(session.exercises.single.sets.single.weightKg, 60);
    expect(session.exercises.single.sets.single.reps, 8);
  });

  testWidgets('clipboard failures are visible and manual entry remains available', (tester) async {
    failClipboard = true;
    await open(tester);
    await tester.tap(find.widgetWithText(TextButton, t.pasteAction));
    await tester.pumpAndSettle();
    expect(find.text(t.healthReadFailed), findsOneWidget);
    expect(find.text(t.import), findsNothing);

    await tester.enterText(find.byType(TextFormField), 'not a workout');
    await tester.pump();
    expect(find.text(t.nothingToImport), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), workout);
    await tester.pump();
    expect(find.text(t.healthReadFailed), findsNothing);
    expect(find.widgetWithText(FilledButton, t.import), findsOneWidget);
  });

  testWidgets('empty and invalid input cannot be imported', (tester) async {
    await open(tester);
    expect(find.widgetWithText(FilledButton, t.import), findsNothing);
    await tester.enterText(find.byType(TextFormField), 'not a workout');
    await tester.pump();
    expect(find.text(t.nothingToImport), findsOneWidget);
    expect(find.widgetWithText(FilledButton, t.import), findsNothing);
    expect(imported, isNull);
  });

  testWidgets('import remains reachable with a mobile keyboard open', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await open(tester);
    await tester.enterText(find.byType(TextFormField), workout);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    final import = find.widgetWithText(FilledButton, t.import);
    await tester.ensureVisible(import);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(import).dy, lessThanOrEqualTo(500));
    await tester.tap(import);
    await tester.pumpAndSettle();
    expect(imported?.sessions, hasLength(1));
  });

  testWidgets('date selection preserves the workout time', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextFormField), workout);
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, t.fullDate(DateTime(2026, 11, 19, 20, 8))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, t.import));
    await tester.pumpAndSettle();
    expect(imported!.sessions.single.date, DateTime(2026, 11, 20, 20, 8));
  });

  testWidgets('settings imports a pasted workout through the existing import path', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MediaQuery(
          data: MediaQueryData(size: Size(800, 600), disableAnimations: true),
          child: Scaffold(body: SettingsScreen(section: 'data')),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(ImportCard));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final paste = find.widgetWithText(TextButton, t.pasteAction);
    await tester.ensureVisible(paste);
    await tester.pump();
    await tester.tap(paste);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byType(TextFormField), workout);
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, t.import));
    await tester.pump(const Duration(milliseconds: 400));
    expect(fit.sessions, hasLength(1));
    expect(fit.sessions.single.date, DateTime(2026, 11, 19, 20, 8));
    expect(fit.sessions.single.exercises.single.sets.single.reps, 8);
  });
}
