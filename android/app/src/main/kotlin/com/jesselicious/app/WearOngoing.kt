package com.jesselicious.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.wear.ongoing.OngoingActivity
import androidx.wear.ongoing.Status

object WearOngoing {
    private const val notificationId = 1004
    private const val channelId = "wear_workout"

    fun setTitle(context: Context, title: String?) {
        val manager = context.getSystemService(NotificationManager::class.java)
            ?: throw IllegalStateException("Notification manager unavailable")
        if (title == null) {
            manager.cancel(notificationId)
            return
        }
        if (!manager.areNotificationsEnabled()) {
            throw SecurityException("Notifications are disabled")
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    channelId,
                    context.applicationInfo.loadLabel(context.packageManager),
                    NotificationManager.IMPORTANCE_LOW,
                ),
            )
        }
        val open = PendingIntent.getActivity(
            context,
            1,
            Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val notification = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(R.drawable.ic_stat_jesselicious)
            .setContentTitle(title)
            .setContentIntent(open)
            .setCategory(NotificationCompat.CATEGORY_WORKOUT)
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setSilent(true)
        OngoingActivity.Builder(context, notificationId, notification)
            .setStaticIcon(R.drawable.ic_stat_jesselicious)
            .setTouchIntent(open)
            .setCategory(NotificationCompat.CATEGORY_WORKOUT)
            .setStatus(Status.Builder().addTemplate("#session#").addPart("session", Status.TextPart(title)).build())
            .build()
            .apply(context)
        manager.notify(notificationId, notification.build())
    }
}
