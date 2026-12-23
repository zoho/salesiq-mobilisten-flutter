// ignore_for_file: public_member_api_docs

import 'package:flutter/services.dart';

/// Provides the APIs to control the SalesIQ homepage. To use it, call
/// [ZohoSalesIQ.homepage].
class Homepage {
  final MethodChannel _channel = const MethodChannel('salesiq_homepage_module');

  /// Turns the homepage on or off.
  ///
  /// - [enabled]: Whether the homepage appears when the SDK opens.
  void setEnabled(bool enabled) {
    _channel.invokeMethod('setHomepageEnabled', enabled);
  }

  /// Shows or hides one widget on the homepage.
  ///
  /// - [widget]: The [SIQWidget] to show or hide.
  /// - [visible]: Whether the widget is visible. Pass `false` to hide it.
  void setVisibility(SIQWidget widget, bool visible) {
    _channel.invokeMethod('setHomepageWidgetVisibility', <String, dynamic>{
      'widget': widget.name,
      'visible': visible,
    });
  }
}

/// Defines the widgets that the SalesIQ homepage can show.
enum SIQWidget {
  /// The chat widget, which starts a new conversation.
  chat,

  /// The call widget, which starts a voice call.
  call,

  /// The widget for Knowledge Base articles.
  articles,

  /// The widget for Knowledge Base FAQs.
  faqs,

  /// The widget that shows the history of previous chats and calls.
  previousConversations,

  /// A card that shows a promotional or informational image.
  imageCard,

  /// A card that shows a promotional or informational video.
  videoCard
}
