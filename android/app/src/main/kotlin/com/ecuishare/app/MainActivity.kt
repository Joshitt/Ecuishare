package com.ecuishare.app

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // "Abrir ajustes" cuando se negó la cámara (lib/nucleo/ajustes_sistema.dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ecuishare/ajustes")
            .setMethodCallHandler { llamada, resultado ->
                if (llamada.method == "abrir") {
                    val ajustes = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                    startActivity(ajustes.setData(Uri.fromParts("package", packageName, null)))
                    resultado.success(null)
                } else {
                    resultado.notImplemented()
                }
            }
    }
}
