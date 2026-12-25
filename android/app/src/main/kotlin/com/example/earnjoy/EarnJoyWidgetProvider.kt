package com.example.earnjoy

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent

/**
 * AppWidgetProvider bersama untuk widget kecil (2x2) dan sedang (4x2) EarnJoy.
 */
class EarnJoyWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        private const val PREFS_NAME = "HomeWidgetPreferences"

        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
            forceMedium: Boolean = false
        ) {
            val prefs: SharedPreferences =
                context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

            val points = readDouble(prefs, "points", 0.0).toInt()
            val streak = prefs.getInt("streak", 0)
            val dailyTarget = readDouble(prefs, "daily_target", 300.0)
            val todayPoints = readDouble(prefs, "today_points", 0.0)
            val progressPct = if (dailyTarget > 0) {
                ((todayPoints / dailyTarget) * 100).toInt().coerceIn(0, 100)
            } else {
                0
            }

            val widgetInfo = appWidgetManager.getAppWidgetInfo(appWidgetId)
            val isSmall = !forceMedium && widgetInfo?.initialLayout == R.layout.earnjoy_widget_small

            if (isSmall) {
                val views = RemoteViews(context.packageName, R.layout.earnjoy_widget_small)
                views.setTextViewText(R.id.widget_points, "$points pts")
                views.setTextViewText(R.id.widget_streak, "$streak hari")

                val openIntent = buildOpenIntent(context, "earnjoy://home")
                views.setOnClickPendingIntent(R.id.widget_log_btn, openIntent)
                views.setOnClickPendingIntent(R.id.widget_app_label, openIntent)

                appWidgetManager.updateAppWidget(appWidgetId, views)
            } else {
                val views = RemoteViews(context.packageName, R.layout.earnjoy_widget_medium)
                views.setTextViewText(R.id.widget_points_med, "$points pts")
                views.setTextViewText(R.id.widget_streak_med, "$streak hari")
                views.setProgressBar(R.id.widget_progress, 100, progressPct, false)
                views.setTextViewText(R.id.widget_progress_pct, "$progressPct%")

                views.setOnClickPendingIntent(
                    R.id.widget_btn_study,
                    buildOpenIntent(
                        context,
                        "earnjoy://quick_log?title=Study&category=Study&duration=30"
                    )
                )
                views.setOnClickPendingIntent(
                    R.id.widget_btn_work,
                    buildOpenIntent(
                        context,
                        "earnjoy://quick_log?title=Work&category=Work&duration=60"
                    )
                )
                views.setOnClickPendingIntent(
                    R.id.widget_btn_gym,
                    buildOpenIntent(
                        context,
                        "earnjoy://quick_log?title=Gym&category=Health&duration=45"
                    )
                )

                appWidgetManager.updateAppWidget(appWidgetId, views)
            }
        }

        /**
         * `home_widget` dapat menyimpan Double sebagai Long bits (IEEE-754) atau Float
         * tergantung versi plugin. Helper ini membaca keduanya dengan aman.
         */
        private fun readDouble(
            prefs: SharedPreferences,
            key: String,
            defaultValue: Double
        ): Double {
            if (!prefs.contains(key)) return defaultValue
            return when (val raw = prefs.all[key]) {
                is Double -> raw
                is Float -> raw.toDouble()
                is Long -> java.lang.Double.longBitsToDouble(raw)
                is Int -> raw.toDouble()
                is String -> raw.toDoubleOrNull() ?: defaultValue
                else -> defaultValue
            }
        }

        private fun buildOpenIntent(context: Context, uri: String): PendingIntent {
            return HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse(uri)
            )
        }
    }
}
