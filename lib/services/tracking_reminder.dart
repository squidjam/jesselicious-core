import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'notif_sound.dart';
import 'train_reminder.dart';

class TrackingReminder {
  TrackingReminder._();
  static final TrackingReminder instance = TrackingReminder._();

  static const _moodId = 1120;
  static const _periodId = 1121;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool enabled = true;

  Future<void> cancelMood() async {
    try { await _plugin.cancel(id: _moodId); } catch (_) {}
  }

  Future<void> cancelPeriod() async {
    try { await _plugin.cancel(id: _periodId); } catch (_) {}
  }

  Future<void> scheduleMood(DateTime at) => _schedule(
        id: _moodId,
        at: at,
        title: 'Mood check-in',
        body: 'A quiet reminder to log how today felt.',
        channel: 'mood_reminder',
      );

  Future<void> schedulePeriod(DateTime at) => _schedule(
        id: _periodId,
        at: at,
        title: 'Period log',
        body: 'Review or update your local cycle log if anything changed.',
        channel: 'period_reminder',
      );

  Future<void> _schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    required String channel,
  }) async {
    if (!enabled || !at.isAfter(DateTime.now())) return;
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: atLocal(at),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            NotifSound.channelOf(channel, SoundGroup.other),
            'Tracking reminders',
            channelDescription: 'Optional reminders for locally stored wellbeing logs.',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            playSound: NotifSound.plays(SoundGroup.other),
            sound: NotifSound.soundOf(SoundGroup.other),
          ),
          iOS: const DarwinNotificationDetails(presentAlert: true, presentBanner: true, presentList: true),
        ),
        androidScheduleMode: await reminderMode(_plugin),
      );
    } catch (e) {
      debugPrint('Could not schedule tracking reminder: $e');
    }
  }
}
