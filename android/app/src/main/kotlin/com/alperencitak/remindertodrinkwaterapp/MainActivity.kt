package com.alperencitak.remindertodrinkwaterapp

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import com.alperencitak.remindertodrinkwaterapp.notification.LegacyMigration
import com.alperencitak.remindertodrinkwaterapp.steps.StepRecorder
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private var steps: StepRecorder? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        steps = StepRecorder(this).also {
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dwr/steps")
                .setMethodCallHandler(it)
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dwr/native")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "readLegacySettings" -> {
                        // DataStore reads block, keep them off the UI thread.
                        Thread {
                            val settings = LegacyMigration.readLegacySettings(applicationContext)
                            LegacyMigration.cancelLegacyAlarm(applicationContext)
                            runOnUiThread { result.success(settings) }
                        }.start()
                    }
                    "adUnitId" -> result.success(BuildConfig.ADMOB_AD_UNIT_ID)
                    "openNotificationSettings" -> {
                        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                        } else {
                            appSettings()
                        }
                        startActivity(intent)
                        result.success(null)
                    }
                    "openAppSettings" -> {
                        startActivity(appSettings())
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun appSettings() = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
        .setData(Uri.fromParts("package", packageName, null))

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        steps?.onPermissionAnswer(requestCode)
    }

    override fun onDestroy() {
        steps?.dispose()
        super.onDestroy()
    }
}
