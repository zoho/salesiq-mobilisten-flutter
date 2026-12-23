/// The visitor action that made the SDK start a trigger. It is the
/// [SalesIQTrigger.source] of a trigger.
///
/// A trigger is checked before any conversation exists, so each source carries
/// only the trigger's own details. Switch on the subclass to read them:
///
/// ```dart
/// switch (trigger.source) {
///   case TriggerSourceLandedOnApp():
///     // The visitor opened the app.
///   case TriggerSourceAccessedPage(:final pageTitle):
///     // The visitor opened the page named pageTitle.
///   case TriggerSourceClickedOnChatWidget():
///     // The visitor opened the chat.
///   case TriggerSourcePerformedCustomAction(:final actionName):
///     // The visitor did the custom action named actionName.
/// }
/// ```
sealed class SalesIQTriggerSource {
  /// Creates a trigger source. Only the subclasses in this library extend it.
  const SalesIQTriggerSource();

  /// Creates a trigger source from the [map] that the native SDK sends, or
  /// returns `null` when its source is missing or not recognized.
  ///
  /// - [map]: The trigger data that the native SDK sends.
  static SalesIQTriggerSource? fromMap(Map<dynamic, dynamic>? map) {
    switch (map?['source']?.toString()) {
      case 'LANDED_ON_APP':
        return const TriggerSourceLandedOnApp();
      case 'ACCESSED_PAGE':
        return TriggerSourceAccessedPage(map?['pageTitle']?.toString());
      case 'CLICKED_ON_CHAT_WIDGET':
        return const TriggerSourceClickedOnChatWidget();
      case 'PERFORMED_CUSTOM_ACTION':
        return TriggerSourcePerformedCustomAction(
            map?['actionName']?.toString() ?? '');
      default:
        return null;
    }
  }
}

/// The visitor opened the app. There are no extra details.
///
/// When proactive tracking is on, the SDK asks for this source each time it
/// starts tracking the visitor, including after it reconnects.
final class TriggerSourceLandedOnApp extends SalesIQTriggerSource {
  /// Creates the source for a visitor who opened the app.
  const TriggerSourceLandedOnApp();
}

/// The visitor opened a particular page or screen of the app.
final class TriggerSourceAccessedPage extends SalesIQTriggerSource {
  /// The title of the page that the visitor opened. It is the title that your
  /// app set with `ZohoSalesIQ.tracking.setPageTitle`. When your app set none,
  /// Android uses the activity's class name. It can be `null`.
  final String? pageTitle;

  /// Creates the source for a visitor who opened the page named [pageTitle].
  const TriggerSourceAccessedPage(this.pageTitle);
}

/// The visitor opened the chat, for example by tapping the launcher. There are
/// no extra details.
final class TriggerSourceClickedOnChatWidget extends SalesIQTriggerSource {
  /// Creates the source for a visitor who opened the chat.
  const TriggerSourceClickedOnChatWidget();
}

/// The visitor did a custom action that your app registered, or your app
/// started a chat with a trigger and a custom action name.
final class TriggerSourcePerformedCustomAction extends SalesIQTriggerSource {
  /// The name of the custom action. A custom action trigger always has a name.
  final String actionName;

  /// Creates the source for a visitor who did the custom action named
  /// [actionName].
  const TriggerSourcePerformedCustomAction(this.actionName);
}

/// The details of a trigger that the SDK passes to the trigger data provider.
/// The SDK usually starts a trigger before any conversation exists.
class SalesIQTrigger {
  /// The visitor action that made the SDK start this trigger.
  final SalesIQTriggerSource source;

  /// The custom chat ID that your app passed when it started the chat with a
  /// trigger, or `null` when your app passed none. It is `null` even when the
  /// SDK created its own ID for the chat.
  final String? customChatId;

  /// Creates a trigger with the given [source] and [customChatId].
  const SalesIQTrigger({required this.source, this.customChatId});

  /// Creates a trigger from the [map] that the native SDK sends, or returns
  /// `null` when its source is missing or not recognized.
  ///
  /// - [map]: The trigger data that the native SDK sends.
  static SalesIQTrigger? fromMap(Map<dynamic, dynamic>? map) {
    final SalesIQTriggerSource? source = SalesIQTriggerSource.fromMap(map);
    if (source == null) {
      return null;
    }
    return SalesIQTrigger(
      source: source,
      customChatId: map?['customChatId']?.toString(),
    );
  }
}
