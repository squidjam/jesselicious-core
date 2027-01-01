package com.jesselicious.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.AlarmManager
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.os.Build
import io.flutter.plugin.common.MethodChannel

internal object RecoveryLiveNotifier {
    private const val ID = 1200
    private const val CHANNEL = "recovery_live_v2"
    private const val ACTION = "com.jesselicious.app.LIVE_RECOVERY_ACTION"
    private const val PREFS = "live_recovery"

    var dart: MethodChannel? = null
        set(value) {
            field = value
            if (value == null) dartListening = false
        }
    private var app: Context? = null
    private var last: Map<*, *>? = null
    private var armedRest = -1L
    private var dartListening = false

    fun update(ctx: Context, content: Map<*, *>) {
        app = ctx.applicationContext
        last = content
        LivePendingActions.save(ctx, PREFS, content)
        val active = content["resting"] == true && content["paused"] != true
        armRestEnd(ctx, if (active) (content["restEnd"] as? Number)?.toLong() ?: 0L else 0L)
        repost()
    }

    fun takePending(ctx: Context): Map<String, Any>? {
        dartListening = true
        return LivePendingActions.take(ctx, PREFS)
    }

    fun onAction(ctx: Context, id: String) {
        app = ctx.applicationContext
        val content = last ?: LivePendingActions.restore(ctx, PREFS) ?: return
        last = content
        if (id == "restEnd") {
            if (dartListening) dart?.invokeMethod("action", id)
            repost()
            return
        }
        val channel = dart
        if (channel != null && dartListening) {
            channel.invokeMethod("action", id)
            return
        }
        LivePendingActions.enqueue(ctx, PREFS, content, id, System.currentTimeMillis())
        repost()
    }

    fun cancel(ctx: Context) {
        last = null
        armRestEnd(ctx, 0L)
        LivePendingActions.clear(ctx, PREFS)
        ctx.getSystemService(NotificationManager::class.java)?.cancel(ID)
    }

    private fun repost() {
        val ctx = app ?: return
        val content = last ?: return
        val manager = ctx.getSystemService(NotificationManager::class.java) ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) ensureChannel(manager, content)
        val notification = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(ctx, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(ctx).setPriority(Notification.PRIORITY_LOW)
        }
        val paused = content["paused"] as? Boolean ?: false
        val resting = content["resting"] as? Boolean ?: false
        val restEnd = (content["restEnd"] as? Number)?.toLong() ?: 0L
        val startedAt = (content["startedAt"] as? Number)?.toLong() ?: 0L
        val whenAt = if (resting) restEnd else startedAt
        val open = PendingIntent.getActivity(
            ctx,
            ID,
            Intent(ctx, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        notification.setSmallIcon(R.drawable.ic_stat_jesselicious)
            .setContentTitle(content["title"] as? String ?: "Recovery")
            .setContentText(content["detail"] as? String ?: "")
            .setCategory(Notification.CATEGORY_STOPWATCH)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(open)
        if (!paused && whenAt > 0L) {
            notification.setWhen(whenAt).setUsesChronometer(true)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) notification.setChronometerCountDown(resting)
        } else {
            notification.setShowWhen(false)
        }
        val actions = (content["actions"] as? List<*>)?.mapNotNull { it as? Map<*, *> } ?: emptyList()
        for ((index, action) in actions.withIndex()) {
            val actionId = action["id"] as? String ?: continue
            val label = action["label"] as? String ?: continue
            val pending = PendingIntent.getBroadcast(
                ctx,
                ID + index,
                Intent(ctx, LiveActionReceiver::class.java)
                    .setAction("$ACTION.$actionId")
                    .putExtra("id", actionId)
                    .putExtra("recovery", true),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
            notification.addAction(
                Notification.Action.Builder(Icon.createWithResource(ctx, R.drawable.ic_stat_jesselicious), label, pending).build(),
            )
        }
        manager.notify(ID, notification.build())
    }

    private fun armRestEnd(ctx: Context, at: Long) {
        if (at == armedRest) return
        armedRest = at
        val alarms = ctx.getSystemService(AlarmManager::class.java) ?: return
        val pending = PendingIntent.getBroadcast(
            ctx,
            ID,
            Intent(ctx, LiveActionReceiver::class.java)
                .setAction("$ACTION.restEnd")
                .putExtra("id", "restEnd")
                .putExtra("recovery", true),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        if (at <= 0L) {
            alarms.cancel(pending)
            return
        }
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !alarms.canScheduleExactAlarms()) {
                alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
            } else {
                alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
            }
        } catch (_: SecurityException) {
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
        }
    }

    @androidx.annotation.RequiresApi(Build.VERSION_CODES.O)
    private fun ensureChannel(manager: NotificationManager, content: Map<*, *>) {
        if (manager.getNotificationChannel(CHANNEL) != null) return
        manager.deleteNotificationChannel("recovery_live")
        val channel = NotificationChannel(
            CHANNEL,
            content["channel"] as? String ?: "Recovery",
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = content["channelWhy"] as? String
            setSound(null, null)
            enableVibration(false)
            setShowBadge(false)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        }
        manager.createNotificationChannel(channel)
    }
}