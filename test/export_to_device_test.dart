import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/screens/settings_screen.dart';
import 'package:jesselicious/services/backup_zip.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FilePickerFake extends FilePicker {
  String? result = 'chosen-file.zip';
  bool fail = false;
  String? name;
  Uint8List? contents;
  FilePickerResult? picked;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async => picked;

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    name = fileName;
    contents = bytes;
    if (fail) throw PlatformException(code: 'save_failed');
    return result;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _FilePickerFake picker;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    setAppLanguage('en');
    picker = _FilePickerFake();
    FilePicker.platform = picker;
  });

  test('backup export messages are readable in every supported locale', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final localizations = lookupAppLocalizations(locale);
      for (final message in [
        localizations.saveToDevice,
        localizations.fileSaved,
        localizations.fileSaveFailed,
        localizations.exportGymMane,
      ]) {
        expect(message, isNot(contains('?')), reason: 'locale: $locale');
      }
    }
    expect(lookupAppLocalizations(const Locale('de')).saveToDevice, 'Auf Gerät speichern');
    expect(lookupAppLocalizations(const Locale('ja')).saveToDevice, '端末に保存');
  });

  Future<void> openSave(WidgetTester tester, {String export = 'Export backup (ZIP)'}) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: SettingsScreen(section: 'data')),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(find.text(export));
    await tester.tap(find.text(export));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Share as a file'), findsOneWidget);
    await tester.tap(find.text('Save to device'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('saves an actual backup zip through the system picker', (tester) async {
    await openSave(tester);
    expect(picker.name, matches(r'^jesselicious-backup-\d{4}-\d{2}-\d{2}\.zip$'));
    expect(ZipDecoder().decodeBytes(picker.contents!).findFile(kBackupJsonEntry), isNotNull);
    expect(find.text('File saved'), findsOneWidget);
  });

  testWidgets('cancel does not claim that a file was saved', (tester) async {
    picker.result = null;
    await openSave(tester);
    expect(picker.contents, isNotNull);
    expect(find.text('File saved'), findsNothing);
  });

  testWidgets('save failures are shown to the user', (tester) async {
    picker.fail = true;
    await openSave(tester);
    expect(find.text('Could not export the file. Try again.'), findsOneWidget);
    expect(find.text('File saved'), findsNothing);
  });

  testWidgets('workout CSV can also be saved to the device', (tester) async {
    fit.sessions.add(
      LoggedSession(DateTime(2026, 1, 2), 60, [
        LoggedExercise('x', 'Squat', 'quads', [LoggedSet(5, 50)]),
      ]),
    );
    await openSave(tester, export: 'Export workouts (CSV)');
    expect(picker.name, matches(r'^jesselicious-workouts-\d{4}-\d{2}-\d{2}\.csv$'));
    expect(utf8.decode(picker.contents!), contains('Squat'));
    expect(find.text('File saved'), findsOneWidget);
  });

  testWidgets('exports a GymMane-compatible file to the device', (tester) async {
    await openSave(tester, export: 'Export to GymMane');
    expect(picker.name, matches(r'^gymmane-backup-\d{4}-\d{2}-\d{2}\.zip$'));
    expect(ZipDecoder().decodeBytes(picker.contents!).findFile(kLegacyBackupJsonEntry), isNotNull);
    expect(find.text('File saved'), findsOneWidget);
  });

  for (final asZip in [true, false]) {
    testWidgets('imports GymMane ${asZip ? 'ZIP' : 'JSON'} after confirmation', (tester) async {
      fit.updateProfile(name: 'Imported');
      fit.sessions.add(
        LoggedSession(DateTime(2026, 1, 2), 60, [
          LoggedExercise('x', 'Squat', 'quads', [LoggedSet(5, 50)]),
        ]),
      );
      final bytes = asZip
          ? await buildBackupZip(gymManeCompatible: true)
          : Uint8List.fromList(utf8.encode(fit.exportJson()));
      fit.resetAllData();
      fit.updateProfile(name: 'Current');
      picker.picked = FilePickerResult([
        PlatformFile(name: asZip ? 'gymmane.zip' : 'gymmane.json', size: bytes.length, bytes: bytes),
      ]);
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: SettingsScreen(section: 'data')),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Bring your workouts here'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('GymMane'), findsWidgets);
      await tester.ensureVisible(find.text('Choose file'));
      await tester.tap(find.text('Choose file'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('This replaces your current data'), findsOneWidget);
      expect(fit.profile.name, 'Current');
      if (asZip) {
        await tester.tap(find.text('Cancel').last);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(fit.profile.name, 'Current');
        await tester.tap(find.text('Bring your workouts here'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.ensureVisible(find.text('Choose file'));
        await tester.tap(find.text('Choose file'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }
      await tester.tap(find.text('Import').last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(fit.profile.name, 'Imported');
      expect(fit.sessions.single.exercises.single.name, 'Squat');
      expect(find.text('Backup imported'), findsOneWidget);
    });
  }
}
