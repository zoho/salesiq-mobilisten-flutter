import 'package:flutter/services.dart';

/// Provides the APIs to track the visitor's footpath in the SalesIQ console.
///
/// To use it, call [ZohoSalesIQ.tracking].
class Tracking {
  final MethodChannel _channel = const MethodChannel('salesiq_tracking_module');

  /// Sets the title of the current page. The title appears in the visitor's
  /// footpath in the SalesIQ console.
  ///
  /// - [pageTitle]: The title of the screen that the visitor is on.
  void setPageTitle(String pageTitle) {
    _channel.invokeMethod('setPageTitle', pageTitle);
  }
}
