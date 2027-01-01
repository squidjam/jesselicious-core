import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../l10n/l10n.dart';
import 'period_product_timer.dart';
import 'notif_sound.dart';
import 'train_reminder.dart';

class TrackingReminder {
  TrackingReminder._();
  static final TrackingReminder instance = TrackingReminder._();

  static const _moodId = 1120;
  static const _periodId = 1121;
  static const productCheckLeadId = 1122;
  static const productCheckOverdueId = 1123;

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void> _productQueue = Future<void>.value();
  bool enabled = true;

  Future<void> cancelMood() async {
    try {
      await _plugin.cancel(id: _moodId);
    } catch (_) {}
  }

  Future<void> cancelPeriod() async {
    try {
      await _plugin.cancel(id: _periodId);
    } catch (_) {}
  }

  Future<void> _cancelPeriodProduct() async {
    try {
      await _plugin.cancel(id: productCheckLeadId);
    } catch (_) {}
    try {
      await _plugin.cancel(id: productCheckOverdueId);
    } catch (_) {}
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

  Future<void> syncProductCheck({
    required DateTime? dueAt,
    required int leadMinutes,
    required DateTime now,
  }) => _enqueueProduct(() async {
    await _cancelPeriodProduct();
    for (final reminder in planPeriodProductReminders(dueAt: dueAt, now: now, leadMinutes: leadMinutes)) {
      final isOverdue = reminder.kind == PeriodProductReminderKind.overdue;
      await _schedule(
        id: isOverdue ? productCheckOverdueId : productCheckLeadId,
        at: reminder.at,
        title: isOverdue ? t.periodProductReminderOverdueTitle : t.periodProductReminderLeadTitle,
        body: isOverdue ? t.periodProductReminderOverdueBody : t.periodProductReminderLeadBody,
        channel: 'period_product_reminder',
      );
    }
  });

  Future<void> cancelPeriodProduct() => _enqueueProduct(_cancelPeriodProduct);

  Future<void> _enqueueProduct(Future<void> Function() action) {
    final next = _productQueue.then((_) => action(), onError: (_) => action());
    _productQueue = next.catchError((_) {});
    return next;
  }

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
