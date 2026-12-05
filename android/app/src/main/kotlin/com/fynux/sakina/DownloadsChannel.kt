package com.fynux.sakina

import android.Manifest
import android.annotation.TargetApi
import android.app.Activity
import android.content.ContentValues
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.concurrent.Executors

/**
 * Saves images into `Download/Sakina Swipe`. Dart side: `android_downloads.dart`.
 *
 * Android 10 and newer needs no permission for this. Older versions need
 * storage access, which is requested on the first save.
 */
class DownloadsChannel(private val activity: Activity, messenger: BinaryMessenger) {
    private class Request(
        val bytes: ByteArray,
        val fileName: String,
        val result: MethodChannel.Result,
    )

    private val worker = Executors.newSingleThreadExecutor()

    /** The save waiting for the user to answer the permission dialog. */
    private var awaitingPermission: Request? = null

    init {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler(::onCall)
    }

    private fun onCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "saveImage") return result.notImplemented()

        val bytes = call.argument<ByteArray>("bytes")
        val fileName = call.argument<String>("fileName")
        if (bytes == null || fileName == null) {
            return result.error("bad_arguments", "bytes and fileName are required", null)
        }

        val request = Request(bytes, fileName, result)
        if (!needsPermission()) return save(request)

        if (awaitingPermission != null) {
            return result.error("busy", "Another save is waiting for permission", null)
        }
        awaitingPermission = request
        activity.requestPermissions(
            arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
            PERMISSION_REQUEST,
        )
    }

    fun onPermissionResult(requestCode: Int, grantResults: IntArray) {
        if (requestCode != PERMISSION_REQUEST) return
        val request = awaitingPermission ?: return
        awaitingPermission = null

        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            save(request)
        } else {
            // A null location tells Dart that access was declined.
            request.result.success(null)
        }
    }

    private fun needsPermission(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
            activity.checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) !=
            PackageManager.PERMISSION_GRANTED

    private fun save(request: Request) {
        worker.execute {
            val outcome = runCatching {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    insertIntoMediaStore(request)
                } else {
                    writeToPublicFolder(request)
                }
            }
            activity.runOnUiThread {
                outcome.fold(
                    onSuccess = { request.result.success("Downloads/$FOLDER") },
                    onFailure = { request.result.error("save_failed", it.message, null) },
                )
            }
        }
    }

    @TargetApi(Build.VERSION_CODES.Q)
    private fun insertIntoMediaStore(request: Request) {
        val resolver = activity.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, request.fileName)
            put(MediaStore.Downloads.MIME_TYPE, MIME_TYPE)
            put(MediaStore.Downloads.RELATIVE_PATH, "${Environment.DIRECTORY_DOWNLOADS}/$FOLDER")
            // Hidden from other apps until the bytes are all there.
            put(MediaStore.Downloads.IS_PENDING, 1)
        }
        val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
            ?: throw IOException("Downloads is not available")
        try {
            val stream = resolver.openOutputStream(uri)
                ?: throw IOException("Could not open $uri")
            stream.use { it.write(request.bytes) }

            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
        } catch (error: Exception) {
            resolver.delete(uri, null, null)
            throw error
        }
    }

    @Suppress("DEPRECATION")
    private fun writeToPublicFolder(request: Request) {
        val downloads = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        val directory = File(downloads, FOLDER)
        if (!directory.isDirectory && !directory.mkdirs()) {
            throw IOException("Could not create $directory")
        }
        val file = File(directory, request.fileName)
        file.writeBytes(request.bytes)
        // Makes it show up in file and gallery apps straight away.
        MediaScannerConnection.scanFile(activity, arrayOf(file.absolutePath), arrayOf(MIME_TYPE), null)
    }

    private companion object {
        const val CHANNEL = "com.fynux.sakina/downloads"
        const val FOLDER = "Sakina Swipe"
        const val MIME_TYPE = "image/png"
        const val PERMISSION_REQUEST = 4201
    }
}
