package com.nudge.nudge_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

internal fun resolveMascotDrawable(mood: String): Int {
    return when (mood) {
        "celebrate" -> R.drawable.ic_blob_celebrate
        "judging", "dramatic" -> R.drawable.ic_blob_judging
        "alarm" -> R.drawable.ic_blob_alarm
        "sleeping" -> R.drawable.ic_blob_sleeping
        else -> R.drawable.ic_blob_idle
    }
}

internal fun resolveMoodBadge(mood: String): String {
    return when (mood) {
        "celebrate" -> "TINY CLAP"
        "judging" -> "SIDE-EYE"
        "alarm" -> "PANIC SIREN"
        "sleeping" -> "DOZING OFF"
        "dramatic" -> "MELTED"
        "tickled" -> "GIGGLING"
        "poked" -> "BOOPED"
        else -> "ON DUTY"
    }
}

class NudgeCompactWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val mood = widgetData.getString("mood", "idle") ?: "idle"
        val quip = widgetData.getString("quip", "Tap me. Still not doing your chores.")
            ?: "Tap me."
        val nextAlarm = widgetData.getString("next_alarm", "NO ALARM") ?: "NO ALARM"
        val openCount = widgetData.getInt("open_todos", 0)
        val todoBadge = widgetData.getString("todo_badge", "$openCount TODO")
            ?: "$openCount TODO"

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.nudge_widget_compact).apply {
                setImageViewResource(R.id.compact_mascot, resolveMascotDrawable(mood))
                setTextViewText(R.id.compact_quip, quip)
                setTextViewText(R.id.compact_alarm_pill, nextAlarm)
                setTextViewText(R.id.compact_tasks_pill, todoBadge)

                val openAppIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("nudge://open"),
                )
                setOnClickPendingIntent(R.id.compact_root, openAppIntent)

                val pokeIntent = HomeWidgetBackgroundIntent.getBroadcast(
                    context,
                    Uri.parse("nudge://poke"),
                    "poke",
                )
                setOnClickPendingIntent(R.id.compact_mascot, pokeIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}

class NudgeWideWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val mood = widgetData.getString("mood", "idle") ?: "idle"
        val moodBadge = widgetData.getString("mood_badge", null)
            ?: resolveMoodBadge(mood)
        val quip = widgetData.getString("quip", "Morning. Waiting on your productivity.")
            ?: "Waiting on your productivity."
        val nextAlarm = widgetData.getString("next_alarm", "NO ALARM") ?: "NO ALARM"
        val zeroTasksText = widgetData.getString("zero_tasks", "Zero tasks! Go touch grass.")
            ?: "Zero tasks! Go touch grass."

        val todo1Id = widgetData.getString("todo1_id", "") ?: ""
        val todo1Title = widgetData.getString("todo1_title", "") ?: ""
        val todo1Done = widgetData.getBoolean("todo1_done", false)

        val todo2Id = widgetData.getString("todo2_id", "") ?: ""
        val todo2Title = widgetData.getString("todo2_title", "") ?: ""
        val todo2Done = widgetData.getBoolean("todo2_done", false)

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.nudge_widget_wide).apply {
                setImageViewResource(R.id.wide_mascot, resolveMascotDrawable(mood))
                setTextViewText(R.id.wide_mood_badge, moodBadge)
                setTextViewText(R.id.wide_alarm_pill, "⏰ $nextAlarm")
                setTextViewText(R.id.wide_quip, quip)

                val openAppIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("nudge://open"),
                )
                setOnClickPendingIntent(R.id.wide_root, openAppIntent)

                val addIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("nudge://add"),
                )
                setOnClickPendingIntent(R.id.wide_add_btn, addIntent)

                val pokeIntent = HomeWidgetBackgroundIntent.getBroadcast(
                    context,
                    Uri.parse("nudge://poke"),
                    "poke",
                )
                setOnClickPendingIntent(R.id.wide_mascot, pokeIntent)

                if (todo1Title.isNotEmpty()) {
                    setViewVisibility(R.id.wide_todo_1_row, View.VISIBLE)
                    setTextViewText(R.id.wide_todo_1_text, todo1Title)
                    setTextViewText(R.id.wide_todo_1_check, if (todo1Done) "✓" else "")
                    setInt(
                        R.id.wide_todo_1_check,
                        "setBackgroundResource",
                        if (todo1Done) R.drawable.widget_pill_lime else R.drawable.widget_row_bg,
                    )
                    if (todo1Id.isNotEmpty()) {
                        val toggle1 = HomeWidgetBackgroundIntent.getBroadcast(
                            context,
                            Uri.parse("nudge://toggle?id=$todo1Id"),
                            "todo1",
                        )
                        setOnClickPendingIntent(R.id.wide_todo_1_row, toggle1)
                    }
                } else {
                    setViewVisibility(R.id.wide_todo_1_row, View.VISIBLE)
                    setTextViewText(R.id.wide_todo_1_text, zeroTasksText)
                    setTextViewText(R.id.wide_todo_1_check, "★")
                }

                if (todo2Title.isNotEmpty()) {
                    setViewVisibility(R.id.wide_todo_2_row, View.VISIBLE)
                    setTextViewText(R.id.wide_todo_2_text, todo2Title)
                    setTextViewText(R.id.wide_todo_2_check, if (todo2Done) "✓" else "")
                    setInt(
                        R.id.wide_todo_2_check,
                        "setBackgroundResource",
                        if (todo2Done) R.drawable.widget_pill_lime else R.drawable.widget_row_bg,
                    )
                    if (todo2Id.isNotEmpty()) {
                        val toggle2 = HomeWidgetBackgroundIntent.getBroadcast(
                            context,
                            Uri.parse("nudge://toggle?id=$todo2Id"),
                            "todo2",
                        )
                        setOnClickPendingIntent(R.id.wide_todo_2_row, toggle2)
                    }
                } else {
                    setViewVisibility(R.id.wide_todo_2_row, View.GONE)
                }
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
