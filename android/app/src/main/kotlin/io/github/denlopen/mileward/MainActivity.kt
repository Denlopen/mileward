package io.github.denlopen.mileward

import android.icu.util.TimeZone
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val reading = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mileward/region")
            .setMethodCallHandler { call, result ->
                if (call.method == "fromTimeZone") result.success(zoneRegion())
                else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mileward/text")
            .setMethodCallHandler { call, result ->
                if (call.method == "read") {
                    read(call.argument<String>("path")!!, call.argument<Boolean>("evenShadows")!!, result)
                } else {
                    result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        reading.shutdown()
        super.onDestroy()
    }

    private fun read(path: String, evenShadows: Boolean, result: MethodChannel.Result) = reading.execute {
        val text = runCatching { TextReader(applicationContext).read(path, evenShadows) }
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
