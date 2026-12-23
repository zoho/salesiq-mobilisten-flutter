import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    registerSalesIQNotificationCategories()

    // Ask for permission to show notifications, then register with APNs. The salesiq_mobilisten
    // plugin receives the device token and passes it to the SalesIQ SDK. Without this, SalesIQ
    // has no token to push to, and the notification extensions never run.
    let center = UNUserNotificationCenter.current()
    center.delegate = self
    center.requestAuthorization(options: [.badge, .alert, .sound]) { granted, _ in
      guard granted else { return }
      DispatchQueue.main.async {
        application.registerForRemoteNotifications()
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Registers the SalesIQ notification categories. iOS shows the Reply button on chat pushes and
  // the Accept and Decline buttons on call invitations only for registered categories. Keep the
  // identifiers as they are: the SDK matches on them when the visitor taps a button.
  private func registerSalesIQNotificationCategories() {
    let reply = UNTextInputNotificationAction(
      identifier: "Reply", title: "Reply", options: [],
      textInputButtonTitle: "Send", textInputPlaceholder: "Message")
    let chat = UNNotificationCategory(
      identifier: "GRPCHATMSG", actions: [reply], intentIdentifiers: [], options: [])

    let accept = UNNotificationAction(identifier: "Accept", title: "Accept", options: [.foreground])
    let decline = UNNotificationAction(identifier: "Decline", title: "Decline", options: [.destructive])
    let invite = UNNotificationCategory(
      identifier: "INVITE", actions: [accept, decline], intentIdentifiers: [], options: [])

    // Outbound pushes that carry a photo or video. The service extension tags them with this
    // category so the content extension can show the media. It has no buttons.
    let media = UNNotificationCategory(
      identifier: "MOBILISTEN_MEDIA", actions: [], intentIdentifiers: [], options: [])

    // This call replaces every category the app has registered, so add your own to the same set.
    UNUserNotificationCenter.current().setNotificationCategories([chat, invite, media])
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
