package com.abeereducation.applyuni

import android.Manifest
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Screen privacy for the document preview (spec 007, research R10).
        // The Dart side counts nested calls, so each call here is final.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SCREEN_PRIVACY_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "enable" -> setSecure(true, result)
                    "disable" -> setSecure(false, result)
                    else -> result.notImplemented()
                }
            }
        // Notification permission helpers (spec 008, research R15).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NOTIFICATIONS_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canAskAgain" -> result.success(canAskNotificationsAgain())
                    "openSettings" -> openNotificationSettings(result)
                    else -> result.notImplemented()
                }
            }
    }

    // FLAG_SECURE blocks screenshots and screen recording, and blanks the
    // app-switcher thumbnail. Window flags change on the UI thread.
    private fun setSecure(secure: Boolean, result: MethodChannel.Result) {
        runOnUiThread {
            if (secure) {
                window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            } else {
                window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            }
            result.success(null)
        }
    }

    // Whether the system will still show its notification question. Before
    // Android 13 there is no runtime permission to ask for, so the answer is
    // false (the Dart side treats those phones as already allowed).
    private fun canAskNotificationsAgain(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return false
        return shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS)
    }

    // Opens this app's notification settings; a phone with no such page gets
    // the app's details page instead.
    private fun openNotificationSettings(result: MethodChannel.Result) {
        val notificationSettings = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
            .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try {
            startActivity(notificationSettings)
        } catch (e: Exception) {
            val details = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", packageName, null))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            try {
                startActivity(details)
            } catch (e2: Exception) {
                result.error("settings_unavailable", null, null)
                return
            }
        }
        result.success(null)
    }

    private companion object {
        const val SCREEN_PRIVACY_CHANNEL = "apply_uni/screen_privacy"
        const val NOTIFICATIONS_CHANNEL = "applyuni/notifications"
    }
}
