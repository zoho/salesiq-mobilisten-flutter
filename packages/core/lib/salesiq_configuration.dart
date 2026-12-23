// ignore_for_file: public_member_api_docs

import 'salesiq_font.dart';

/// The configuration that you pass to `ZohoSalesIQ.initialize()`. It holds the
/// App Key and the Access Key of your app. It can also hold optional settings,
/// such as the call view mode on Android and custom fonts.
class SalesIQConfiguration {
  /// The App Key of your brand, which SalesIQ generates for your app.
  final String appKey;
  /// The Access Key of your brand.
  final String accessKey;
  /// The way that the call view appears on Android during a call. It has no
  /// effect on iOS.
  final SalesIQCallViewMode? androidCallViewMode;

  /// The custom fonts for the SDK's UI.
  ///
  /// This works only on Android. The iOS SDK does not support setting fonts
  /// through the SDK, so iOS ignores this value.
  final SalesIQFont? fonts;

  /// Creates the configuration that initializes the SDK, with your [appKey]
  /// and [accessKey].
  const SalesIQConfiguration(
      {required this.appKey,
      required this.accessKey,
      this.androidCallViewMode,
      this.fonts});

  /// Returns a copy of this configuration with a different call view mode or
  /// different fonts. The App Key and the Access Key stay the same.
  ///
  /// - [callViewMode]: The new call view mode on Android.
  /// - [fonts]: The new custom fonts.
  SalesIQConfiguration copyWith({
    SalesIQCallViewMode? callViewMode,
    SalesIQFont? fonts,
  }) {
    return SalesIQConfiguration(
      appKey: appKey,
      accessKey: accessKey,
      androidCallViewMode: callViewMode ?? androidCallViewMode,
      fonts: fonts ?? this.fonts,
    );
  }
}

/// Defines how the call view appears on Android during a call.
enum SalesIQCallViewMode {
  /// The call appears as a banner at the top of the screen.
  banner,

  /// The call appears in a floating window that the visitor can drag.
  floating
}
