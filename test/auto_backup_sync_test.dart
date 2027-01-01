import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/services/auto_backup.dart';
import 'package:jesselicious/services/backup_zip.dart' show kBackupJsonEntry;
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:jesselicious/theme/app_theme.dart';
import 'package:jesselicious/widgets/auto_backup_sheet.dart';
import 'package:jesselicious_sync/jesselicious_sync.dart' as app_sync;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sync/sync.dart' as tracked_sync;

class _TestPathProvider extends PathProviderPlatform {
  _TestPathProvider(this.path);

  final String path;

  @override
  Future<String?> getTemporaryPath() async => path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final backup = AutoBackup.instance;
  late Directory temp;
  late PathProviderPlatform originalPaths;
  final channel = const MethodChannel('jesselicious/backup');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    temp = await Directory.systemTemp.createTemp('jesselicious_sync_backup');
    originalPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _TestPathProvider(temp.path);
    AutoBackup.supportedForTesting = true;
    backup.mode = AutoBackupMode.off;
    backup.folderUri = 'content://sync-folder';
    backup.device = 'device-a';
    backup.lastAt = null;
    backup.failed = false;
    backup.ledger = tracked_sync.SyncLedger();
  });

  tearDown(() async {
    backup.setMode(AutoBackupMode.off);
    backup.folderUri = '';
    AutoBackup.supportedForTesting = null;
    PathProviderPlatform.instance = originalPaths;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    if (temp.existsSync()) await temp.delete(recursive: true);
  });

  tearDownAll(backup.dispose);

  testWidgets('automatic sync mode is distinct from the manual sync action', (tester) async {
    setAppLanguage('en');
    await tester.binding.setSurfaceSize(const Size(500, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showAutoBackupSheet(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text(t.backupContinuousSync), findsOneWidget);
    expect(find.text(t.backupContinuousSyncHint), findsOneWidget);
    expect(find.text(t.autoBackupSync), findsOneWidget);
    expect(find.text(t.autoBackupSyncHint), findsOneWidget);
  });

  test('sync pulls before writing a ledger archive and retries a failed write', () async {
    final events = <String>[];
    final firstWrite = Completer<Uint8List>();
    final retryWrite = Completer<Uint8List>();
    var writes = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      events.add(call.method);
      if (call.method == 'list') return <String>[];
      if (call.method == 'write') {
        final args = call.arguments as Map;
        final bytes = await File(args['path'] as String).readAsBytes();
        writes++;
        if (writes == 1) {
          firstWrite.complete(bytes);
          return false;
        }
        retryWrite.complete(bytes);
        return true;
      }
      return null;
    });

    backup.setMode(AutoBackupMode.sync);
    final first = await firstWrite.future.timeout(const Duration(seconds: 10));
    await Future<void>.delayed(Duration.zero);
    await backup.syncNow();
    final retry = await retryWrite.future.timeout(const Duration(seconds: 10));
    await Future<void>.delayed(Duration.zero);

    for (final bytes in [first, retry]) {
      final archive = ZipDecoder().decodeBytes(bytes);
      expect(archive.findFile(tracked_sync.syncLedgerEntry), isNotNull);
    }
    expect(writes, 2);
    expect(events, ['list', 'write', 'list', 'write']);
  });

  test('sync pulls a peer archive once and ignores its own archive', () async {
    final remoteState = jsonDecode(jsonEncode(Store.finite(fit.toJson()))) as Map<String, dynamic>;
    final localUnits = remoteState['units'];
    final remoteUnits = localUnits == 'kg' ? 'lb' : 'kg';
    remoteState['units'] = remoteUnits;
    final remoteAt = DateTime.now().add(const Duration(minutes: 1));
    final remoteLedger = tracked_sync.SyncLedger()..observe(remoteState, remoteAt.millisecondsSinceEpoch);
    final remoteZip = ZipEncoder().encodeBytes(
      Archive()
        ..addFile(ArchiveFile.string(kBackupJsonEntry, jsonEncode(remoteState)))
        ..addFile(
          ArchiveFile.string(tracked_sync.syncLedgerEntry, jsonEncode(remoteLedger.exportJson())),
        ),
    );
    backup.device = 'devicea';
    final events = <String>[];
    var reads = 0;
    List<String>? listedNames;
    final random = math.Random.secure();
    final peerDevice = String.fromCharCodes(List.generate(12, (_) => 97 + random.nextInt(26)));
    final peerName = app_sync.syncName(peerDevice, remoteAt);
    final ownName = app_sync.syncName('devicea', remoteAt);
    expect(app_sync.SyncFile.parse(peerName)?.device, peerDevice);
    expect(app_sync.newestByDevice([ownName, peerName], self: backup.device).keys, [peerDevice]);
    final peerFile = File('${temp.path}/$peerName');
    await peerFile.writeAsBytes(remoteZip);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      events.add(call.method);
      if (call.method == 'list') {
        listedNames = [ownName, peerName];
        return listedNames;
      }
      if (call.method == 'read') {
        final args = call.arguments as Map;
        expect(args['name'], peerName);
        await File(args['path'] as String).writeAsBytes(await peerFile.readAsBytes());
        reads++;
        return true;
      }
      return null;
    });
    backup.forgetHistory();
    backup.mode = AutoBackupMode.sync;

    final merged = await backup.pull();
    expect(listedNames, [ownName, peerName]);
    expect(events, ['list', 'read']);
    expect(reads, 1);
    expect(merged, 1);
    expect(fit.units, remoteUnits);
    expect(await backup.pull(), 0);
    expect(reads, 1);
    expect(events, ['list', 'read', 'list']);
  });
}
