package com.armstrang.xueci

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.io.File
import java.util.Calendar

/**
 * Home-screen realm widget (flat design, 27 Dec 2026): the app's scenery behind the realm and its stage, on the ground
 * today's practice, the days in a row and Start (4×2); at 2×2 how far the realm is, on the sun, and Start. The app
 * sends ready-made, localised text (App.syncWidget) whenever something changed; it is kept in SharedPreferences "widget"
 * so the widget can draw itself while the app is closed. The pictures are PNGs the app paints into its files folder
 * (widget_sky_* for the wide one, widget_sun_* for the square ones; pagi/sore/malam): by day the morning one before
 * 15:00 and the afternoon one after, in dark mode the night (so the day and night colours of the text always match
 * their sky). A tap opens the app; Start opens today's practice. Nothing leaves the phone.
 */
class XueciWidget : AppWidgetProvider() {
    override fun onUpdate(c: Context, m: AppWidgetManager, ids: IntArray) {
        for (id in ids) draw(c, m, id)
    }

    override fun onAppWidgetOptionsChanged(c: Context, m: AppWidgetManager, id: Int, o: Bundle) {
        draw(c, m, id)
    }

    companion object {
        private const val PREFS = "widget"

        /** the text that asks the app to open today's practice (MainActivity passes it on like a widget word) */
        const val START = "!session"

        fun save(c: Context, json: String) {
            c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString("data", json).apply()
            update(c)
        }

        fun update(c: Context) {
            val (m, ids) = try {
                val mgr = AppWidgetManager.getInstance(c)
                mgr to mgr.getAppWidgetIds(ComponentName(c, XueciWidget::class.java))
            } catch (_: Exception) {
                return
            }
            if (ids != null) for (id in ids) draw(c, m, id)
        }

        private fun draw(c: Context, m: AppWidgetManager, id: Int) {
            val o = try {
                c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString("data", null)?.let { JSONObject(it) }
            } catch (_: Exception) {
                null
            }
            val views = if (Build.VERSION.SDK_INT >= 31) {
                RemoteViews(
                    mapOf(
                        SizeF(110f, 110f) to views(c, o, true),
                        SizeF(200f, 100f) to views(c, o, false),
                    )
                )
            } else {
                val w = try {
                    m.getAppWidgetOptions(id).getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
                } catch (_: Exception) {
                    0
                }
                views(c, o, w in 1..199)
            }
            try {
                m.updateAppWidget(id, views)
            } catch (_: Exception) {
            }
        }

        private fun night(c: Context) =
            (c.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES

        /** the sky's width in pixels; `_w` in lib/ui/widget_sky.dart paints it this wide */
        private const val SKY_W = 640

        /** the painted picture for now ([kind] sky or sun), loaded no wider than SKY_W (small enough to pass to the launcher), or null */
        fun picture(c: Context, kind: String): Bitmap? {
            val hour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY)
            val key = XueciWidgetLogic.skyKeyFor(night(c), hour)
            val f = File(c.filesDir, "widget_${kind}_$key.png")
            if (!f.exists()) return null
            return try {
                // the size first, then only the pixels the widget needs
                val o = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                BitmapFactory.decodeFile(f.path, o)
                if (o.outWidth <= 0) return null
                o.inJustDecodeBounds = false
                o.inPreferredConfig = Bitmap.Config.RGB_565
                o.inSampleSize = XueciWidgetLogic.computeSampleSize(o.outWidth, SKY_W)
                val w = o.outWidth / o.inSampleSize
                if (w > SKY_W) {
                    o.inScaled = true
                    o.inDensity = w
                    o.inTargetDensity = SKY_W
                }
                BitmapFactory.decodeFile(f.path, o)?.apply { density = c.resources.displayMetrics.densityDpi }
            } catch (_: Throwable) {
                null
            }
        }

        private fun views(c: Context, o: JSONObject?, small: Boolean): RemoteViews {
            val v = RemoteViews(c.packageName, if (small) R.layout.widget_xueci_small else R.layout.widget_xueci)
            val open = Intent(c, MainActivity::class.java).setFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            v.setOnClickPendingIntent(
                R.id.w_root,
                PendingIntent.getActivity(c, 11, open, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE),
            )
            picture(c, if (small) "sun" else "sky")?.let {
                v.setImageViewBitmap(R.id.w_sky, it)
                v.setViewVisibility(R.id.w_sky, View.VISIBLE)
            }
            // Start opens today's practice (a code of its own: extras do not tell two intents apart)
            fun start(): PendingIntent {
                val i = Intent(c, MainActivity::class.java)
                    .setFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                    .putExtra(XueciWordWidget.EXTRA_WORD, START)
                return PendingIntent.getActivity(c, 12, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            }
            if (o == null) {
                // added before the app was ever opened: a quiet invitation (the layouts' own words)
                if (small) {
                    v.setTextViewText(R.id.w_pct, "学词")
                    v.setViewVisibility(R.id.w_level, View.GONE)
                } else {
                    v.setViewVisibility(R.id.w_days, View.GONE)
                    v.setViewVisibility(R.id.w_go, View.GONE)
                }
                return v
            }
            // drawn after midnight, before the app was opened: yesterday's practice and its tick are not today's
            val litDay = o.optInt("litDay", -1)
            val today = XueciWidgetLogic.isTodayCurrent(litDay, XueciStreakWidget.localEpochDay())
            val t = if (today) o.optString("t", "") else ""
            val p = o.optInt("p", 0).coerceIn(0, 100)
            val go = o.optString("go", "")
            if (small) {
                v.setTextViewText(R.id.w_pct, "$p%")
                val h = o.optString("h", "")
                v.setViewVisibility(R.id.w_level, if (h.isEmpty()) View.GONE else View.VISIBLE)
                v.setTextViewText(R.id.w_level, h)
                v.setContentDescription(R.id.w_pct, "${o.optString("m", "")}, $p%")
                v.setViewVisibility(R.id.w_go, if (go.isEmpty()) View.GONE else View.VISIBLE)
                if (go.isNotEmpty()) {
                    v.setTextViewText(R.id.w_go, go)
                    v.setOnClickPendingIntent(R.id.w_go, start())
                }
                return v
            }
            v.setTextViewText(R.id.w_mean, o.optString("m", ""))
            v.setTextViewText(R.id.w_stage, o.optString("s", ""))
            v.setViewVisibility(R.id.w_today, if (t.isEmpty()) View.GONE else View.VISIBLE)
            v.setTextViewText(R.id.w_today, t)
            v.setViewVisibility(R.id.w_days, View.VISIBLE)
            v.setTextViewText(R.id.w_days, o.optString("d", ""))
            v.setViewVisibility(R.id.w_go, if (go.isEmpty()) View.GONE else View.VISIBLE)
            if (go.isNotEmpty()) {
                v.setTextViewText(R.id.w_go, go)
                v.setOnClickPendingIntent(R.id.w_go, start())
            }
            return v
        }
    }
}

internal object XueciWidgetLogic {
    fun skyKeyFor(isNight: Boolean, hourOfDay: Int): String = when {
        isNight -> "malam"
        hourOfDay in 5..14 -> "pagi"
        else -> "sore"
    }

    fun computeSampleSize(outWidth: Int, targetWidth: Int): Int {
        var sample = 1
        while (outWidth / (sample * 2) >= targetWidth) sample *= 2
        return sample
    }

    fun isTodayCurrent(litDay: Int, localEpochDay: Int): Boolean =
        litDay < 0 || localEpochDay <= litDay
}
