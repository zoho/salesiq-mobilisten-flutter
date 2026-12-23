import 'dart:async';

import 'package:flutter/services.dart';
import 'package:salesiq_mobilisten_core/salesiq_trigger.dart';

/// Called when the SDK needs the display fields for a [trigger].
///
/// Return an empty map when you have no value for the given [trigger]. On
/// Android, a `null` result fails with error 720. To read what
/// the visitor did, switch on [SalesIQTrigger.source]:
///
/// ```dart
/// getDisplayFields: (trigger) {
///   switch (trigger.source) {
///     case TriggerSourceLandedOnApp():
///     case TriggerSourceClickedOnChatWidget():
///       return {'plan': 'Premium'};
///     case TriggerSourceAccessedPage(:final pageTitle):
///       return {'screen': pageTitle ?? 'unknown'};
///     case TriggerSourcePerformedCustomAction(:final actionName):
///       return {'action': actionName};
///   }
/// }
/// ```
typedef SalesIQTriggerDisplayFieldsProvider =
    FutureOr<Map<String, String>?> Function(SalesIQTrigger trigger);

/// The data provider callback for triggers. The SDK asks it for visitor
/// display fields each time it starts a trigger. It merges them into the
/// visitor information that the trigger's conditions check, and it never
/// stores them.
class SalesIQTriggerDataProvider {
  /// The callback that the SDK calls when it needs the display fields for a
  /// trigger.
  final SalesIQTriggerDisplayFieldsProvider? getDisplayFields;

  /// Creates a trigger data provider.
  const SalesIQTriggerDataProvider({this.getDisplayFields});
}

/// Provides the APIs for triggers, such as the trigger data provider. To use
/// it, call [ZohoSalesIQ.trigger].
class Trigger {
  final MethodChannel _channel = const MethodChannel("salesiq_trigger_module");

  static SalesIQTriggerDataProvider? _provider;
  static bool _methodHandlerRegistered = false;

  /// Registers a data provider that supplies visitor display fields for
  /// triggers.
  ///
  /// The SDK asks the provider each time it starts a trigger. This happens
  /// when the visitor opens the app, opens a page, opens the chat, or does a
  /// custom action. If the provider does not answer in time, the SDK sends the
  /// trigger without the fields. To also cover the trigger that runs when the
  /// app starts, register the provider before you initialize the SDK.
  ///
  /// - [provider]: The [SalesIQTriggerDataProvider] with your callback, or
  ///   `null` to unregister the current one.
  Future<void> setDataProvider(SalesIQTriggerDataProvider? provider) async {
    _provider = provider;
    if (!_methodHandlerRegistered) {
      _channel.setMethodCallHandler(_handleProviderCallback);
      _methodHandlerRegistered = true;
    }
    await _channel.invokeMethod('setDataProvider', <String, dynamic>{
      'displayFieldsEnabled': provider?.getDisplayFields != null,
    });
  }

  Future<dynamic> _handleProviderCallback(MethodCall call) async {
    switch (call.method) {
      case 'onDisplayFieldsRequested':
        if (_provider?.getDisplayFields == null) {
          return null;
        }
        final Map<dynamic, dynamic>? args =
            call.arguments as Map<dynamic, dynamic>?;
        final SalesIQTrigger? trigger = SalesIQTrigger.fromMap(
          args?['trigger'] as Map<dynamic, dynamic>?,
        );
        if (trigger == null) {
          return null;
        }
        return await _provider!.getDisplayFields!(trigger);
      default:
        throw MissingPluginException();
    }
  }
}
