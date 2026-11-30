package com.muhammadalam.measurekit

import android.os.Build
import android.util.DisplayMetrics
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Exposes the physical panel density to Dart so the Smart Ruler can draw
 * real millimetres before the user calibrates it with a card.
 */
class MainActivity : FlutterActivity() {
    private val channel = "measurekit/display"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "metrics" -> {
                        val dm: DisplayMetrics = resources.displayMetrics
                        result.success(
                            mapOf(
                                "xdpi" to dm.xdpi.toDouble(),
                                "ydpi" to dm.ydpi.toDouble(),
                                "density" to dm.density.toDouble(),
                                "densityDpi" to dm.densityDpi,
                                "sdk" to Build.VERSION.SDK_INT,
                            )
                        )
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
