package com.jesselicious.app

import java.util.Calendar
import java.util.TimeZone
import org.junit.Assert.assertEquals
import org.junit.Test

class WidgetDayTest {
    private fun time(year: Int, month: Int, day: Int, hour: Int, minute: Int, second: Int = 0, zone: String = "UTC") =
        Calendar.getInstance(TimeZone.getTimeZone(zone)).apply {
            clear()
            set(year, month - 1, day, hour, minute, second)
        }

    @Test
    fun cutoffPreferenceDefaultsAndClamps() {
        assertEquals(0, widgetDayCutoff(null))
        assertEquals(0, widgetDayCutoff("bad"))
        assertEquals(0, widgetDayCutoff("-1"))
        assertEquals(4, widgetDayCutoff("4"))
        assertEquals(6, widgetDayCutoff("99"))
    }

    @Test
    fun todayWidgetSelectsTheNextDayPreviewOnlyForItsStampedDay() {
        assertEquals("today_img", todayWidgetImage("2026-12-31", "2026-12-31", "2027-01-01", "1000000", 0))
        assertEquals("today_next_img", todayWidgetImage("2026-12-31", "2027-01-01", "2027-01-01", "0000000", 4))
        assertEquals("today_plan_img", todayWidgetImage("2026-12-31", "2027-01-02", "2027-01-01", "0000010", 5))
        assertEquals("today_rest_img", todayWidgetImage("2026-12-31", "2027-01-03", "2027-01-01", "0000010", 6))
        assertEquals("today_img", todayWidgetImage(null, "2027-01-01", "2027-01-01", "0000000", 4))
    }

    @Test
    fun logicalDayChangesAtTheCutoffAcrossYearBoundary() {
        assertEquals(31, logicalWidgetDay(time(2027, 1, 1, 5, 59), 6).get(Calendar.DAY_OF_MONTH))
        assertEquals(1, logicalWidgetDay(time(2027, 1, 1, 6, 0), 6).get(Calendar.DAY_OF_MONTH))
        assertEquals(1, logicalWidgetDay(time(2027, 1, 1, 0, 0), 0).get(Calendar.DAY_OF_MONTH))
        assertEquals(31, logicalWidgetDay(time(2027, 1, 1, 5, 0), 99).get(Calendar.DAY_OF_MONTH))
    }

    @Test
    fun nextRolloverIsScheduledAtTheNextCutoff() {
        assertEquals(time(2027, 1, 1, 6, 0, 5).timeInMillis, nextWidgetDay(time(2027, 1, 1, 5, 59), 6).timeInMillis)
        assertEquals(time(2027, 1, 2, 6, 0, 5).timeInMillis, nextWidgetDay(time(2027, 1, 1, 6, 0, 5), 6).timeInMillis)
        assertEquals(time(2027, 1, 2, 0, 0, 5).timeInMillis, nextWidgetDay(time(2027, 1, 1, 6, 0), 0).timeInMillis)
    }

    @Test
    fun springDstGapResolvesToTheFirstValidLocalTime() {
        val zone = "America/New_York"
        val before = time(2026, 3, 8, 1, 59, zone = zone)
        assertEquals(time(2026, 3, 8, 3, 0, 5, zone).timeInMillis, nextWidgetDay(before, 2).timeInMillis)
    }
}
