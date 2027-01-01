package com.jesselicious.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews

class TodayWidgetProvider : DayWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val now = logicalDay(widgetData)
        val saved = widgetData.getString("today_stamp", null)
        val week = widgetData.getString("today_week", null).orEmpty()
        val key = todayWidgetImage(saved, dayStamp(now), widgetData.getString("today_next_stamp", null), week, weekdayIndex(now))
        val shown = if (widgetData.getString(key, null) == null) "today_img" else key
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.widget_today).apply {
                bindThemedImage(context, widgetData, shown, R.drawable.preview_today)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
        scheduleNewDay(context)
    }
}
