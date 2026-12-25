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

    let launcherChannel = FlutterMethodChannel(
      name: "com.scandaglio/launcher",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    launcherChannel.setMethodCallHandler { call, result in
      guard call.method == "openUrl",
        let args = call.arguments as? [String: Any],
        let rawUrl = args["url"] as? String,
        let url = URL(string: rawUrl)
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.main.async {
        UIApplication.shared.open(url, options: [:]) { opened in
          result(opened)
        }
      }
    }
  }
}
