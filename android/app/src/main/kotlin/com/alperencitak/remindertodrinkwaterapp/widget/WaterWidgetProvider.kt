package com.alperencitak.remindertodrinkwaterapp.widget

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RadialGradient
import android.graphics.Shader
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import com.alperencitak.remindertodrinkwaterapp.MainActivity
import com.alperencitak.remindertodrinkwaterapp.R
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlin.math.PI
import kotlin.math.sin

/**
 * Today's water on the home screen, with a button that logs the usual glass without opening the
 * app. Dart sends finished texts (see home_widget_service.dart); this class only draws them.
 */
class WaterWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val views = RemoteViews(context.packageName, R.layout.water_widget)
        views.setOnClickPendingIntent(
            android.R.id.background,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
        )

        val savedDay = widgetData.getString("day", null)
        if (savedDay == null) {
            // Added before the app was ever opened.
            views.setTextViewText(R.id.goal, context.getString(R.string.widget_open_app))
            for (id in intArrayOf(R.id.percent, R.id.streak, R.id.amount, R.id.add)) {
                views.setViewVisibility(id, View.INVISIBLE)
            }
            views.setImageViewBitmap(R.id.water, water(0.3f))
        } else {
            for (id in intArrayOf(R.id.percent, R.id.amount, R.id.add)) {
                views.setViewVisibility(id, View.VISIBLE)
            }
            // After midnight the saved numbers are yesterday's.
            val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
            val fresh = savedDay == today
            val percent = if (fresh) widgetData.getInt("percent", 0) else 0
            val streak = widgetData.getInt("streak", 0)
            // The language picked in the app may not be the one of the phone.
            val language = widgetData.getString("language", null) ?: Locale.getDefault().language

            views.setTextViewText(
                R.id.amount,
                widgetData.getString(if (fresh) "amount" else "zero", "0"),
            )
            views.setTextViewText(R.id.goal, widgetData.getString("goal", ""))
            views.setTextViewText(R.id.percent, if (language == "tr") "%$percent" else "$percent%")
            views.setTextViewText(R.id.add, widgetData.getString("add", "+"))
            views.setTextViewText(R.id.streak, streak.toString())
            views.setViewVisibility(R.id.streak, if (streak > 0) View.VISIBLE else View.INVISIBLE)
            views.setImageViewBitmap(R.id.water, water(percent / 100f))
            views.setOnClickPendingIntent(
                R.id.add,
                HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("dwr://drink")),
            )
        }
        appWidgetManager.updateAppWidget(appWidgetIds, views)
    }

    /**
     * The night sky of the app with the water in front of it, stretched by the view to the size of
     * the widget.
     */
    private fun water(level: Float): Bitmap {
        val size = 320
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.DITHER_FLAG)
        fun glow(x: Float, y: Float, radius: Float, color: Int) {
            paint.shader = RadialGradient(
                size * x, size * y, size * radius,
                color, color and 0xFFFFFF, Shader.TileMode.CLAMP,
            )
            canvas.drawPaint(paint)
        }
        canvas.drawColor(0xFF0B1024.toInt())
        glow(1f, 0f, 0.95f, 0xA67A3FE8.toInt())
        glow(0.35f, 0.1f, 0.6f, 0x663A4BE0)

        // A little is always left for the fish.
        val top = size * (1 - (0.06f + 0.88f * level.coerceIn(0f, 1f)))

        fun surface(x: Int) = top + 4 * sin(2 * PI * x / size).toFloat()
        val line = Path().apply {
            moveTo(0f, surface(0))
            for (x in 4..size step 4) lineTo(x.toFloat(), surface(x))
        }
        val body = Path(line).apply {
            lineTo(size.toFloat(), size.toFloat())
            lineTo(0f, size.toFloat())
            close()
        }
        paint.shader = LinearGradient(
            0f, top, 0f, size.toFloat(),
            intArrayOf(0xFF3B63F3.toInt(), 0xFF2B35B4.toInt(), 0xFF171A57.toInt()),
            null, Shader.TileMode.CLAMP,
        )
        canvas.drawPath(body, paint)

        // Light on the edge of the water.
        paint.shader = null
        paint.color = 0x99CDD8FF.toInt()
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = 2.5f
        canvas.drawPath(line, paint)
        return bitmap
    }
}
