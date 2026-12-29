import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// Reads off the main thread, one photo at a time.
  private let reading = DispatchQueue(label: "mileward.reading", qos: .userInitiated)

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // So a reminder also shows while the app is open.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()
    // Receipts and dashboards. Vision reads both the same way.
    for name in ["mileward/text", "mileward/dashboard"] {
      FlutterMethodChannel(name: name, binaryMessenger: messenger)
        .setMethodCallHandler { [reading] call, result in
          guard
            call.method == "read",
            let path = (call.arguments as? [String: Any])?["path"] as? String
          else { return result(FlutterMethodNotImplemented) }
          reading.async {
            let answer: Any
            do {
              answer = try TextReader.read(path)
            } catch {
              answer = FlutterError(
                code: "unreadable", message: error.localizedDescription, details: nil)
            }
            DispatchQueue.main.async { result(answer) }
          }
        }
    }
  }
}
