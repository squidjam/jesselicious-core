import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/l10n.dart';
import '../models/recovery.dart';
import 'headphones.dart';
import 'supplement_reminder.dart';
import 'host.dart';

class RestAlarm {
  RestAlarm._();
  static final RestAlarm instance = RestAlarm._();

  static const _id = 1001;
  static const _haptics = MethodChannel('jesselicious/haptics');
  static final _pattern = Int64List.fromList([0, 350, 180, 350, 180, 600]);

  String style = 'loud';

  AndroidNotificationDetails get _android => switch (style) {
    'quiet' => AndroidNotificationDetails(
      'rest_timer_quiet',
      t.notifRestChannel,
      channelDescription: t.notifRestChannelWhy,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      playSound: true,
      enableVibration: true,
      vibrationPattern: _pattern,
      audioAttributesUsage: AudioAttributesUsage.notification,
      visibility: NotificationVisibility.public,
    ),
    'vibrate' => AndroidNotificationDetails(
      'rest_timer_vibrate',
      t.notifRestChannel,
      channelDescription: t.notifRestChannelWhy,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      playSound: false,
      enableVibration: true,
      vibrationPattern: _pattern,
      visibility: NotificationVisibility.public,
    ),
    _ => AndroidNotificationDetails(
      'rest_timer',
      t.notifRestChannel,
      channelDescription: t.notifRestChannelWhy,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
      playSound: true,
      enableVibration: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      fullScreenIntent: true,
      visibility: NotificationVisibility.public,
    ),
  };

  AndroidNotificationDetails _recoveryAndroid(int? timeoutAfter) => switch (style) {
    'quiet' => AndroidNotificationDetails(
      'recovery_timer_quiet',
      t.recoveryTitle,
      channelDescription: t.recoverySettingHint,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      playSound: true,
      enableVibration: true,
      vibrationPattern: _pattern,
      audioAttributesUsage: AudioAttributesUsage.notification,
      visibility: NotificationVisibility.public,
      timeoutAfter: timeoutAfter,
    ),
    'vibrate' => AndroidNotificationDetails(
      'recovery_timer_vibrate',
      t.recoveryTitle,
      channelDescription: t.recoverySettingHint,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      playSound: false,
      enableVibration: true,
      vibrationPattern: _pattern,
      visibility: NotificationVisibility.public,
      timeoutAfter: timeoutAfter,
    ),
    _ => AndroidNotificationDetails(
      'recovery_timer',
      t.recoveryTitle,
      channelDescription: t.recoverySettingHint,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
      playSound: true,
      enableVibration: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      fullScreenIntent: true,
      visibility: NotificationVisibility.public,
      timeoutAfter: timeoutAfter,
    ),
  };

  AndroidNotificationDetails get _androidAlert => AndroidNotificationDetails(
    'rest_timer_alert',
    t.notifAlertChannel,
    channelDescription: t.notifAlertChannelWhy,
    importance: Importance.max,
    priority: Priority.high,
    category: AndroidNotificationCategory.alarm,
    playSound: false,
    enableVibration: false,
    visibility: NotificationVisibility.public,
  );

  DarwinNotificationDetails get _darwin => DarwinNotificationDetails(
    presentAlert: true,
    presentBanner: true,
    presentList: true,
    presentSound: style != 'vibrate',
    sound: style == 'vibrate' ? null : 'rest_over.wav',
    interruptionLevel: InterruptionLevel.timeSensitive,
  );

  DarwinNotificationDetails get _darwinAlert => const DarwinNotificationDetails(
    presentAlert: true,
    presentBanner: true,
    presentList: true,
    presentSound: false,
  );

  final _plugin = FlutterLocalNotificationsPlugin();

  AudioPlayer? _player;
  AudioPlayer? _warm;
  bool _phones = false;
  String? customSoundPath;

  Source get _source {
    final p = customSoundPath;
    if (p != null && p.isNotEmpty) return DeviceFileSource(p);
    return AssetSource('audio/rest_over.wav');
  }

  bool _ready = false;
  bool _permissionAsked = false;
  int _generation = 0;
  static const _recoveryFirstId = 1201;
  static const _recoverySlots = 40;
  Future<void> _recoveryQueue = Future<void>.value();
  int _recoveryGeneration = 0;

  Future<void> syncRecovery(RecoverySession? live) {
    if (!_ready) return Future<void>.value();
    final generation = ++_recoveryGeneration;
    final next = _recoveryQueue.then((_) async {
      if (generation != _recoveryGeneration) return;
      final pending = await _plugin.pendingNotificationRequests();
      final active = await _plugin.getActiveNotifications();
      final ids = {for (final item in pending) item.id, for (final item in active) item.id};
      for (final id in ids) {
        if (id == null || id < _recoveryFirstId || id >= _recoveryFirstId + _recoverySlots) continue;
        await _plugin.cancel(id: id);
      }
      if (generation != _recoveryGeneration || live == null || live.clock.paused) return;
      await ensurePermission();
      if (generation != _recoveryGeneration) return;
      if (!await notificationsAllowed()) {
        debugPrint('Recovery notifications are disabled');
        return;
      }
      String phaseName(String phase) => switch (phase) {
        'heat' => t.recoveryHeat,
        'cold' => t.recoveryCold,
        _ => t.recoveryRest,
      };
      final plan = live.clock.plan;
      final otherPending = pending
          .where((item) => item.id < _recoveryFirstId || item.id >= _recoveryFirstId + _recoverySlots)
          .length;
      final budget = onIOS ? (50 - otherPending).clamp(0, _recoverySlots) : _recoverySlots;
      if (budget == 0) debugPrint('No remaining notification slots for recovery');
      for (final end in live.clock.endsAt(DateTime.now()).take(budget)) {
        if (generation != _recoveryGeneration) return;
        if (end.index >= _recoverySlots) continue;
        final nextPhase = end.index + 1;
        final last = nextPhase >= plan.length;
        final body = !last
            ? t.notifRecoveryPhaseNow(phaseName(plan[end.index].$1), phaseName(plan[nextPhase].$1))
            : live.kind == 'cold'
            ? t.notifRecoveryGoal
            : t.breathDone;
        await _plugin.zonedSchedule(
          id: _recoveryFirstId + end.index,
          title: switch (live.kind) {
            'sauna' => t.recoveryKindSauna,
            'cold' => t.recoveryKindCold,
            'contrast' => t.recoveryKindContrast,
            _ => t.recoveryKindBreath,
          },
          body: body,
          scheduledDate: tz.TZDateTime.from(end.at, tz.local),
          notificationDetails: NotificationDetails(
            android: _recoveryAndroid(last ? null : plan[nextPhase].$2 * 1000),
            iOS: _darwin,
          ),
          androidScheduleMode: AndroidScheduleMode.alarmClock,
        );
      }
    });
    _recoveryQueue = next.catchError((Object error, StackTrace stack) {
      debugPrint('Unable to synchronize recovery notifications: $error');
    });
    return _recoveryQueue;
  }

  Future<void> scheduleRecovery(RecoverySession session) => syncRecovery(session);

  Future<void> cancelRecovery() => syncRecovery(null);

  Future<void> cancelRecoveryPhase(int index) async {
    if (!_ready || index < 0 || index >= _recoverySlots) return;
    try {
      await _plugin.cancel(id: _recoveryFirstId + index);
    } catch (_) {}
  }

  Future<void> init() async {
    if (_ready) return;

    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/ic_stat_jesselicious'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (r) => SupplementReminder.instance.tapped(r.payload),
        onDidReceiveBackgroundNotificationResponse: supplementActionInBackground,
      );
      _ready = true;
    } catch (e) {
      debugPrint('RestAlarm (notificaciones) no disponible: $e');
    }
    try {
      final player = AudioPlayer();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setPlayerMode(PlayerMode.mediaPlayer);
      _player = player;
      final warm = AudioPlayer();
      await warm.setReleaseMode(ReleaseMode.stop);
      await warm.setPlayerMode(PlayerMode.mediaPlayer);
      _warm = warm;
      await _applyAudioContext();
    } catch (e) {
      debugPrint('RestAlarm (audio) no disponible: $e');
    }
  }

  String? _contextFor;

  Future<void> _applyAudioContext() async {
    final player = _player;
    if (player == null) return;
    final phones = await Headphones.connected();
    _phones = phones;
    final key = '$style/$phones';
    if (_contextFor == key) return;
    final loud = style == 'loud';
    try {
      final audioContext = AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: true,
          contentType: AndroidContentType.sonification,
          usageType: phones
              ? AndroidUsageType.media
              : loud
              ? AndroidUsageType.alarm
              : AndroidUsageType.notification,
          audioFocus: AndroidAudioFocus.gainTransientMayDuck,
        ),
        iOS: AudioContextIOS(
          category: loud ? AVAudioSessionCategory.playback : AVAudioSessionCategory.ambient,
          options: const {},
        ),
      );
      await player.setAudioContext(audioContext);
      await _warm?.setAudioContext(audioContext);
      _contextFor = key;
    } catch (e) {
      debugPrint('RestAlarm (contexto de audio): $e');
    }
  }

  Future<void> _buzz() async {
    try {
      await _haptics.invokeMethod<void>('buzz');
    } catch (_) {
      try {
        HapticFeedback.heavyImpact();
      } catch (_) {}
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _androidPlugin =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _iosPlugin =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  Future<bool> notificationsAllowed() async {
    if (!_ready) return true;
    try {
      if (onIOS) {
        final options = await _iosPlugin?.checkPermissions();
        return options?.isEnabled ?? true;
      }
      return await _androidPlugin?.areNotificationsEnabled() ?? true;
    } catch (_) {
      return true;
    }
  }

  Future<bool> requestPermission() async {
    if (!_ready) return true;
    try {
      if (onIOS) {
        return await _iosPlugin?.requestPermissions(alert: true, sound: true) ?? true;
      }
      final granted = await _androidPlugin?.requestNotificationsPermission() ?? true;
      await _androidPlugin?.requestExactAlarmsPermission();
      return granted;
    } catch (e) {
      debugPrint('No se pudo pedir permiso de notificaciones: $e');
      return false;
    }
  }

  Future<void> ensurePermission() async {
    if (!_ready || _permissionAsked) return;
    _permissionAsked = true;
    await requestPermission();
  }

  Future<void> fireNow() async {
    final visible = WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    final custom = customSoundPath?.isNotEmpty ?? false;
    if (_ready && !visible && !custom && onAndroid) {
      _generation++;
      return;
    }
    await cancel();

    if (_ready && !visible) {
      try {
        await _plugin.show(
          id: _id,
          title: t.restOverTitle,
          body: t.restOverBody,
          notificationDetails: NotificationDetails(android: _androidAlert, iOS: _darwinAlert),
        );
      } catch (e) {
        debugPrint('No se pudo mostrar el aviso: $e');
      }
    }
    if (style == 'loud') {
      try {
        HapticFeedback.heavyImpact();
      } catch (_) {}
    } else {
      await _buzz();
    }
    if (style == 'vibrate') return;
    final player = _player;
    if (player == null) return;
    try {
      await _sound(player);
    } catch (e) {
      debugPrint('No se pudo reproducir el aviso: $e');
    }
  }

  Future<void> preview() async {
    final player = _player;
    if (player == null) return;
    try {
      await _sound(player);
    } catch (e) {
      debugPrint('No se pudo reproducir la vista previa: $e');
    }
  }

  Future<void> _sound(AudioPlayer player) async {
    await _applyAudioContext();
    await player.stop();
    final warm = _warm;
    if (_phones && warm != null) {
      try {
        await warm.stop();
        await warm.play(AssetSource('audio/silence.wav'), volume: 1);
        await Future<void>.delayed(const Duration(milliseconds: 450));
      } catch (_) {}
    }
    await player.play(_source, volume: 1);
  }

  Future<Duration?> probeDuration(String path) async {
    AudioPlayer? probe;
    try {
      probe = AudioPlayer();
      await probe.setReleaseMode(ReleaseMode.stop);
      await probe.setSource(DeviceFileSource(path));

      for (var i = 0; i < 10; i++) {
        final d = await probe.getDuration();
        if (d != null && d > Duration.zero) return d;
        await Future<void>.delayed(const Duration(milliseconds: 120));
      }
      return null;
    } catch (e) {
      debugPrint('No se pudo leer la duración del audio: $e');
      return null;
    } finally {
      try {
        await probe?.release();
        await probe?.dispose();
      } catch (_) {}
    }
  }

  Future<void> stopSound() async {
    try {
      await _player?.stop();
    } catch (_) {}
  }

  Future<void> schedule(Duration after) async {
    if (!_ready) return;
    final mine = ++_generation;

    await ensurePermission();
    if (mine != _generation) return;
    await _clear();
    if (mine != _generation) return;
    try {
      await _plugin.zonedSchedule(
        id: _id,
        title: t.restOverTitle,
        body: t.restOverBody,
        scheduledDate: tz.TZDateTime.now(tz.local).add(after),
        notificationDetails: NotificationDetails(android: _android, iOS: _darwin),
        androidScheduleMode: AndroidScheduleMode.alarmClock,
      );
    } catch (e) {
      debugPrint('No se pudo programar el aviso: $e');
    }
  }

  Future<void> cancel() async {
    _generation++;
    await _clear();
  }

  Future<void> _clear() async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: _id);
    } catch (_) {}
  }
}
