package io.github.denlopen.mileward

import android.content.ClipData
import android.content.Intent
import android.icu.util.TimeZone
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val reading = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Versions that read receipts with Tesseract unpacked its 4 MB model here.
        reading.execute { File(noBackupFilesDir, "tessdata").deleteRecursively() }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mileward/region")
            .setMethodCallHandler { call, result ->
                if (call.method == "fromTimeZone") result.success(zoneRegion())
                else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mileward/text")
            .setMethodCallHandler { call, result ->
                if (call.method == "read") {
                    val path = call.argument<String>("path")!!
                    answer(result) { DashboardReader(applicationContext).read(path, DashboardReader.RECEIPT_SIDE) }
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mileward/dashboard")
            .setMethodCallHandler { call, result ->
                if (call.method == "read") {
                    val path = call.argument<String>("path")!!
                    answer(result) { DashboardReader(applicationContext).read(path) }
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mileward/backup")
            .setMethodCallHandler { call, result ->
                if (call.method == "share") {
                    runCatching { share(File(call.argument<String>("path")!!)) }.fold(
                        { result.success(null) },
                        { result.error("unshared", it.message, null) },
                    )
                } else {
                    result.notImplemented()
                }
            }
    }

    /** Opens the share sheet; only the app picked there may read [backup]. */
    private fun share(backup: File) {
        val uri = FileProvider.getUriForFile(this, "$packageName.backups", backup)
        val send = Intent(Intent.ACTION_SEND)
            .setType("application/json")
            .putExtra(Intent.EXTRA_STREAM, uri)
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        send.clipData = ClipData.newRawUri(backup.name, uri)
        startActivity(Intent.createChooser(send, null))
    }

    override fun onDestroy() {
        reading.shutdown()
        super.onDestroy()
    }

    /** Reads off the main thread, one photo at a time. */
    private fun answer(result: MethodChannel.Result, read: () -> List<Map<String, Any>>) = reading.execute {
        val text = runCatching(read)
        runOnUiThread {
            text.fold(
                { result.success(it) },
                { result.error("unreadable", it.message, null) },
            )
        }
    }

    /** The country the phone's time zone is in, null for the likes of UTC. */
    private fun zoneRegion(): String? = try {
        TimeZone.getRegion(java.util.TimeZone.getDefault().id).takeIf { it.length == 2 }
    } catch (e: IllegalArgumentException) {
        null
    }
}
