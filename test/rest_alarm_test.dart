import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';
import 'package:jesselicious/models/phase_clock.dart';
import 'package:jesselicious/models/recovery.dart';
import 'package:jesselicious/services/progress_reminder.dart';
import 'package:jesselicious/services/rest_alarm.dart';
import 'package:jesselicious/state/fit_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  late List<MethodCall> calls;
  late bool platformSaysEnabled;
  late List<Map<String, Object?>> pending;
  late List<Map<String, Object?>> active;

  setUp(() {
    calls = [];
    platformSaysEnabled = true;
    pending = [];
    active = [];
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      switch (call.method) {
        case 'areNotificationsEnabled':
          return platformSaysEnabled;
        case 'requestNotificationsPermission':
          return platformSaysEnabled;
        case 'initialize':
          return true;
        case 'pendingNotificationRequests':
          return pending;
        case 'getActiveNotifications':
          return active;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  List<String> methods() => calls.map((c) => c.method).toList();

  Map<String, dynamic> scheduleArgs() =>
      (calls.firstWhere((c) => c.method == 'zonedSchedule').arguments as Map).cast<String, dynamic>();

  Future<void> ready() async {
    await RestAlarm.instance.init();
    calls.clear();
  }

  test('init reaches the platform', () async {
    await RestAlarm.instance.init();
    expect(methods(), contains('initialize'));
  });

  test('scheduling actually reaches the platform', () async {
    await ready();
    await RestAlarm.instance.schedule(const Duration(seconds: 90));
    expect(methods(), contains('zonedSchedule'), reason: 'si esto falta, para Android el aviso no existe');
  });

  test('it schedules even when the platform claims notifications are off', () async {
    await ready();
    platformSaysEnabled = false;
    await RestAlarm.instance.schedule(const Duration(seconds: 90));
    expect(methods(), contains('zonedSchedule'), reason: 'no nos negamos la alarma a nosotros mismos');
  });

  test('the permission is asked once, not on every set', () async {
    await ready();
    await RestAlarm.instance.schedule(const Duration(seconds: 90));
    await RestAlarm.instance.schedule(const Duration(seconds: 90));
    await RestAlarm.instance.schedule(const Duration(seconds: 90));
    expect(methods().where((m) => m == 'requestNotificationsPermission').length, lessThanOrEqualTo(1));
  });

  test('it uses alarmClock — the mode Doze and MIUI cannot defer', () async {
    await ready();
    await RestAlarm.instance.schedule(const Duration(seconds: 90));
    final specifics = (scheduleArgs()['platformSpecifics'] as Map).cast<String, dynamic>();
    expect(specifics['scheduleMode'], 'alarmClock');
  });

  test('the alarm lands in the future, in real time', () async {
    await ready();
    final before = DateTime.now();
    await RestAlarm.instance.schedule(const Duration(seconds: 90));

    final when = DateTime.parse(scheduleArgs()['scheduledDateTimeISO8601'] as String);
    final delta = when.difference(before).inSeconds;
    expect(delta, closeTo(90, 5), reason: 'un instante mal calculado = no suena');
  });

  test('the notification is an alarm, so it is loud', () async {
    await ready();
    await RestAlarm.instance.schedule(const Duration(seconds: 90));
    final specifics = (scheduleArgs()['platformSpecifics'] as Map).cast<String, dynamic>();
    expect(specifics['importance'], Importance.max.value);
    expect(specifics['playSound'], true);
    expect(specifics['fullScreenIntent'], true);
    expect(specifics['channelId'], 'rest_timer');
  });

  test('cancel reaches the platform', () async {
    await ready();
    await RestAlarm.instance.cancel();
    expect(methods(), contains('cancel'));
  });

  test('skipping the rest wins the race against a pending schedule', () async {
    await ready();
    final pending = RestAlarm.instance.schedule(const Duration(seconds: 90));
    await RestAlarm.instance.cancel();
    await pending;

    final scheduledAfterCancel = calls
        .skipWhile((c) => c.method != 'cancel')
        .any((c) => c.method == 'zonedSchedule');
    expect(scheduledAfterCancel, false);
  });

  group('#565 recovery phase alarms', () {
    List<Map<String, dynamic>> args(String method) => [
      for (final call in calls.where((call) => call.method == method))
        (call.arguments as Map).cast<String, dynamic>(),
    ];

    Map<String, dynamic> android(Map<String, dynamic> arguments) =>
        (arguments['platformSpecifics'] as Map).cast<String, dynamic>();

    RecoverySession saunaAgo(int seconds) => RecoverySession(
      kind: 'sauna',
      clock: PhaseClock(
        plan: recoveryPlan('sauna', heat: 600, rest: 120, rounds: 2),
        startedAt: DateTime.now().subtract(Duration(seconds: seconds)),
      ),
    );

    setUp(() => setAppLanguage('es'));
    tearDown(() => setAppLanguage('en'));

    test('schedules every remaining phase end as an alarm', () async {
      await ready();
      final before = DateTime.now();
      await RestAlarm.instance.scheduleRecovery(saunaAgo(650));
      final alerts = args('zonedSchedule');
      expect(alerts.map((alert) => alert['id']), [1202, 1203]);
      expect(alerts.map((alert) => android(alert)['channelId']).toSet(), {'recovery_timer'});
      expect(alerts.map((alert) => android(alert)['scheduleMode']).toSet(), {'alarmClock'});
      final first = DateTime.parse(alerts.first['scheduledDateTimeISO8601'] as String);
      expect(first.difference(before).inSeconds, closeTo(70, 3));
      expect(alerts.last['body'], t.breathDone);
    });

    test('phase alarms describe the next phase and time out when that phase ends', () async {
      await ready();
      await RestAlarm.instance.scheduleRecovery(saunaAgo(650));
      final alerts = args('zonedSchedule');
      expect(alerts.first['body'], t.notifRecoveryPhaseNow(t.recoveryRest, t.recoveryHeat));
      expect(android(alerts.first)['timeoutAfter'], 600000);
      expect(android(alerts.last)['timeoutAfter'], isNull);
    });

    test('cold recovery alerts at its goal and schedules nothing past the goal', () async {
      await ready();
      final cold = RecoverySession.start('cold', recoveryPlan('cold', heat: 120), DateTime.now());
      await RestAlarm.instance.scheduleRecovery(cold);
      expect(args('zonedSchedule').single['body'], t.notifRecoveryGoal);
      calls.clear();
      final past = RecoverySession.start(
        'cold',
        recoveryPlan('cold', heat: 120),
        DateTime.now().subtract(const Duration(minutes: 3)),
      );
      await RestAlarm.instance.scheduleRecovery(past);
      expect(args('zonedSchedule'), isEmpty);
    });

    test('a paused recovery has no pending phase alarms', () async {
      await ready();
      final session = saunaAgo(10);
      await RestAlarm.instance.scheduleRecovery(session.withClock(session.clock.pause(DateTime.now())));
      expect(args('zonedSchedule'), isEmpty);
      expect(methods(), contains('pendingNotificationRequests'));
    });

    test('cancelRecoveryPhase cancels only the requested phase notification', () async {
      await ready();
      await RestAlarm.instance.cancelRecoveryPhase(2);

      expect(calls.where((call) => call.method == 'cancel').map((call) => (call.arguments as Map)['id']), [
        1203,
      ]);
    });

    test('muting rest does not mute sauna phase alarms', () async {
      await ready();
      RestAlarm.instance.style = 'vibrate';
      await RestAlarm.instance.scheduleRecovery(saunaAgo(0));
      await RestAlarm.instance.schedule(const Duration(seconds: 90));
      RestAlarm.instance.style = 'loud';
      final channels = args('zonedSchedule').map((alert) => android(alert)['channelId']).toSet();
      expect(channels, {'recovery_timer_vibrate', 'rest_timer_vibrate'});
    });

    test('cancelling wins against a phase schedule that has not started', () async {
      await ready();
      final pendingSchedule = RestAlarm.instance.scheduleRecovery(saunaAgo(0));
      await RestAlarm.instance.cancelRecovery();
      await pendingSchedule;
      expect(args('zonedSchedule'), isEmpty);
    });

    test('cancelling midway through scheduling leaves no later alarms', () async {
      await ready();
      var first = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call);
        if (call.method == 'zonedSchedule' && first) {
          first = false;
          unawaited(RestAlarm.instance.cancelRecovery());
        }
        return switch (call.method) {
          'pendingNotificationRequests' => pending,
          'getActiveNotifications' => active,
          'areNotificationsEnabled' || 'requestNotificationsPermission' || 'initialize' => true,
          _ => null,
        };
      });
      await RestAlarm.instance.scheduleRecovery(saunaAgo(0));
      await pumpEventQueue();
      expect(args('zonedSchedule'), hasLength(1));
    });

    test('ending recovery clears only its pending and active alarms', () async {
      await ready();
      pending = [
        {'id': 1203},
        {'id': 1001},
      ];
      active = [
        {'id': 1201},
        {'id': 1200},
        {'id': 1004},
      ];
      await RestAlarm.instance.cancelRecovery();
      final cancelled = calls
          .where((call) => call.method == 'cancel')
          .map((call) => (call.arguments as Map)['id'])
          .toSet();
      expect(cancelled, {1201, 1203});
    });

    test('the live recovery notification counts up', () async {
      final session = saunaAgo(100);
      await ProgressReminder.instance.showRecovery(session);
      final shown = args('show').single;
      expect(shown['id'], 1200);
      expect(shown['title'], t.recoveryKindSauna);
      final details = android(shown);
      expect(details['channelId'], 'recovery_live');
      expect(details['ongoing'], true);
      expect(details['usesChronometer'], true);
      expect(details['chronometerCountDown'], false);
      expect(details['when'], session.clock.startedAt.millisecondsSinceEpoch);
    });

    test('a paused live recovery notification has no clock', () async {
      final session = saunaAgo(100);
      await ProgressReminder.instance.showRecovery(session.withClock(session.clock.pause(DateTime.now())));
      expect(android(args('show').single)['usesChronometer'], false);
    });

    test('fasting notifications keep their existing countdown behavior', () async {
      final start = DateTime.now();
      final end = start.add(const Duration(hours: 16));
      await ProgressReminder.instance.showFast(start, end);
      final live = android(args('show').single);
      expect(live['channelId'], 'fasting_live');
      expect(live['usesChronometer'], true);
      expect(live['chronometerCountDown'], true);
      expect(live['ongoing'], true);
      expect(live['when'], end.millisecondsSinceEpoch);
      final done = android(args('zonedSchedule').single);
      expect(done['ongoing'], false);
      expect(done['autoCancel'], true);
      expect(done['usesChronometer'], false);
      expect(done['enableVibration'], true);
    });

    test('FitState recovery notice sync schedules restored live state', () async {
      await ready();
      fit.recoveryLive = saunaAgo(0);
      addTearDown(() => fit.recoveryLive = null);

      await fit.syncRecoveryNotice();

      expect(args('zonedSchedule'), isNotEmpty);
    });
  });
}
