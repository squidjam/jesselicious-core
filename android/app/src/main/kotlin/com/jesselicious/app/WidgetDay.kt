package com.jesselicious.app

import java.util.Calendar

internal fun widgetDayCutoff(value: String?): Int = value?.toIntOrNull()?.coerceIn(0, 6) ?: 0

internal fun todayWidgetImage(saved: String?, today: String, next: String?, week: String, weekday: Int): String =
    when {
        saved == null || saved == today -> "today_img"
        next == today -> "today_next_img"
        week.getOrNull(weekday) == '1' -> "today_plan_img"
        else -> "today_rest_img"
    }

internal fun logicalWidgetDay(now: Calendar, cutoff: Int): Calendar =
    (now.clone() as Calendar).apply {
        if (get(Calendar.HOUR_OF_DAY) < cutoff.coerceIn(0, 6)) add(Calendar.DAY_OF_YEAR, -1)
    }

internal fun nextWidgetDay(now: Calendar, cutoff: Int): Calendar =
    (now.clone() as Calendar).apply {
        set(Calendar.HOUR_OF_DAY, cutoff.coerceIn(0, 6))
        set(Calendar.MINUTE, 0)
        set(Calendar.SECOND, 5)
        set(Calendar.MILLISECOND, 0)
        if (timeInMillis <= now.timeInMillis) add(Calendar.DAY_OF_YEAR, 1)
    }
