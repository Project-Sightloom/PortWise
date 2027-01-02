package com.portwise.navyrix

import android.telephony.TelephonyManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val siren = AttentionSiren()
    private var channel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "portwise/emergency").also {
            it.setMethodCallHandler { call, result ->
                when (call.method) {
                    "country" -> result.success(runCatching {
                        (getSystemService(TELEPHONY_SERVICE) as TelephonyManager).networkCountryIso
                    }.getOrNull())
                    "sound" -> {
                        val start = call.arguments == true
                        if (!start) siren.stop()
                        result.success(!start || (hasWindowFocus() && siren.start(this)))
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onPause() {
        siren.stop()
        super.onPause()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        siren.stop()
        channel?.setMethodCallHandler(null)
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
