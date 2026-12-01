package com.example.reclaim.widgets

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.text.format.DateFormat
import android.view.View
import android.widget.RemoteViews
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.layout.fillMaxSize
import androidx.glance.LocalSize
import androidx.glance.appwidget.AndroidRemoteViews
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.state.updateAppWidgetState
import androidx.glance.currentState
import com.example.reclaim.MainActivity
import com.example.reclaim.R
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.util.Date
import java.util.Locale
import org.json.JSONObject

private const val SNAPSHOT = "reclaim.widget.snapshot.v1"
private val redraw = stringPreferencesKey("lastPublish")
private fun storage(context: Context) = context.getSharedPreferences("today_widget", Context.MODE_PRIVATE)

class TodayWidget : GlanceAppWidget() {
    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val state = currentState<Preferences>()
            val size = LocalSize.current
            androidx.compose.runtime.key(state[redraw]) {
                AndroidRemoteViews(render(context, size.width.value, size.height.value), GlanceModifier.fillMaxSize())
            }
        }
    }

    companion object {
        suspend fun publish(context: Context, raw: String) {
            val prefs = storage(context)
            val incoming = JSONObject(raw)
            val previous = prefs.getString(SNAPSHOT, null)?.let { runCatching { JSONObject(it) }.getOrNull() }
            if (previous != null && previous.optLong("revision") > incoming.getLong("revision")) return
            val stamp = incoming.getString("generatedAtUtc")
            incoming.remove("generatedAtUtc")
            previous?.remove("generatedAtUtc")
            val ids = GlanceAppWidgetManager(context).getGlanceIds(TodayWidget::class.java)
            if (previous?.toString() == incoming.toString() && prefs.getBoolean("published", false)) return
            check(prefs.edit().putString(SNAPSHOT, raw).putBoolean("published", false).commit())
            for (id in ids) {
                updateAppWidgetState(context, id) { it[redraw] = stamp }
                TodayWidget().update(context, id)
            }
            check(prefs.edit().putBoolean("published", true).commit())
        }
    }
}

class TodayWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget = TodayWidget()
}

private fun open(context: Context, route: String): PendingIntent {
    val intent = Intent(context, MainActivity::class.java).apply {
        action = MainActivity.WIDGET_ACTION + route
        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
    }
    return PendingIntent.getActivity(context, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
}

private fun render(context: Context, width: Float, height: Float): RemoteViews {
    val views = RemoteViews(context.packageName, R.layout.widget_loading)
    val day = LocalDate.now()
    val wide = width >= 205
    val fontScale = context.resources.configuration.fontScale.coerceAtLeast(1f)
    val compact = height < 140
    val capacity = ((height - (if (compact) 39 else 65) * fontScale) / ((if (compact) 26 else 34) * fontScale)).toInt().coerceIn(1, 5)
    fun pixels(dp: Int) = (context.resources.displayMetrics.density * dp + 0.5f).toInt()
    if (compact) {
        views.setViewVisibility(R.id.widget_brand, View.GONE)
        views.setViewPadding(R.id.widget_card, pixels(13), pixels(4), pixels(13), pixels(4))
    }
    views.setOnClickPendingIntent(R.id.widget_card, open(context, "/today"))
    views.setOnClickPendingIntent(R.id.widget_add, open(context, "/tasks/new"))
    views.setViewVisibility(R.id.widget_add, if (wide) View.VISIBLE else View.GONE)
    val heading = if (wide) day.format(DateTimeFormatter.ofPattern("EEE, MMM d", Locale.getDefault())) else "Today"
    views.setTextViewText(R.id.widget_day, heading)
    fun message(text: String) {
        views.removeAllViews(R.id.widget_rows)
        views.setViewVisibility(R.id.widget_message, View.VISIBLE)
        views.setTextViewText(R.id.widget_message, text)
    }
    try {
        val json = JSONObject(storage(context).getString(SNAPSHOT, null) ?: "{}")
        require(json.getInt("schemaVersion") == 1 && json.getString("localDate") == day.toString())
        require(json.getString("timeZoneId") == ZoneId.systemDefault().id)
        val done = json.getInt("completedCount")
        val planned = json.getInt("plannedCount")
        val rows = json.getJSONArray("taskRows")
        require(done in 0..planned && rows.length() == minOf(planned, 5))
        views.setTextViewText(R.id.widget_count, if (wide) "$done / $planned done" else "$done / $planned")
        views.setProgressBar(R.id.widget_progress, planned.coerceAtLeast(1), done, false)
        if (planned == 0) {
            message("No tasks planned for today")
        } else {
            views.setViewVisibility(R.id.widget_message, View.GONE)
            views.removeAllViews(R.id.widget_rows)
            for (i in 0 until minOf(rows.length(), capacity)) {
                val item = rows.getJSONObject(i)
                val row = RemoteViews(context.packageName, R.layout.widget_task)
                if (!compact) row.setViewPadding(R.id.widget_task, 0, pixels(4), 0, pixels(4))
                val status = item.getString("status")
                val marker = when (status) {
                    "completed" -> "✓"
                    "inProgress" -> "▶"
                    "pending" -> "○"
                    else -> error("Invalid status")
                }
                row.setTextViewText(R.id.widget_marker, marker)
                val title = item.getString("title")
                row.setTextViewText(R.id.widget_title, title)
                val timing = if (item.isNull("dueAtUtc")) "${item.getInt("estimatedMinutes")}m"
                    else DateFormat.getTimeFormat(context).format(Date.from(Instant.parse(item.getString("dueAtUtc"))))
                row.setTextViewText(R.id.widget_time, timing)
                row.setViewVisibility(R.id.widget_time, if (wide) View.VISIBLE else View.GONE)
                row.setContentDescription(R.id.widget_task, "$title, $status, $timing")
                row.setOnClickPendingIntent(R.id.widget_task, open(context, "/occurrences/${item.getString("occurrenceId")}"))
                views.addView(R.id.widget_rows, row)
            }
        }
    } catch (_: Exception) {
        views.setTextViewText(R.id.widget_count, "")
        views.setViewVisibility(R.id.widget_progress, View.INVISIBLE)
        message("Open Reclaim to refresh")
    }
    return views
}
