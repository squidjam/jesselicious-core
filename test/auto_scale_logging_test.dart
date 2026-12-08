import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/app/jesselicious_app.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/workout.dart';
import 'package:jesselicious/services/auto_scale_logging.dart';
import 'package:jesselicious/services/ble_scale.dart';
import 'package:jesselicious/services/local_store.dart';
import 'package:jesselicious/state/fit_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Transport implements BleScaleTransport {
  final candidateEvents = StreamController<BleScaleCandidate>.broadcast(sync: true);
  final measurementEvents = StreamController<BleScaleMeasurement>.broadcast(sync: true);
  final stateEvents = StreamController<Map<String, dynamic>>.broadcast(sync: true);
  bool scanning = false;
  bool paired = true;
  int automaticScans = 0;
  int disconnects = 0;
  final connections = <String>[];

  @override
  Stream<BleScaleCandidate> get candidates => candidateEvents.stream;
  @override
  Stream<BleScaleMeasurement> get measurements => measurementEvents.stream;
  @override
  Stream<Map<String, dynamic>> get states => stateEvents.stream;

  @override
  Future<BleScaleStatus> status() async => BleScaleStatus(
    supported: true,
    enabled: true,
    scanGranted: true,
    connectGranted: true,
    scanning: scanning,
    pairedAddresses: paired ? const ['saved'] : const [],
  );

  @override
  Future<bool> startScan({bool diagnostics = false, bool automatic = false}) async {
    scanning = true;
    if (automatic) automaticScans++;
    return true;
  }

  @override
  Future<void> stopScan() async => scanning = false;

  @override
  Future<String> connect(String address) async {
    scanning = false;
    connections.add(address);
    return 'connecting';
  }

  @override
  Future<void> disconnect() async {
    disconnects++;
  }

  Future<void> close() async {
    await candidateEvents.close();
    await measurementEvents.close();
    await stateEvents.close();
  }
}

BleScaleCandidate _candidate(String address, {bool paired = true}) => BleScaleCandidate(
  address: address,
  name: 'Scale',
  rssi: -50,
  standard: false,
  driver: 'silvergear-tuya',
  connectable: true,
  paired: paired,
  services: const [],
);

BleScaleMeasurement _measurement(String address, {bool current = true, double kg = 80}) =>
    BleScaleMeasurement(
      address: address,
      source: 'silvergear-tuya',
      weightKg: kg,
      at: DateTime.now(),
      currentTimestamp: current,
      sampleAt: DateTime.now(),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => setAppLanguage('en'));

  test('connects saved scales in foreground and suspends for manual use', () async {
    final transport = _Transport();
    final saved = <BleScaleMeasurement>[];
    final logger = AutoScaleLogging(transport, saved.add);
    logger.setForeground(true);
    await Future<void>.delayed(Duration.zero);
    expect(transport.automaticScans, 1);

    transport.candidateEvents.add(_candidate('unpaired', paired: false));
    transport.candidateEvents.add(_candidate('saved'));
    await Future<void>.delayed(Duration.zero);
    expect(transport.connections, ['saved']);
    transport.measurementEvents.add(_measurement('saved'));
    transport.measurementEvents.add(_measurement('saved'));
    expect(saved, hasLength(1));

    await logger.beginManual();
    transport.candidateEvents.add(_candidate('other'));
    transport.measurementEvents.add(_measurement('saved'));
    expect(transport.connections, ['saved']);
    expect(saved, hasLength(1));
    await logger.endManual();
    await Future<void>.delayed(Duration.zero);
    expect(transport.automaticScans, 2);
    transport.candidateEvents.add(_candidate('saved'));
    expect(transport.connections, ['saved']);

    logger.setForeground(false);
    await Future<void>.delayed(Duration.zero);
    transport.candidateEvents.add(_candidate('other'));
    expect(transport.connections, ['saved']);
    expect(transport.disconnects, greaterThan(0));
    await logger.dispose();
    await transport.close();
  });

  test('does not save a reading with an invalid device timestamp', () async {
    final transport = _Transport();
    final saved = <BleScaleMeasurement>[];
    final errors = <String>[];
    final logger = AutoScaleLogging(transport, saved.add);
    final subscription = logger.messages.listen(errors.add);
    logger.setForeground(true);
    await Future<void>.delayed(Duration.zero);
    transport.candidateEvents.add(_candidate('saved'));
    await Future<void>.delayed(Duration.zero);
    transport.measurementEvents.add(_measurement('saved', current: false));
    await Future<void>.delayed(Duration.zero);
    expect(saved, isEmpty);
    expect(errors, [t.bleScaleAutoStaleReading]);
    await subscription.cancel();
    await logger.dispose();
    await transport.close();
  });

  test('does not save a timestamped reading that is too old', () async {
    final transport = _Transport();
    final saved = <BleScaleMeasurement>[];
    final logger = AutoScaleLogging(transport, saved.add);
    logger.setForeground(true);
    await Future<void>.delayed(Duration.zero);
    transport.candidateEvents.add(_candidate('saved'));
    await Future<void>.delayed(Duration.zero);
    final now = DateTime.now();
    transport.measurementEvents.add(
      BleScaleMeasurement(
        address: 'saved',
        source: 'silvergear-tuya',
        weightKg: 80,
        at: now,
        currentTimestamp: true,
        sampleAt: now.subtract(const Duration(seconds: 31)),
      ),
    );
    expect(saved, isEmpty);
    await logger.dispose();
    await transport.close();
  });

  test('does not scan automatically without a saved scale', () async {
    final transport = _Transport()..paired = false;
    final logger = AutoScaleLogging(transport, (_) {});
    logger.setForeground(true);
    await Future<void>.delayed(Duration.zero);
    expect(transport.automaticScans, 0);
    await logger.dispose();
    await transport.close();
  });

  test('a stalled connection is stopped and reported', () async {
    final transport = _Transport();
    final errors = <String>[];
    final logger = AutoScaleLogging(transport, (_) {}, connectionTimeout: const Duration(milliseconds: 10));
    final subscription = logger.messages.listen(errors.add);
    logger.setForeground(true);
    await Future<void>.delayed(Duration.zero);
    transport.candidateEvents.add(_candidate('saved'));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(transport.disconnects, greaterThan(0));
    expect(errors, [t.bleScaleAutoTimeout]);
    await subscription.cancel();
    await logger.dispose();
    await transport.close();
  });

  test('suppresses matching readings within two minutes, including after restart', () {
    final now = DateTime(2026, 1, 1, 12);
    BleScaleMeasurement reading(DateTime at, double kg) => BleScaleMeasurement(
      address: 'saved',
      source: 'silvergear-tuya',
      weightKg: kg,
      at: at,
      currentTimestamp: true,
    );
    final entries = [BodyweightEntry(now, 80)];
    expect(hasRecentScaleReading(entries, reading(now.add(const Duration(minutes: 2)), 80.04)), isTrue);
    expect(hasRecentScaleReading(entries, reading(now.add(const Duration(seconds: 121)), 80)), isFalse);
    expect(hasRecentScaleReading(entries, reading(now.add(const Duration(seconds: 30)), 80.1)), isFalse);
  });

  test('saves to bodyweight history and avoids duplicates after reload', () async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    final reading = _measurement('saved');
    saveAutomaticScaleReading(reading);
    await Future<void>.delayed(Duration.zero);
    fit.loadFromStore();
    expect(fit.bodyweight, hasLength(1));
    saveAutomaticScaleReading(reading);
    expect(fit.bodyweight, hasLength(1));
    expect(fit.bodyweight.single.kg, 80);
  });

  testWidgets('scale errors appear above the app controls', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    fit.resetAllData();
    fit.onboarded = true;
    fit.resetRoute('home');
    fit.setTextSize('large');
    await tester.pumpWidget(const JesseliciousApp());
    await tester.pump();
    AutoScaleLogging.instance.setForeground(true);

    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'jesselicious/ble_scale',
      const StandardMethodCodec().encodeMethodCall(MethodCall('error', {
        'message': t.bleScaleAutoStaleReading,
      })),
      (_) {},
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    final message = find.text(t.bleScaleAutoStaleReading);
    expect(message, findsOneWidget);
    expect(tester.getTopLeft(message).dy, lessThan(200));
    expect(tester.renderObject<RenderParagraph>(message).didExceedMaxLines, isFalse);
    final toastClip = find.ancestor(of: message, matching: find.byType(ClipRRect)).first;
    expect(tester.getBottomLeft(message).dy, lessThanOrEqualTo(tester.getBottomLeft(toastClip).dy));
    expect(find.byType(SnackBar), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
  });
}
