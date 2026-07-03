import UIKit
import Flutter
import GoogleMaps
import IOSSecuritySuite
import DTTJailbreakDetection

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    //GMSServices.provideAPIKey("AIzaSyDyF2jZu5TYaQlMgprBSLeWS5MJDTc2xFY")
        GMSServices.provideAPIKey("AIzaSyDlSSkw31UcsS-WeGTC2qRVvnZXBvYP3gs")


    GeneratedPluginRegistrant.register(with: self)

       let controller: FlutterViewController = window?.rootViewController as! FlutterViewController
            let integrityChannel = FlutterMethodChannel(name: "com.vts.gps/battery_optimization",
                                                        binaryMessenger: controller.binaryMessenger)

            integrityChannel.setMethodCallHandler({
                (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
                if call.method == "checkAppIntegrity" {
                    result(self.isDeviceJailbroken())
                } else if call.method == "isJailbroken" {
                    let isJailbroken = IOSSecuritySuite.amIJailbroken()
                    result(isJailbroken)
                }  else if call.method == "isJailbroken01" {
                   let isJailbroken = DTTJailbreakDetection.isJailbroken()
                    result(isJailbroken)
                } else {
                    result(FlutterMethodNotImplemented)
                }
            })

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

      private func isDeviceJailbroken() -> Bool {
          #if targetEnvironment(simulator)
          return false
          #else
          if FileManager.default.fileExists(atPath: "/Applications/Cydia.app") ||
              FileManager.default.fileExists(atPath: "/usr/sbin/sshd") ||
              FileManager.default.fileExists(atPath: "/bin/bash") ||
              FileManager.default.fileExists(atPath: "/etc/apt") {
              return true
          }
          return false
          #endif
      }

}
