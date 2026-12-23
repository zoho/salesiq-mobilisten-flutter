import 'package:salesiq_mobilisten_calls/salesiq_mobilisten_calls.dart';

/// The base class of every call event that [ZohoSalesIQCalls.events] sends.
///
/// Check the type of each event to handle it.
abstract class CallEvent {}

/// Sent when the visitor's position in the call queue changes.
///
/// Position 1 means that the visitor is next in line. A lower number means
/// that the visitor is closer to an operator.
class QueuePositionChanged extends CallEvent {
  /// The ID of the conversation whose queue position changed.
  ///
  /// Use it to match the event with a call in your app.
  final String conversationId;

  /// The visitor's new position in the call queue.
  ///
  /// It is always greater than 0, and 1 means that the visitor is next in
  /// line.
  final int position;

  /// Creates a [QueuePositionChanged] event.
  ///
  /// Parameters:
  /// - [conversationId]: The ID of the conversation whose queue position
  ///   changed.
  /// - [position]: The visitor's new position in the queue. It is greater
  ///   than 0.
  QueuePositionChanged(this.conversationId, this.position);
}

/// Sent when the state of a SalesIQ call changes.
///
/// It is sent each time a call starts, connects, ends, or fails. Its [state]
/// has the new call status and whether the call is incoming.
class CallStateChanged extends CallEvent {
  /// The new state of the call.
  ///
  /// It has the call status, such as `connecting`, `connected`, or `ended`, and
  /// whether the call is incoming.
  final SalesIQCallState state;

  /// Creates a [CallStateChanged] event.
  ///
  /// Parameters:
  /// - [state]: The new state of the call.
  CallStateChanged(this.state);
}


/// Sent when an error occurs during a SalesIQ call.
///
/// For example, the SDK cannot create the call, or a call action fails. The
/// event has an error message, an error code, and more details in [info]. Use
/// them to find the cause, or to show a clear message to the visitor.
class CallErrorOccurred extends CallEvent {
  /// The message that describes the error.
  final String errorMessage;

  /// The code of the error.
  final int errorCode;

  /// More details about the error, or `null` when there are none.
  final CallErrorInfo? info;

  /// Creates a [CallErrorOccurred] event.
  ///
  /// Parameters:
  /// - [errorMessage]: The message that describes the error.
  /// - [errorCode]: The code of the error.
  /// - [info]: More details about the error, or `null` when there are none.
  CallErrorOccurred(this.errorMessage, this.errorCode, this.info);
}

/// Represents more details about a call error, in [CallErrorOccurred.info].
///
/// Each subclass describes one kind of error: [CreationFailure] or
/// [ActionFailure].
abstract class CallErrorInfo {
  /// The kind of error: `creationFailure` or `actionFailure`.
  final String type;

  /// Creates a [CallErrorInfo] of the given [type].
  CallErrorInfo(this.type);

  /// Creates a [CallErrorInfo] from the error map that the native SDK sends.
  ///
  /// Parameters:
  /// - [data]: The error map. Its `type` field names the kind of error.
  ///
  /// Returns a [CreationFailure] or an [ActionFailure], based on the `type`
  /// field, or `null` when the type is not recognized.
  static CallErrorInfo? fromMap(Map<dynamic, dynamic> data) {
    String type = data["type"];
    switch (type) {
      case "creationFailure":
        return CreationFailure();
      case "actionFailure":
        return ActionFailure.fromMap(data);
    }
    return null;
  }
}

/// Represents the details of an error when a call action fails, such as
/// accepting or ending a call.
///
/// It is the [CallErrorOccurred.info] of the error.
class ActionFailure extends CallErrorInfo {
  /// The call action that failed.
  final SalesIQCallAction action;

  /// Creates a new [ActionFailure] for the given [action].
  ActionFailure(this.action) : super("actionFailure");

  /// Creates an [ActionFailure] from the error map that the native SDK sends.
  ///
  /// Parameters:
  /// - [data]: The error map. Its `action` field names the action that
  ///   failed.
  static ActionFailure fromMap(Map<dynamic, dynamic> data) {
    SalesIQCallAction action = SalesIQCallAction.fromString(data["action"]);
    return ActionFailure(action);
  }
}

/// Represents the details of an error when the SDK cannot create or start a
/// call.
///
/// It is the [CallErrorOccurred.info] of the error.
class CreationFailure extends CallErrorInfo {
  /// Creates a [CreationFailure].
  CreationFailure() : super("creationFailure");

  /// Creates a [CreationFailure] from the error map that the native SDK sends.
  ///
  /// Parameters:
  /// - [data]: The error map from the native SDK.
  static CreationFailure fromMap(Map<dynamic, dynamic> data) {
    return CreationFailure();
  }
}

/// Sent when the SDK receives a call event that it does not recognize.
///
/// A later version of the native SDK can send events that this version does
/// not know. Handle this event safely, for example by logging it and keeping
/// your current UI.
class UnknownCallState extends CallEvent {
  /// Creates an [UnknownCallState] event.
  ///
  /// The event has no fields.
  UnknownCallState();
}
