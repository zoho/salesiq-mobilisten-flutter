//
//  NotificationService.swift
//  NotificationService
//
//  Runs before a push is shown. SalesIQ pushes go to MobilistenNotification, which sets the
//  sender name and message text, reports delivery and queues the push for the app to replay.
//  Link only MobilistenNotification to this target, never the Mobilisten SDK or a Flutter plugin.
//

import UserNotifications
import MobilistenNotification

final class NotificationService: UNNotificationServiceExtension {

    private var contentHandler: ((UNNotificationContent) -> Void)?
    private var receivedRequest: UNNotificationRequest?

    override func didReceive(_ request: UNNotificationRequest,
                             withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void) {
        self.contentHandler = contentHandler
        receivedRequest = request

        #if DEBUG
        // Prints the extension's App Group and delivery diagnostics to the device console.
        MobilistenNotification.setLoggingEnabled(true)
        #endif

        if MobilistenNotification.isMobilistenNotification(request.content.userInfo) {
            // The SDK calls contentHandler itself, exactly once.
            MobilistenNotification.handleNotificationRequest(request, contentHandler: contentHandler)
            return
        }
        // Not a SalesIQ push: deliver it as it arrived.
        contentHandler(request.content)
    }

    override func serviceExtensionTimeWillExpire() {
        // Out of time: deliver the push as it arrived.
        if let contentHandler, let receivedRequest {
            contentHandler(receivedRequest.content)
        }
    }
}
