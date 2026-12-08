import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // "Abrir ajustes" cuando se negó la cámara (lib/nucleo/ajustes_sistema.dart).
    let ajustes = FlutterMethodChannel(
      name: "ecuishare/ajustes", binaryMessenger: engineBridge.applicationRegistrar.messenger())
    ajustes.setMethodCallHandler { llamada, resultado in
      guard llamada.method == "abrir", let url = URL(string: UIApplication.openSettingsURLString) else {
        resultado(FlutterMethodNotImplemented)
        return
      }
      UIApplication.shared.open(url)
      resultado(nil)
    }
  }
}
