import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/jesselicious_app.dart';
import 'native/heart_monitor_gateway.dart';
import 'native/librepods_gateway.dart';
import 'native/wear_ongoing_gateway.dart';
import 'services/alarm_store.dart';
import 'services/auto_backup.dart';
import 'services/byok_ai_service.dart';
import 'services/byok_credential_store.dart';
import 'services/device_kind.dart';
import 'services/home_widget_bridge.dart';
import 'services/nutrition_widgets.dart';
import 'services/live_workout.dart';
import 'services/live_recovery.dart';
import 'services/local_store.dart';
import 'services/media_store.dart';
import 'services/app_icon.dart';
import 'services/nfc_tags.dart';
import 'services/graphics_mode.dart';
import 'services/heart_monitor.dart';
import 'services/librepods_monitor.dart';
import 'services/librepods_session_sync.dart';
import 'services/rest_alarm.dart';
import 'services/screen_awake.dart';
import 'state/fit_state.dart';
import 'services/quick_tiles.dart';
import 'services/watch_phone.dart';
import 'services/wear_ongoing.dart';
import 'wear/wear_app.dart';
import 'wear/wear_surfaces.dart';
import 'wear/wear_sync.dart';
import 'widgets/byok_ai_scope.dart';
import 'widgets/heart_monitor_scope.dart';
import 'widgets/librepods_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    ),
  );

  await initializeDateFormatting();
  await Store.instance.init();
  await MediaStore.init();
  await AlarmStore.init();
  await RestAlarm.instance.init();
  GraphicsMode.load();
  AppIcon.load();
  fit.loadFromStore();
  unawaited(fit.syncRecoveryNotice());
  NfcTags.load();
  fit.syncPhotoReminder();
  fit.syncMeasureReminder();
  fit.syncTrainReminder();

  final watch = await DeviceKind.isWatch();
  _onWatch = watch;
  final monitor = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? HeartMonitorController(watch ? NativeHeartMonitorGateway.watch() : NativeHeartMonitorGateway())
      : null;
  final librePods = !watch && !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? LibrePodsMonitor(NativeLibrePodsGateway())
      : null;
  if (monitor != null) unawaited(monitor.initialize());
  if (librePods != null) unawaited(librePods.initialize());
  void sessionSideEffects() => _sessionSideEffects(monitor, librePods);
  fit.addListener(sessionSideEffects);
  sessionSideEffects();

  if (watch) {
    WearSurfaces.watch();
    unawaited(WearSync.instance.init());
    runApp(HeartMonitorScope(monitor: monitor, child: const WearApp()));
    GraphicsMode.watchFirstFrame();
    return;
  }

  fit.onWidgetsShouldUpdate = HomeWidgetBridge.update;
  NutritionWidgets.watch(HomeWidgetBridge.update);
  AutoBackup.instance.init();
  unawaited(WatchPhone.init());
  unawaited(QuickTiles.init());
  final supportsByok =
      !kIsWeb &&
      !watch &&
      (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);
  final app = supportsByok
      ? ByokAiScope(
          service: ByokAiService(credentials: SecureByokCredentialStore()),
          child: const JesseliciousApp(),
        )
      : const JesseliciousApp();
  runApp(
    HeartMonitorScope(
      monitor: monitor,
      child: LibrePodsScope(monitor: librePods, child: const JesseliciousApp()),
    ),
  );

  GraphicsMode.watchFirstFrame();
  WidgetsBinding.instance.addPostFrameCallback((_) => HomeWidgetBridge.update());
}

bool _onWatch = false;
final _wearOngoing = WearOngoing(const NativeWearOngoingGateway());

void _sessionSideEffects(HeartMonitorController? monitor, LibrePodsMonitor? librePods) {
  if (!_onWatch) {
    LiveWorkout.sync();
    LiveRecovery.sync();
  }
  final live = fit.isSessionActive && fit.session?.manual == false;
  ScreenAwake.keepOn(fit.keepScreenOn && live);
  if (_onWatch) {
    unawaited(
      _wearOngoing.sync(live ? (fit.session?.name ?? 'Jesselicious') : null).catchError((Object error) {
        debugPrint('Wear ongoing activity unavailable: $error');
      }),
    );
  }
  syncLibrePodsSession(librePods);
  if (monitor != null) {
    final session = fit.session;
    monitor.sync(
      owner: session,
      live: session != null && !session.complete && !session.manual,
      deviceId: _onWatch ? (fit.wearHeart ? 'watch' : '') : fit.strapId,
    );
    final stats = monitor.stats;
    if (session != null && session.complete && stats != null) fit.fileHeart(stats);
  }
}
