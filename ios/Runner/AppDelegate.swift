import UIKit
import Flutter
import GoogleMaps
@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

//    GMSServices.provideAPIKey("AIzaSyDZhXGGdgE9f0oCwv1Pe_8JRUQHIGFRjN8")

    GMSServices.provideAPIKey("AIzaSyDnErp0OH-fue811TUcy2busmr2eRatmew")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
