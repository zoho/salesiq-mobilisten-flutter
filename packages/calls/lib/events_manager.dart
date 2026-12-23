import 'dart:async';

import 'package:flutter/services.dart';
import 'package:salesiq_mobilisten_calls/salesiq_mobilisten_calls.dart';

/// Receives the call events from the native SDK, and sends them as typed
/// [CallEvent] objects.
///
/// [ZohoSalesIQCalls.events] uses this class. Only one instance exists during
/// the app lifecycle. In most cases, listen to [ZohoSalesIQCalls.events]
/// instead.
class CallEventManager {
  static final CallEventManager _instance = CallEventManager._internal();

  /// Returns the single instance of [CallEventManager].
  ///
  /// Every call returns the same instance, so your app keeps one connection to
  /// the native event channel.
  factory CallEventManager() => _instance;

  /// The broadcast stream of call events from the native
  /// `mobilistenCallEvents` channel.
  ///
  /// The SDK sets it up once, and converts each raw event with [deserialize].
  /// It stays active during the whole app lifecycle.
  final eventChannel = EventChannel("mobilistenCallEvents")
      .receiveBroadcastStream()
      .map((event) => deserialize(event));

  CallEventManager._internal();

  /// Returns a `Stream` of `CallEvent` objects from the native SDK.
  ///
  /// It sends the same events as [ZohoSalesIQCalls.events]: [CallStateChanged],
  /// [QueuePositionChanged], [CallErrorOccurred], and [UnknownCallState]. It is
  /// a broadcast stream, so you can add more than one listener.
  Stream<CallEvent> get events => eventChannel;

  /// Converts a raw event map from the native SDK into a [CallEvent].
  ///
  /// The map has an `eventName` field and a `data` field. The method returns
  /// one of these events:
  /// - A [QueuePositionChanged] for `"queuePositionChanged"`.
  /// - A [CallStateChanged] for `"callStateChanged"`.
  /// - A [CallErrorOccurred] for `"callErrorOccurred"`.
  /// - An [UnknownCallState] for any other event, or when `data` is missing.
  ///
  /// Parameters:
  /// - [event]: The raw event map from the native SDK.
  ///
  /// Example input data:
  /// ```dart
  /// // A queue position event.
  /// {
  ///   "eventName": "queuePositionChanged",
  ///   "data": {
  ///     "conversationId": "conv_123",
  ///     "position": 2
  ///   }
  /// }
  ///
  /// // A call state event.
  /// {
  ///   "eventName": "callStateChanged",
  ///   "data": {"status": "connected", "isIncomingCall": false}
  /// }
  /// ```
  static CallEvent deserialize(Map<Object?, Object?> event) {
    final eventName = event["eventName"] as String?;
    final data = event["data"] as Map<dynamic, dynamic>?;

    switch (eventName) {
      case "queuePositionChanged":
        if (data != null) {
          return QueuePositionChanged(
            data["conversationId"] as String,
            data["position"] as int,
          );
        }
        break;

      case "callStateChanged":
        if (data != null) {
          return CallStateChanged(
            SalesIQCallState.fromMap(Map<dynamic, dynamic>.from(data)),
          );
        }
        break;

      case "callErrorOccurred":
        if (data == null) {
          break;
        }

        String message = data['message'] as String;
        int code = data['code'] as int;
        CallErrorInfo? info = CallErrorInfo.fromMap(data);
        return CallErrorOccurred(message, code, info);
    }

    return UnknownCallState();
  }
}
