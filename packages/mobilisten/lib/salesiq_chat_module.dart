import 'package:flutter/services.dart';

import 'salesiq_mobilisten.dart';

/// Provides the APIs to control chat.
///
/// It matches `ZohoSalesIQ.Chat` in the native Android and iOS SDKs. To use
/// it, call [ZohoSalesIQ.chat].
class Chat {
  // ignore_for_file: public_member_api_docs

  final MethodChannel _channel = const MethodChannel("salesiq_chat_module");

  /// Controls whether the feedback screen appears after the visitor skips the
  /// rating. The default is `true`.
  ///
  /// - [enable]: Whether the feedback screen appears after a skipped rating.
  void showFeedbackAfterSkip(bool enable) {
    Map<String, dynamic> arguments = <String, dynamic>{};
    arguments.putIfAbsent("enable", () => enable);
    _channel.invokeMethod('showFeedbackAfterSkip', arguments);
  }

  /// Lets the visitor give feedback for a finished chat for some time after
  /// it ends.
  ///
  /// - [upToDuration]: How long the visitor can give feedback after the chat
  ///   ends, in minutes.
  void showFeedback(int upToDuration) {
    Map<String, dynamic> arguments = <String, dynamic>{};
    arguments.putIfAbsent("up_to_duration", () => upToDuration);
    _channel.invokeMethod('showFeedbackUpTo', arguments);
  }

  /// Hides the queue time that the visitor sees while waiting.
  ///
  /// - [value]: Whether to hide the queue time. Pass `false` to show it.
  void hideQueueTime(bool value) {
    _channel.invokeMethod('hideQueueTime', value);
  }

  /// Opens the chat that a notification refers to.
  ///
  /// - [data]: The [SalesIQNotificationPayload] of the notification, such as
  ///   the one from [SalesIQMobilistenNotification.getPayload].
  void open(SalesIQNotificationPayload data) {
    _channel.invokeMethod('showPayloadChat', data.toMap());
  }

  /// Routes all chat requests to one operator.
  ///
  /// - [email]: The email address of the operator.
  void setOperatorEmail(String email) {
    _channel.invokeMethod('setOperatorEmail', email);
  }

  /// Shows or hides an offline banner when all departments are offline.
  ///
  /// Use this method only when the chat waiting time is set to `Infinite`.
  ///
  /// - [show]: Whether the offline banner appears.
  void showOfflineMessage(bool show) {
    _channel.invokeMethod('showOfflineMessage', show);
  }

  /// Ends a chat.
  ///
  /// - [chatID]: The ID of the chat to end.
  Future<void> end(String chatID) {
    return _channel.invokeMethod('end', chatID);
  }

  /// Returns the image of an attender, as a base64 string.
  ///
  /// - [attenderID]: The ID of the operator or bot who attends the chat.
  /// - [fetchDefaultImage]: Whether to return the default image when the
  ///   attender has no image of their own.
  Future<String> fetchAttenderImage(
      String attenderID, bool fetchDefaultImage) async {
    Map<String, dynamic> details = <String, dynamic>{};
    details.putIfAbsent("attenderID", () => attenderID);
    details.putIfAbsent("fetchDefaultImage", () => fetchDefaultImage);
    return await _channel
        .invokeMethod<String>('fetchAttenderImage', details)
        .then((value) => value ?? "");
  }

  /// Gets the chats of the visitor, as a list of [SalesIQConversation]
  /// objects.
  ///
  /// Each chat in the list is a [SalesIQChatConversation]. Pass a [status] to
  /// get only the chats with that status. Without a status, the list has every
  /// chat of the visitor. The `Future` fails with a `PlatformException` when
  /// the SDK cannot get the chats. On iOS, a chat has no
  /// `customConversationId` or `media`.
  ///
  /// - [status]: The status of the chats to return. Leave it out to return
  ///   every chat.
  Future<List<SalesIQConversation>> getList([SIQChatStatus? status]) async {
    final List? mapList =
        await _channel.invokeMethod<List>('getList', status?.toShortString());
    if (mapList == null) return [];
    final List<SalesIQConversation> conversations = [];
    for (final item in mapList) {
      final SalesIQConversation? conversation =
          SalesIQConversation.fromMap(item as Map?);
      if (conversation != null) conversations.add(conversation);
    }
    return conversations;
  }

  /// Returns whether the visitor is restricted from starting more than one open
  /// chat at the same time.
  Future<bool> get isMultipleOpenChatRestricted async {
    return await _channel
        .invokeMethod<bool>('isMultipleOpenChatRestricted')
        .then((value) => value ?? false);
  }

  /// Starts a new chat with a question.
  ///
  /// - [question]: The question that the chat starts with.
  /// - [customChatId]: Your own ID for the chat, if you want one.
  /// - [departmentName]: The name of the department to route the chat to.
  Future<SIQChat?> start(String question,
      [String? customChatId = null, String? departmentName = null]) async {
    return _channel
        .invokeMethod<Map<dynamic, dynamic>>('startNewChat', <String, dynamic>{
      'question': question,
      'custom_chat_id': customChatId,
      'department_name': departmentName,
    }).then((value) => SIQChat.fromMap(value));
  }

  /// Starts a new chat through the configured trigger.
  ///
  /// - [customChatId]: Your own ID for the chat, if you want one.
  /// - [departmentName]: The name of the department to route the chat to.
  @Deprecated(
      "This method is deprecated since v6.4.0, use initiateWithTrigger instead")
  Future<SIQChat?> startWithTrigger(
      [String? customChatId = null, String? departmentName = null]) async {
    return _channel.invokeMethod<Map<dynamic, dynamic>>(
        'startNewChatWithTrigger', <String, dynamic>{
      'custom_chat_id': customChatId,
      'department_name': departmentName,
    }).then((value) => SIQChat.fromMap(value));
  }

  /// Starts a new chat through a trigger.
  ///
  /// - [customActionName]: The name of the custom action that the trigger
  ///   listens for.
  /// - [customChatId]: Your own ID for the chat, if you want one.
  /// - [departmentName]: The name of the department to route the chat to.
  Future<SIQChat?> initiateWithTrigger(String customActionName,
      [String? customChatId, String? departmentName]) async {
    return _channel.invokeMethod<Map<dynamic, dynamic>>(
        'initiateNewChatWithTrigger', <String, dynamic>{
      'custom_action_name': customActionName,
      'custom_chat_id': customChatId,
      'department_name': departmentName,
    }).then((value) => SIQChat.fromMap(value));
  }

  /// Returns a chat, as an [SIQChat]. Returns `null` if no such chat exists.
  ///
  /// - [chatId]: The ID of the chat.
  Future<SIQChat?> get(String chatId) async {
    return _channel
        .invokeMethod<Map<dynamic, dynamic>>('getChat', <String, dynamic>{
      'chat_id': chatId,
    }).then((value) => SIQChat.fromMap(value));
  }

  /// Controls whether the SDK opens the URLs that are shared in chat.
  ///
  /// It does the same as [ZohoSalesIQ.shouldOpenUrl]. Both call the same native
  /// handler.
  ///
  /// - [openUrl]: Whether the SDK opens the URLs. Pass `false` to handle them
  ///   in your app instead.
  void shouldOpenUrl(bool openUrl) {
    _channel.invokeMethod('shouldOpenUrl', openUrl);
  }

  /// Fills the chat input field of a new chat window with a question.
  ///
  /// It does the same as [ZohoSalesIQ.setQuestion]. Both call the same native
  /// handler.
  ///
  /// - [question]: The text to fill in the chat input field.
  void setQuestion(String question) {
    _channel.invokeMethod('setQuestion', question);
  }

  /// Sets the maximum time that a visitor waits in the queue before the chat
  /// counts as missed.
  ///
  /// - [seconds]: The maximum waiting time, in seconds. To set no limit, pass
  ///   `-1`.
  void setWaitingTime(int seconds) {
    _channel.invokeMethod('setWaitingTime', seconds);
  }

  /// Sets the title of the chat window before a conversation starts.
  ///
  /// - [onlineTitle]: The title to show when operators are online.
  /// - [offlineTitle]: The title to show when operators are offline.
  void setTitle(String? onlineTitle, String? offlineTitle) {
    _channel.invokeMethod('setTitle', {
      'onlineTitle': onlineTitle,
      'offlineTitle': offlineTitle,
    });
  }

  /// Sets the offline message that appears when all operators are offline.
  ///
  /// This works only on iOS. The Android SDK has no matching API, so this call
  /// has no effect on Android.
  ///
  /// - [message]: The text of the offline message.
  void setOfflineMessage(String message) {
    _channel.invokeMethod('setOfflineMessage', message);
  }

  /// Shows or hides a component of the chat window.
  ///
  /// - [chatComponent]: The [ZSIQChatComponent] to show or hide.
  /// - [visible]: Whether the component is visible. Pass `false` to hide it.
  void setVisibility(
      final ZSIQChatComponent chatComponent, final bool visible) {
    String componentName;
    switch (chatComponent) {
      case ZSIQChatComponent.operatorImage:
        componentName = "operator_image";
        break;
      case ZSIQChatComponent.rating:
        componentName = "rating";
        break;
      case ZSIQChatComponent.feedback:
        componentName = "feedback";
        break;
      case ZSIQChatComponent.screenshot:
        componentName = "screenshot";
        break;
      case ZSIQChatComponent.preChatForm:
        componentName = "pre_chat_form";
        break;
      case ZSIQChatComponent.visitorName:
        componentName = "visitor_name";
        break;
      case ZSIQChatComponent.emailTranscript:
        componentName = "email_transcript";
        break;
      case ZSIQChatComponent.fileShare:
        componentName = "file_share";
        break;
      case ZSIQChatComponent.takePhoto:
        componentName = "take_photo";
        break;
      case ZSIQChatComponent.recordVideo:
        componentName = "record_video";
        break;
      case ZSIQChatComponent.end:
        componentName = "end";
        break;
      case ZSIQChatComponent.mediaLibrary:
        componentName = "media_library";
        break;
      case ZSIQChatComponent.endWhenInQueue:
        componentName = "end_when_in_queue";
        break;
      case ZSIQChatComponent.endWhenBotConnected:
        componentName = "end_when_bot_connected";
        break;
      case ZSIQChatComponent.endWhenOperatorConnected:
        componentName = "end_when_operator_connected";
        break;
      case ZSIQChatComponent.reopen:
        componentName = "reopen";
        break;
      case ZSIQChatComponent.call:
        componentName = "call";
        break;
      case ZSIQChatComponent.fileSharingWhenBotConnected:
        componentName = "fileSharingWhenBotConnected";
        break;
      case ZSIQChatComponent.voiceNoteWhenBotConnected:
        componentName = "voiceNoteWhenBotConnected";
        break;
      case ZSIQChatComponent.queuePosition:
        componentName = "queue_position";
        break;
    }
    _channel.invokeMethod('setComponentVisibility', <String, dynamic>{
      'component_name': componentName,
      'visible': visible,
    });
  }
}

/// Defines the components of the chat window that you can show or hide with
/// [Chat.setVisibility].
///
/// A component setting takes effect only when the matching feature is turned on
/// in the portal settings.
enum ZSIQChatComponent {
  /// The operator's profile image that appears next to their messages in the
  /// chat window.
  operatorImage,

  /// The rating prompt that lets the visitor rate the chat.
  rating,

  /// The feedback card that lets the visitor leave feedback after a chat.
  feedback,

  /// The option to capture a screenshot in the attachment menu.
  screenshot,

  /// The pre-chat form, which collects the visitor's details before the chat
  /// starts.
  preChatForm,

  /// The visitor's name on their messages and elsewhere in the chat window. It is hidden by default.
  visitorName,

  /// The option to email the chat transcript to the visitor.
  emailTranscript,

  /// The file sharing option in the attachment menu.
  fileShare,

  /// The control that lets the visitor end the chat.
  end,

  /// The option to take a photo with the camera in the attachment menu.
  takePhoto,

  /// The option to record a video in the attachment menu.
  recordVideo,

  /// The option to pick from the photo and video library, or gallery, in the
  /// attachment menu.
  mediaLibrary,

  /// The control to end the chat while the chat is waiting in the queue.
  endWhenInQueue,

  /// The control to end the chat while a bot handles the chat.
  endWhenBotConnected,

  /// The control to end the chat while an operator attends the chat.
  endWhenOperatorConnected,

  /// The control that lets the visitor reopen a closed chat.
  reopen,

  /// The voice call option in the chat window.
  call,

  /// The file sharing option while a bot handles the chat.
  fileSharingWhenBotConnected,

  /// The option to record a voice note while a bot handles the chat.
  voiceNoteWhenBotConnected,

  /// The queue position indicator that appears while the chat waits in the
  /// queue.
  queuePosition
}
