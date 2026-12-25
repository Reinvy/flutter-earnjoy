package com.example.earnjoy

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context

/**
 * Provider widget sedang (4x2) — mendelegasikan penuh ke [EarnJoyWidgetProvider.updateWidget].
 */
class EarnJoyMediumWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            EarnJoyWidgetProvider.updateWidget(
                context = context,
                appWidgetManager = appWidgetManager,
                appWidgetId = appWidgetId,
                forceMedium = true
            )
        }
    }
}
