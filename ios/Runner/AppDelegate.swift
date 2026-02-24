import Flutter
import UIKit
import CleverTapSDK
import clevertap_plugin // Keep this import for the plugin's own setup

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    // --- YOUR EXISTING CLEVERTAP SETUP (KEEP THIS) ---
    CleverTap.autoIntegrate()
    CleverTapPlugin.sharedInstance()?.applicationDidLaunch(options: launchOptions)
    CleverTap.setDebugLevel(CleverTapLogLevel.debug.rawValue)
    
    // ---- START: ADDED METHOD CHANNEL SETUP ----
    guard let controller = window?.rootViewController as? FlutterViewController else {
      fatalError("rootViewController is not type FlutterViewController")
    }
    
    // 1. Define the channel name (must be IDENTICAL to the one in your Flutter code)
    let cleverTapChannel = FlutterMethodChannel(name: "com.example.flutter_hybrid/clevertap",
                                              binaryMessenger: controller.binaryMessenger)
    
    // 2. Set up the handler to listen for calls from Flutter
    cleverTapChannel.setMethodCallHandler({
      (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      
      // 3. Check which method is being called
      if call.method == "forceReset" {
        self.forceResetCleverTapInstance() // Call our new native function
        result("iOS CleverTap force reset initiated.") // Send a success message back to Flutter
      } else {
        result(FlutterMethodNotImplemented)
      }
    })
    // ---- END: ADDED METHOD CHANNEL SETUP ----

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // ---- START: ADDED HELPER FUNCTIONS ----
  // These are the native functions that will be executed when called from Flutter.

  /**
   * WARNING: This manipulates CleverTap's internal storage and uses private APIs.
   * It is a fragile, non-standard approach that may break with SDK updates.
   */
    private func forceResetCleverTapInstance() {
        // 1. Unregister APNS
        DispatchQueue.main.async {
          UIApplication.shared.unregisterForRemoteNotifications()
        }

        guard let cleverTapInstance = CleverTap.sharedInstance() else {
          self.registerForPush()
          return
        }

        // 2. Perform Private Reset (Requires Bridging Header)
        // If you haven't set up the Bridging Header yet, comment this line out.
//        cleverTapInstance._asyncSwitchUser([:], withCachedGuid: "", andCleverTapID: "", forAction: "reset")

        // 3. File Cleanup
        // FIXED: Removed 'if let'. accountId is not optional, so we access it directly.
        let accountId = cleverTapInstance.config.accountId
        print("AccountID", accountId)
        let fileName = "clevertap-\(accountId)-userprofile.plist"
          
        if let libraryDir = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first {
          let filePath = libraryDir.appendingPathComponent(fileName).path
          if FileManager.default.fileExists(atPath: filePath) {
            try? FileManager.default.removeItem(atPath: filePath)
            print("Deleted CleverTap user profile plist.")
          }
        }
        
        // 4. Manual UserDefaults Cleanup (Extra safety)
        let defaults = UserDefaults.standard
        defaults.dictionaryRepresentation().keys.forEach { key in
          if key.contains("WizRocket") {
            if key != "WizRocketdevice_token" && key != "WizRocketfirstTime" {
              defaults.removeObject(forKey: key)
            }
          }
        }
        defaults.synchronize()

        // 5. Re-register for Push
        self.registerForPush()
      }

  /**
   * A standard helper function to register for remote push notifications.
   */
  private func registerForPush() {
    UNUserNotificationCenter.current().requestAuthorization(options: [.sound, .alert, .badge]) { granted, error in
      if granted {
        DispatchQueue.main.async {
          UIApplication.shared.registerForRemoteNotifications()
        }
      } else if let error = error {
        print("Push notification authorization error: \(error.localizedDescription)")
      }
    }
  }
  // ---- END: ADDED HELPER FUNCTIONS ----
}
