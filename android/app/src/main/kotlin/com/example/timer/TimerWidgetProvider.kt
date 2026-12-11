package com.example.timer

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Widget da tela inicial: mostra a task com cronômetro rodando; tocar abre o app. */
class TimerWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val task = widgetData.getString("task", null)
        val project = widgetData.getString("project", null)
        // gravado como texto pelo Dart (milissegundos desde 1970)
        val startedAt = widgetData.getString("startedAt", null)?.toLongOrNull()

        appWidgetIds.forEach { id ->
            val views = RemoteViews(context.packageName, R.layout.timer_widget).apply {
                if (task != null && startedAt != null) {
                    // Chronometer conta a partir do relógio de boot
                    val base = SystemClock.elapsedRealtime() -
                        (System.currentTimeMillis() - startedAt)
                    setTextViewText(R.id.widget_title, task)
                    setTextViewText(R.id.widget_subtitle, project ?: "")
                    setChronometer(R.id.widget_chronometer, base, null, true)
                    setViewVisibility(R.id.widget_chronometer, View.VISIBLE)
                } else {
                    setTextViewText(R.id.widget_title, "Job Timer")
                    setTextViewText(R.id.widget_subtitle, "Nenhum cronômetro rodando")
                    setChronometer(R.id.widget_chronometer, SystemClock.elapsedRealtime(), null, false)
                    setViewVisibility(R.id.widget_chronometer, View.GONE)
                }
                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
