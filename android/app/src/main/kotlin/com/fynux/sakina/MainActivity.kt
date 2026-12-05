package com.fynux.sakina

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var downloads: DownloadsChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        downloads = DownloadsChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        DailyDuaChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        // Plugins have their own requests, so they must still hear about it.
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        downloads?.onPermissionResult(requestCode, grantResults)
    }
}
