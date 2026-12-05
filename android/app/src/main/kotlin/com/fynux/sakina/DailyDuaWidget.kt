package com.fynux.sakina

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.util.TimeZone

/**
 * A short dua on the home screen, a different one each day. A Sakina Pro
 * feature: the app hands over the texts and says whether they may be shown.
 */
class DailyDuaWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { manager.updateAppWidget(it, views(context)) }
    }

    companion object {
        private const val PREFERENCES = "daily_dua_widget"
        private const val UNLOCKED = "unlocked"
        private const val LOCK_AT = "lock_at"
        private const val ENTRIES = "entries"
        private const val MILLIS_PER_DAY = 86_400_000L

        /** Saves what the app sent and redraws every copy of the widget. */
        fun update(context: Context, unlocked: Boolean, lockAt: Long?, entries: String) {
            preferences(context).edit()
                .putBoolean(UNLOCKED, unlocked)
                .putLong(LOCK_AT, lockAt ?: Long.MAX_VALUE)
                .putString(ENTRIES, entries)
                .apply()

            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, DailyDuaWidget::class.java))
            ids.forEach { manager.updateAppWidget(it, views(context)) }
        }

        private fun preferences(context: Context) =
            context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)

        /** Today's entry, or null while the widget is locked. */
        private fun today(context: Context): JSONObject? {
            val stored = preferences(context)
            val now = System.currentTimeMillis()
            if (!stored.getBoolean(UNLOCKED, false) || now >= stored.getLong(LOCK_AT, Long.MAX_VALUE)) {
                return null
            }
            val entries = JSONArray(stored.getString(ENTRIES, "[]"))
            if (entries.length() == 0) return null
            val day = (now + TimeZone.getDefault().getOffset(now)) / MILLIS_PER_DAY
            return entries.getJSONObject((day % entries.length()).toInt())
        }

        /** The widget as it should look now. */
        fun views(context: Context): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.widget_daily_dua)
            val entry = today(context)

            views.setViewVisibility(R.id.widget_arabic, if (entry == null) View.GONE else View.VISIBLE)
            views.setViewVisibility(R.id.widget_reference, if (entry == null) View.GONE else View.VISIBLE)
            if (entry == null) {
                views.setTextViewText(R.id.widget_translation, context.getString(R.string.widget_locked))
            } else {
                views.setTextViewText(R.id.widget_arabic, entry.getString("arabic"))
                views.setTextViewText(R.id.widget_translation, entry.getString("translation"))
                views.setTextViewText(R.id.widget_reference, entry.getString("reference"))
            }

            val open = context.packageManager.getLaunchIntentForPackage(context.packageName)
                ?: Intent(context, MainActivity::class.java)
            views.setOnClickPendingIntent(
                R.id.widget_root,
                PendingIntent.getActivity(
                    context,
                    0,
                    open,
                    PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                ),
            )
            return views
        }
    }
}
