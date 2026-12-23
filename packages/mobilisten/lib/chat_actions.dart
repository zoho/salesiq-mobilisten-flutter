import 'package:flutter/services.dart';

/// Provides the APIs to register and manage the custom chat actions that cards
/// use. The visitor triggers a chat action by tapping it on an operator or bot
/// card.
///
/// To use it, call [ZohoSalesIQ.chatActions].
class ChatActions {
  final MethodChannel _channel = const MethodChannel('salesiq_chatactions_module');

  /// Registers a chat action for use in cards.
  ///
  /// - [actionName]: The name of the chat action, as it is set in the SalesIQ
  ///   console.
  void register(String actionName) {
    _channel.invokeMethod('registerChatAction', actionName);
  }

  /// Unregisters a chat action.
  ///
  /// - [actionName]: The name of the chat action to unregister.
  void unregister(String actionName) {
    _channel.invokeMethod('unregisterChatAction', actionName);
  }

  /// Unregisters all the chat actions that were registered.
  void unregisterAll() {
    _channel.invokeMethod('unregisterAllChatActions');
  }

  /// Sets how long the SDK waits for any chat action to complete.
  ///
  /// - [timeout]: The time to wait, in seconds.
  void setTimeout(int timeout) {
    _channel.invokeMethod('setChatActionTimeout', timeout);
  }
}
