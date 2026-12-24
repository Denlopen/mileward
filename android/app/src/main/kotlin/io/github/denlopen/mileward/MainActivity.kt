package io.github.denlopen.mileward

import android.icu.util.TimeZone
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mileward/region")
            .setMethodCallHandler { call, result ->
                if (call.method == "fromTimeZone") result.success(zoneRegion())
                else result.notImplemented()
            }
    }

    /** The country the phone's time zone is in, null for the likes of UTC. */
    private fun zoneRegion(): String? = try {
        TimeZone.getRegion(java.util.TimeZone.getDefault().id).takeIf { it.length == 2 }
    } catch (e: IllegalArgumentException) {
        null
    }
}
