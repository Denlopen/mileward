import Flutter
import UIKit
import UserNotifications

/// Keeps the logbook and settings out of iCloud and computer backups, as
/// allowBackup="false" does on Android. Mileward's own backup file is the way
/// to move them.
enum PhoneOnly {
  static func keep(
    _ folders: [URL] = [FileManager.SearchPathDirectory.documentDirectory, .applicationSupportDirectory]
      .flatMap { FileManager.default.urls(for: $0, in: .userDomainMask) }
  ) {
    let files = FileManager.default
    var mark = URLResourceValues()
    mark.isExcludedFromBackup = true
    for folder in folders {
      try? files.createDirectory(at: folder, withIntermediateDirectories: true)
      let inside = (try? files.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
      for var url in [folder] + inside {
        try? url.setResourceValues(mark)
      }
    }
  }
}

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
    PhoneOnly.keep()
    // Again when leaving the app: the logbook may be new, and iOS can drop the mark.
    NotificationCenter.default.addObserver(
      forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main
    ) { _ in PhoneOnly.keep() }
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
