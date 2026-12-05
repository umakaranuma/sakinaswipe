package com.fynux.sakina

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.os.Build
import android.os.Bundle
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** The app's side of the home-screen widget. Dart side: `home_widget_gateway.dart`. */
class DailyDuaChannel(private val context: Context, messenger: BinaryMessenger) {
    init {
        MethodChannel(messenger, "com.fynux.sakina/daily_widget").setMethodCallHandler { call, result ->
            when (call.method) {
                "update" -> {
                    DailyDuaWidget.update(
                        context,
                        unlocked = call.argument<Boolean>("unlocked") == true,
                        lockAt = call.argument<Number>("lockAt")?.toLong(),
                        entries = call.argument<String>("entries") ?: "[]",
                    )
                    result.success(null)
                }

                "pin" -> result.success(pin())
                else -> result.notImplemented()
            }
        }
    }

    /** Asks the launcher to add the widget, where it supports being asked. */
    private fun pin(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val manager = AppWidgetManager.getInstance(context)
        if (!manager.isRequestPinAppWidgetSupported) return false
        // Lets the launcher's confirmation show today's dua rather than the
        // locked layout the widget starts with.
        val preview = Bundle().apply {
            putParcelable(AppWidgetManager.EXTRA_APPWIDGET_PREVIEW, DailyDuaWidget.views(context))
        }
        return manager.requestPinAppWidget(
            ComponentName(context, DailyDuaWidget::class.java),
            preview,
            null,
        )
    }
}
