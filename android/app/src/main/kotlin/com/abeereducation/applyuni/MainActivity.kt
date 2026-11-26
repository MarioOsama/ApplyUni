package com.abeereducation.applyuni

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

    private companion object {
        const val SCREEN_PRIVACY_CHANNEL = "apply_uni/screen_privacy"
    }
}
