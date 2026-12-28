package com.alperencitak.remindertodrinkwaterapp.steps

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale

class StepDay(val hours: IntArray = IntArray(24), var meters: Double = 0.0) {
    val steps get() = hours.sum()
}

/** Keeps two months of days, so a monthly summary has more than Play services remember. */
class StepStore(context: Context) {

    private val prefs = context.getSharedPreferences("steps", Context.MODE_PRIVATE)

    /** Adds what was just read and returns everything that is known. */
    fun merge(read: Map<String, StepDay>): Map<String, StepDay> {
        val days = load().toSortedMap()
        for ((key, day) in read) {
            // The oldest day may already be cut off in the new data.
            if (day.steps >= (days[key]?.steps ?: 0)) days[key] = day
        }
        while (days.size > MAX_DAYS) days.remove(days.firstKey())
        save(days)
        return days
    }

    fun clear() = prefs.edit().clear().apply()

    private fun load(): Map<String, StepDay> = runCatching {
        val root = JSONObject(prefs.getString(KEY, null) ?: "{}")
        root.keys().asSequence().associateWith { key ->
            val day = root.getJSONObject(key)
            val hours = day.getJSONArray("h")
            StepDay(IntArray(24) { hours.optInt(it) }, day.optDouble("m", 0.0))
        }
    }.getOrDefault(emptyMap())

    private fun save(days: Map<String, StepDay>) {
        val root = JSONObject()
        for ((key, day) in days) {
            root.put(key, JSONObject().put("h", JSONArray(day.hours.toList())).put("m", day.meters))
        }
        prefs.edit().putString(KEY, root.toString()).apply()
    }

    companion object {
        private const val KEY = "days"
        private const val MAX_DAYS = 62

        fun key(time: Calendar): String = String.format(
            Locale.US,
            "%04d-%02d-%02d",
            time.get(Calendar.YEAR),
            time.get(Calendar.MONTH) + 1,
            time.get(Calendar.DAY_OF_MONTH),
        )
    }
}
