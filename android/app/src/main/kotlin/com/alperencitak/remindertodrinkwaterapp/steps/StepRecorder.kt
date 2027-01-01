package com.alperencitak.remindertodrinkwaterapp.steps

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import com.google.android.gms.common.ConnectionResult
import com.google.android.gms.common.GoogleApiAvailability
import com.google.android.gms.fitness.FitnessLocal
import com.google.android.gms.fitness.LocalRecordingClient
import com.google.android.gms.fitness.data.LocalDataType
import com.google.android.gms.fitness.data.LocalField
import com.google.android.gms.fitness.request.LocalDataReadRequest
import com.google.android.gms.tasks.Tasks
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/**
 * Steps and distance from the Recording API of Google Play services. The phone counts on its own,
 * also while the app is closed; no account is needed and nothing leaves the device.
 *
 * Play services keep ten days. [StepStore] keeps what was read before that.
 */
class StepRecorder(private val activity: Activity) : MethodChannel.MethodCallHandler {

    private val context: Context = activity.applicationContext
    private val client by lazy { FitnessLocal.getLocalRecordingClient(context) }
    private val store = StepStore(context)
    private val worker = Executors.newSingleThreadExecutor()

    /** Waits for the user's answer to the permission question. */
    private var asking: MethodChannel.Result? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> start(call.argument<Boolean>("ask") == true, result)
            "stop" -> inBackground(result) {
                for (type in TYPES) runCatching { Tasks.await(client.unsubscribe(type)) }
                store.clear()
                null
            }
            "read" -> inBackground(result) { read() }
            else -> result.notImplemented()
        }
    }

    private fun start(ask: Boolean, result: MethodChannel.Result) {
        val available = GoogleApiAvailability.getInstance().isGooglePlayServicesAvailable(
            context,
            LocalRecordingClient.LOCAL_RECORDING_CLIENT_MIN_VERSION_CODE,
        )
        when {
            available != ConnectionResult.SUCCESS -> result.success("unsupported")
            allowed() -> subscribe(result)
            !ask || asking != null -> result.success("denied")
            else -> {
                asking = result
                activity.requestPermissions(
                    arrayOf(Manifest.permission.ACTIVITY_RECOGNITION),
                    REQUEST_CODE,
                )
            }
        }
    }

    /** Before Android 10 the permission is granted when the app is installed. */
    private fun allowed() = Build.VERSION.SDK_INT < Build.VERSION_CODES.Q ||
        context.checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION) ==
        PackageManager.PERMISSION_GRANTED

    fun onPermissionAnswer(requestCode: Int) {
        if (requestCode != REQUEST_CODE) return
        val result = asking ?: return
        asking = null
        if (allowed()) subscribe(result) else result.success("denied")
    }

    private fun subscribe(result: MethodChannel.Result) = inBackground(result) {
        Tasks.await(client.subscribe(LocalDataType.TYPE_STEP_COUNT_DELTA), 15, TimeUnit.SECONDS)
        // Without a distance the app estimates one from the steps.
        runCatching {
            Tasks.await(client.subscribe(LocalDataType.TYPE_DISTANCE_DELTA), 15, TimeUnit.SECONDS)
        }
        "ok"
    }

    private fun read(): Map<String, Map<String, Any>> {
        val start = Calendar.getInstance().apply {
            add(Calendar.DAY_OF_YEAR, -9)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val from = TimeUnit.MILLISECONDS.toSeconds(start.timeInMillis)
        val to = TimeUnit.MILLISECONDS.toSeconds(System.currentTimeMillis())
        val days = mutableMapOf<String, StepDay>()

        forEachHour(LocalDataType.TYPE_STEP_COUNT_DELTA, from, to) { day, hour, value ->
            days.getOrPut(day) { StepDay() }.hours[hour] += value.toInt()
        }
        runCatching {
            forEachHour(LocalDataType.TYPE_DISTANCE_DELTA, from, to) { day, _, value ->
                days.getOrPut(day) { StepDay() }.meters += value
            }
        }.onFailure { Log.w(TAG, "No distance: ${it.javaClass.simpleName}") }

        return store.merge(days).mapValues { (_, day) ->
            mapOf("hours" to day.hours.toList(), "meters" to day.meters)
        }
    }

    private fun forEachHour(
        type: LocalDataType,
        from: Long,
        to: Long,
        use: (day: String, hour: Int, value: Double) -> Unit,
    ) {
        val request = LocalDataReadRequest.Builder()
            .aggregate(type)
            .bucketByTime(1, TimeUnit.HOURS)
            .setTimeRange(from, to, TimeUnit.SECONDS)
            .build()
        val response = Tasks.await(client.readData(request), 15, TimeUnit.SECONDS)
        val time = Calendar.getInstance()
        for (bucket in response.buckets) {
            time.timeInMillis = bucket.getStartTime(TimeUnit.MILLISECONDS)
            val sum = bucket.dataSets.flatMap { it.dataPoints }.sumOf { point ->
                when (type) {
                    LocalDataType.TYPE_STEP_COUNT_DELTA ->
                        point.getValue(LocalField.FIELD_STEPS).asInt().toDouble()
                    else -> point.getValue(LocalField.FIELD_DISTANCE).asFloat().toDouble()
                }
            }
            if (sum > 0) use(StepStore.key(time), time.get(Calendar.HOUR_OF_DAY), sum)
        }
    }

    /** Runs [work] off the UI thread and answers the call on it. */
    private fun inBackground(result: MethodChannel.Result, work: () -> Any?) {
        worker.execute {
            val answer = runCatching(work)
            activity.runOnUiThread {
                answer.fold(
                    onSuccess = result::success,
                    onFailure = {
                        Log.w(TAG, "Steps failed", it)
                        result.error("steps", it.javaClass.simpleName, null)
                    },
                )
            }
        }
    }

    fun dispose() {
        worker.shutdown()
    }

    private companion object {
        const val TAG = "StepRecorder"
        const val REQUEST_CODE = 4107
        val TYPES = listOf(LocalDataType.TYPE_STEP_COUNT_DELTA, LocalDataType.TYPE_DISTANCE_DELTA)
    }
}
