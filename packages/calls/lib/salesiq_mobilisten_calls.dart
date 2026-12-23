import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:salesiq_mobilisten_calls/call_events.dart';
import 'package:salesiq_mobilisten_core/salesiq_configuration.dart';
import 'package:salesiq_mobilisten_core/salesiq_conversation.dart';
import 'package:salesiq_mobilisten_core/salesiq_conversation_attributes.dart';
import 'package:salesiq_mobilisten_core/utils/image/utility.dart';
import 'package:salesiq_mobilisten_core/utils/salesiq_calls_helper.dart';

import 'events_manager.dart';

export 'package:salesiq_mobilisten_calls/call_events.dart';
export 'package:salesiq_mobilisten_calls/views/call_status_view.dart';
export 'package:salesiq_mobilisten_core/salesiq_conversation.dart';
export 'package:salesiq_mobilisten_core/salesiq_conversation_attributes.dart';
export 'package:salesiq_mobilisten_core/salesiq_department.dart';

/// Provides the APIs for SalesIQ voice calls: starting and ending calls,
/// following call events, switching the call screen between full screen and a
/// floating window, and showing or hiding parts of the call screen.
///
/// All members are static. The members that return data, such as [start],
/// [end], [getList], and [isEnabled], return a `Future`.
class ZohoSalesIQCalls {
  static const MethodChannel _channel = MethodChannel('mobilisten_calls_api');

  /// Returns a broadcast `Stream` of call events.
  ///
  /// The stream sends a [CallEvent] each time something changes in a call:
  /// [CallStateChanged] when the call status changes, [QueuePositionChanged]
  /// when the visitor's position in the call queue changes, [CallErrorOccurred]
  /// when an error occurs during a call, and [UnknownCallState] when the SDK
  /// receives an event that it does not recognize.
  static Stream<CallEvent> get events => CallEventManager().events;

  /// Returns whether voice calls are turned on for your brand.
  ///
  /// Calls are on by default. The value is `false` only when calls are turned
  /// off for your brand, a network error occurs, or the SDK is not initialized.
  static Future<bool> get isEnabled async => await _channel
      .invokeMethod<bool>('isEnabled')
      .then((onValue) => onValue ?? false);

  /// Returns the ID of the current call, or `null` when there is no active
  /// call, the call is not set up yet, or an error occurs.
  static Future<String?> get currentCallId async =>
      await _channel.invokeMethod<String?>('currentCallId');

  /// Returns the state of the current call, as a [SalesIQCallState].
  ///
  /// The `Future` always completes with a state. When there is no call, the
  /// status is [SalesIQCallStatus.none]. When the SDK cannot read the state,
  /// the status is [SalesIQCallStatus.invalid].
  static Future<SalesIQCallState> get currentState async {
    return await _channel.invokeMapMethod('currentCallState').then((onValue) =>
        SalesIQCallState.fromMap(onValue?.cast<dynamic, dynamic>()));
  }

  /// Shows the call screen of the current call at full size, with all the call
  /// controls and details. Call this method only when there is an active call.
  static void enterFullScreenMode() {
    _channel.invokeMethod('enterFullScreenMode');
  }

  /// Shrinks the call screen of the current call into a small floating window,
  /// so the visitor can use the rest of your app during the call. Call this
  /// method only when there is an active call.
  static void enterFloatingViewMode() {
    _channel.invokeMethod('enterFloatingViewMode');
  }

  /// Sets the title of the call screen, for when operators are online and
  /// for when they are offline.
  ///
  /// - [onlineTitle]: The title to show when operators are available for
  ///   calls. To use the default title, pass `null`.
  /// - [offlineTitle]: The title to show when no operators are available for
  ///   calls. To use the default title, pass `null`.
  static void setTitle(String? onlineTitle, String? offlineTitle) {
    _channel.invokeMethod('setTitle', {
      'onlineTitle': onlineTitle,
      'offlineTitle': offlineTitle,
    });
  }

  /// Sets the icon that appears on the iOS CallKit call screen. This method
  /// works only on iOS and has no effect on Android.
  ///
  /// - [icon]: The icon image, as a `String` with an image URL, a Flutter asset
  ///   path, a `file://` URI, or a base64 string. The icon must meet the
  ///   CallKit requirements of iOS.
  static void setIOSCallKitIcon(dynamic icon) async {
    if (icon is String && icon.isNotEmpty) {
      String? base64Image = await getBase64EncodedImage(icon);
      if (base64Image != null) {
        _channel.invokeMethod('setCallKitIcon', base64Image);
        return;
      }
    }
    _channel.invokeMethod('setCallKitIcon', icon);
  }

  /// Turns on VoIP (PushKit) call notifications for iOS. This method works only
  /// on iOS. On Android, call notifications arrive through FCM, which you set
  /// up with `registerPush` in the notification module, so this call has no
  /// effect.
  ///
  /// - [token]: The VoIP push token that PushKit gives your app.
  /// - [isTestDevice]: Whether this device is a test device. The default is
  ///   `false`.
  /// - [mode]: The APNs environment to register with. While you test with a
  ///   development build, pass [APNSMode.sandbox]. The default is
  ///   [APNSMode.production].
  static Future<void> enableVoIP(String token,
      {bool isTestDevice = false, APNSMode mode = APNSMode.production}) {
    return _channel.invokeMethod('enableVoIP', {
      'token': token,
      'isTestDevice': isTestDevice,
      'mode': mode.name,
    });
  }

  /// Handles the action of a VoIP (PushKit) notification that your app
  /// received. This method works only on iOS. On Android, it completes right
  /// away.
  ///
  /// - [info]: The payload of the VoIP notification.
  static Future<void> handleVOIPNotificationAction(Map info) async {
    await _channel.invokeMethod('handleVOIPNotificationAction', info);
  }

  /// Starts a voice call, or resumes an existing call. Returns the
  /// [SalesIQConversation] of the call, or `null` if the call could not start.
  ///
  /// - [id]: The ID of an existing conversation to start the call in. If it is
  ///   `null`, or no conversation has this ID, the SDK starts a new
  ///   conversation.
  /// - [displayActiveCall]: Whether to open the screen of a call that is
  ///   already in progress. The default is `true`.
  /// - [attributes]: The attributes of the conversation, such as the name
  ///   shown for it and more information about it.
  static Future<SalesIQConversation?> start(
      {String? id = null,
      bool displayActiveCall = true,
      SalesIQConversationAttributes? attributes = null}) async {
    Map<String, Object> map = {
      'displayActiveCall': displayActiveCall,
    };
    if (id != null) {
      map['id'] = id;
    }
    if (attributes != null) {
      map['attributes'] = await attributes.toMap();
    }
    return await _channel.invokeMapMethod('start', map).then((onValue) =>
        SalesIQConversation.fromMap(onValue?.cast<dynamic, dynamic>()));
  }

  static List<SalesIQConversation> _getConversations(
      List<Map<dynamic, dynamic>>? conversationsList) {
    if (conversationsList == null || conversationsList.isEmpty) {
      return [];
    }
    List<SalesIQConversation> conversations = [];
    for (var conversationMap in conversationsList) {
      SalesIQConversation? conversation =
          SalesIQConversation.fromMap(conversationMap);
      if (conversation != null) {
        conversations.add(conversation);
      }
    }
    return conversations;
  }

  /// Ends the current call. Returns the [SalesIQConversation] that ended, or
  /// `null` if no call was active or an error occurred. The conversation has
  /// the operator's details, and its `media` has the call times and who ended
  /// the call.
  static Future<SalesIQConversation?> end() async {
    return await _channel.invokeMapMethod('end').then((onValue) =>
        SalesIQConversation.fromMap(onValue?.cast<dynamic, dynamic>()));
  }

  /// Sets the quick replies that the visitor can send when they decline an
  /// incoming call. They appear in the incoming call notification. This method
  /// works only on Android. Set the messages before you call
  /// `ZohoSalesIQ.initialize()`.
  ///
  /// - [messages]: The quick replies. Each string becomes one reply that the
  ///   visitor can send.
  static void setAndroidReplyMessages(List<String> messages) {
    _channel.invokeMethod('setAndroidReplyMessages', {'messages': messages});
  }

  /// Shows or hides a part of the call screen. The change applies right away,
  /// to the current call and to later calls.
  ///
  /// - [component]: The part of the call screen to show or hide. For the
  ///   parts, check [CallComponent].
  /// - [isVisible]: `true` to show the part, or `false` to hide it.
  static void setVisibility(CallComponent component, bool isVisible) {
    _channel.invokeMethod('setVisibility', {
      'component': component.name,
      'isVisible': isVisible,
    });
  }

  /// Returns the visitor's call conversations, as a list of
  /// [SalesIQConversation], or an empty list when there are no conversations
  /// or an error occurs.
  ///
  /// Each item is a [SalesIQCallConversation]. When the native SDK includes
  /// chats, an item can also be a [SalesIQChatConversation], so check the type
  /// of each item before you read its fields.
  static Future<List<SalesIQConversation>> getList() async {
    return await _channel.invokeListMethod('getCallConversations').then(
        (onValue) => _getConversations(onValue?.cast<Map<dynamic, dynamic>>()));
  }

  /// Returns the parameters that create the native Android call status bar,
  /// which lets the visitor get back to the call from anywhere in your app. In
  /// most cases, use the [SalesIQAndroidCallStatusBarView] widget, which calls
  /// this method for you. This method works only when the Android call view
  /// mode is [SalesIQCallViewMode.banner].
  ///
  /// - [isDarkMode]: `true` if your app shows its dark theme, so the bar
  ///   matches it.
  ///
  /// The returned [Map] holds `viewType`, the ID of the native view type,
  /// `success`, whether the SDK created the view parameters, and the other
  /// parameters that Android needs to create the view.
  static Future<Map> getStatusBarView(bool isDarkMode) async {
    if (SalesIQCallsHelper.currentAndroidCallViewMode !=
        SalesIQCallViewMode.banner) {
      return Future.value({
        "success": false,
        "message": "Call view mode is not set to banner."
      });
    }
    return await _channel
        .invokeMethod('getStatusBarView', {"isDarkMode": isDarkMode});
  }

  /// Returns a [Widget] that embeds the native Android call status bar in an
  /// [AndroidView]. The bar shows the call details in a compact form and
  /// handles the visitor's taps. [SalesIQAndroidCallStatusBarView] usually
  /// calls this method, but you can call it yourself for a custom layout.
  ///
  /// - [viewType]: The native view type ID that [getStatusBarView] returns.
  /// - [params]: The creation parameters of the native view, usually the map
  ///   that [getStatusBarView] returns.
  static Widget buildStatusBarView(
      {required String viewType, Map<dynamic, dynamic>? params}) {
    return AndroidView(
        viewType: viewType,
        creationParams: params,
        creationParamsCodec: const StandardMessageCodec(),
        gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
          Factory<OneSequenceGestureRecognizer>(
            () => EagerGestureRecognizer(),
          ),
        },
        clipBehavior: Clip.none);
  }
}

/// Defines the parts of the call screen that you can show or hide with
/// [ZohoSalesIQCalls.setVisibility].
enum CallComponent {
  /// The name of the operator on the call.
  operatorName,

  /// The profile image of the operator on the call.
  operatorImage,

  /// The pre-chat form, which collects the visitor's details before the call
  /// starts.
  preChatForm,

  /// The visitor's position in the call queue, which shows how many visitors
  /// are ahead.
  queuePosition
}

/// Defines the status of a SalesIQ call.
///
/// A call usually moves through the statuses in this order:
/// 1. It starts at [none], and then moves through [calling], [ringing],
///    [connecting], and [connected].
/// 2. A connected call moves to [reconnecting] when the connection has
///    problems.
/// 3. A call waits in [queue] when all operators are busy.
/// 4. A call ends in [ended], [missed], [cancelled], [declined], or [failed].
enum SalesIQCallStatus {
  /// No call is in progress, or no status is available. This is the default
  /// status.
  none,

  /// The call request is sent, but the call has not reached the recipient yet.
  calling,

  /// The call is ringing for the recipient, and is waiting for an answer.
  ringing,

  /// The recipient answered, and the SDK is setting up the connection.
  connecting,

  /// The call is connected, and both sides can talk.
  connected,

  /// The call is on hold.
  ///
  /// This works only on Android. The iOS SDK does not report an on-hold status.
  onHold,

  /// The connection was lost, and the SDK is trying to reconnect.
  reconnecting,

  /// The call ended normally, after either side hung up.
  ended,

  /// Nobody answered the call before it timed out.
  missed,

  /// The caller canceled the call before it was answered.
  cancelled,

  /// The recipient declined the call.
  declined,

  /// The call failed because of a technical problem, such as a network error.
  failed,

  /// The call is waiting in the queue, because no operators are available
  /// right now.
  queue,

  /// The status is not recognized. It is the fallback for unknown status
  /// values.
  invalid;

  /// Returns `true` when the call is in progress or is waiting to connect.
  ///
  /// The active states are [calling], [ringing], [connecting], [connected],
  /// [onHold], [reconnecting], and [queue]. All other states are inactive. Use
  /// it to decide when to show your call controls.
  bool get isCallActive => {
        SalesIQCallStatus.calling,
        SalesIQCallStatus.ringing,
        SalesIQCallStatus.connecting,
        SalesIQCallStatus.connected,
        SalesIQCallStatus.onHold,
        SalesIQCallStatus.reconnecting,
        SalesIQCallStatus.queue,
      }.contains(this);

  /// Returns the [SalesIQCallStatus] for a status string from the native SDK,
  /// or [invalid] when [value] is `null` or matches no status.
  ///
  /// The match is case-sensitive and uses the name of the enum value. For
  /// example, `'calling'` gives [SalesIQCallStatus.calling], and `'on_hold'`
  /// gives [SalesIQCallStatus.onHold].
  ///
  /// - [value]: The status string, such as `'connected'`. It can be `null`.
  static SalesIQCallStatus fromString(String? value) {
    if (value == null) {
      return SalesIQCallStatus.invalid;
    } else if (value == "on_hold") {
      return SalesIQCallStatus.onHold;
    }
    return SalesIQCallStatus.values.firstWhere(
      (e) => e.toString().split('.').last == value,
      orElse: () => SalesIQCallStatus.invalid,
    );
  }
}

/// Defines the APNs environment for VoIP (PushKit) notifications on iOS. Pass
/// it to [ZohoSalesIQCalls.enableVoIP].
enum APNSMode {
  /// The APNs sandbox environment, for development builds.
  sandbox,

  /// The APNs production environment, for release builds.
  production
}

/// Defines the actions that the visitor or the SDK can take on a SalesIQ call.
///
/// An [ActionFailure] uses it to name the action that failed.
enum SalesIQCallAction {
  /// Ends the call.
  end,

  /// Marks the call as missed.
  miss,

  /// Cancels the call before it is answered.
  cancel,

  /// Invites another participant to the call.
  invite,

  /// Accepts an incoming call.
  accept,

  /// Rejects an incoming call.
  reject,

  /// The action is not recognized. It is the fallback for unknown action
  /// values.
  invalid;

  /// Returns the [SalesIQCallAction] for an action string from the native SDK,
  /// or [invalid] when [value] is `null` or matches no action.
  ///
  /// - [value]: The action string, such as `'end'`. It can be `null`.
  static SalesIQCallAction fromString(String? value) {
    if (value == null) {
      return SalesIQCallAction.invalid;
    }

    return SalesIQCallAction.values.firstWhere(
      (e) => e.toString().split('.').last == value,
      orElse: () => SalesIQCallAction.invalid,
    );
  }
}

/// Represents the state of a SalesIQ call at one moment: its [status] and
/// whether it is incoming.
///
/// The object does not change. When the call state changes, the SDK sends a
/// new [SalesIQCallState] in a [CallStateChanged] event.
class SalesIQCallState {
  /// The current status of the call, such as `calling`, `connected`, or
  /// `ended`.
  ///
  /// For the list of statuses, check [SalesIQCallStatus].
  final SalesIQCallStatus status;

  /// Whether the call is incoming.
  ///
  /// - `true`: The call is incoming.
  /// - `false`: The visitor started the call, so it is outgoing.
  /// - `null`: The direction is unknown or does not apply.
  ///
  /// Use it to choose the right controls, such as answer and decline buttons
  /// for an incoming call, or a hang-up button.
  final bool? isIncomingCall;

  /// Creates a [SalesIQCallState].
  ///
  /// - [status]: The status of the call.
  /// - [isIncomingCall]: Whether the call is incoming. Pass `null` when the
  ///   direction is unknown or does not apply.
  SalesIQCallState({required this.status, this.isIncomingCall});

  /// Creates a [SalesIQCallState] from the state map that the native SDK
  /// sends. When [map] is `null`, the state has the status
  /// [SalesIQCallStatus.invalid] and a `null` direction. A missing or unknown
  /// `status` also gives [SalesIQCallStatus.invalid].
  ///
  /// - [map]: The state map, with a `status` string and an `isIncomingCall`
  ///   value. It can be `null`.
  factory SalesIQCallState.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) {
      return SalesIQCallState(
        status: SalesIQCallStatus.invalid,
        isIncomingCall: null,
      );
    }

    return SalesIQCallState(
      status: SalesIQCallStatus.fromString(map['status']),
      isIncomingCall: map['isIncomingCall'],
    );
  }
}
