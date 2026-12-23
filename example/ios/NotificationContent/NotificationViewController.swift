//
//  NotificationViewController.swift
//  NotificationContent
//
//  The expanded view shown when a SalesIQ chat notification is long-pressed. The SDK's view
//  controller downloads and shows the photo or video; subclass it to change its settings.
//  Link only MobilistenNotificationContent to this target, never the Mobilisten SDK or a
//  Flutter plugin.
//
//  An extension that also serves other SDKs keeps its own view controller and calls
//  MobilistenNotificationContentRenderer instead of subclassing.
//

import UIKit
import MobilistenNotificationContent

final class NotificationViewController: MobilistenNotificationContentViewController {

    override func viewDidLoad() {
        #if DEBUG
        // Prints the extension's App Group and media download diagnostics to the device console.
        MobilistenNotificationContent.setLoggingEnabled(true)
        #endif
        super.viewDidLoad()
    }
}
