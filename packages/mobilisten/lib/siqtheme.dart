import 'package:salesiq_mobilisten/siqtheme/colorutils.dart';
import 'package:salesiq_mobilisten/siqtheme/siqchatformtheme.dart';
import 'package:salesiq_mobilisten/siqtheme/siqchatwindowtheme.dart';
import 'package:salesiq_mobilisten/siqtheme/siqconversationtheme.dart';
import 'package:salesiq_mobilisten/siqtheme/siqemptyviewtheme.dart';
import 'package:salesiq_mobilisten/siqtheme/siqfaqtheme.dart';
import 'package:salesiq_mobilisten/siqtheme/siqfeedbacktheme.dart';
import 'package:salesiq_mobilisten/siqtheme/siqinappnotificationtheme.dart';
import 'package:salesiq_mobilisten/siqtheme/siqlaunchertheme.dart';
import 'package:salesiq_mobilisten/siqtheme/siqnavigationtheme.dart';
import 'package:salesiq_mobilisten/siqtheme/siqnonetworkbannertheme.dart';
import 'package:salesiq_mobilisten/siqtheme/siqofflinebannertheme.dart';
import 'package:salesiq_mobilisten/siqtheme/siqtabbartheme.dart';

export 'package:salesiq_mobilisten/siqtheme/colorutils.dart';
export 'package:salesiq_mobilisten/siqtheme/siqchatformtheme.dart';
export 'package:salesiq_mobilisten/siqtheme/siqchatwindowtheme.dart';
export 'package:salesiq_mobilisten/siqtheme/siqconversationtheme.dart';
export 'package:salesiq_mobilisten/siqtheme/siqemptyviewtheme.dart';
export 'package:salesiq_mobilisten/siqtheme/siqfaqtheme.dart';
export 'package:salesiq_mobilisten/siqtheme/siqfeedbacktheme.dart';
export 'package:salesiq_mobilisten/siqtheme/siqinappnotificationtheme.dart';
export 'package:salesiq_mobilisten/siqtheme/siqlaunchertheme.dart';
export 'package:salesiq_mobilisten/siqtheme/siqnavigationtheme.dart';
export 'package:salesiq_mobilisten/siqtheme/siqnonetworkbannertheme.dart';
export 'package:salesiq_mobilisten/siqtheme/siqofflinebannertheme.dart';
export 'package:salesiq_mobilisten/siqtheme/siqtabbartheme.dart';

/// The visual theme of the SDK's UI. It groups the theme settings of each
/// component in one object, such as the launcher, tab bar, navigation,
/// conversation, and chat.
class SIQTheme {
  // ignore_for_file: public_member_api_docs

  /// The SDK's primary accent color. The SDK derives the colors of buttons, the launcher, links,
  /// selected states, and highlights from it.
  String? themeColor;
  /// The theme options for the floating chat launcher button.
  SIQLauncherTheme launcher;
  /// The theme options for the tab bar of the SDK home screen.
  SIQTabBarTheme tabBar;
  /// The theme options for the navigation bar at the top of SDK screens.
  SIQNavigationTheme navigation;
  /// The theme options for the empty-state view shown when there are no conversations.
  SIQEmptyViewTheme emptyView;
  /// The theme options for the banner shown when the brand is offline.
  SIQOfflineBannerTheme offlineBanner;
  /// The theme options for the banner shown while the device has no network connection.
  SIQNoNetworkBannerTheme networkWaitingBanner;
  /// The theme options for the conversation list screen.
  SIQConversationTheme conversation;
  /// The theme options for the Knowledge Base screens that show articles.
  SIQFAQTheme faq;
  /// The theme options for the chat window.
  SIQChatWindowTheme chat;
  /// The theme options for the pre-chat and offline forms.
  SIQChatFormTheme form;
  /// The theme options for the post-chat feedback screen.
  SIQFeedbackTheme feedback;
  /// The theme options for the in-app notification banner.
  SIQInAppNotificationTheme inAppNotification;

  /// Creates a theme. Each part that you leave out keeps its default colors.
  SIQTheme({
    this.themeColor,
    SIQLauncherTheme? launcher,
    SIQTabBarTheme? tabBar,
    SIQNavigationTheme? navigation,
    SIQEmptyViewTheme? emptyView,
    SIQOfflineBannerTheme? offlineBanner,
    SIQNoNetworkBannerTheme? networkWaitingBanner,
    SIQConversationTheme? conversation,
    SIQFAQTheme? faq,
    SIQChatWindowTheme? chat,
    SIQChatFormTheme? form,
    SIQFeedbackTheme? feedback,
    SIQInAppNotificationTheme? inAppNotification,
  })  : launcher = launcher ?? SIQLauncherTheme(),
        tabBar = tabBar ?? SIQTabBarTheme(),
        navigation = navigation ?? SIQNavigationTheme(),
        emptyView = emptyView ?? SIQEmptyViewTheme(),
        offlineBanner = offlineBanner ?? SIQOfflineBannerTheme(),
        networkWaitingBanner =
            networkWaitingBanner ?? SIQNoNetworkBannerTheme(),
        conversation = conversation ?? SIQConversationTheme(),
        faq = faq ?? SIQFAQTheme(),
        chat = chat ?? SIQChatWindowTheme(),
        form = form ?? SIQChatFormTheme(),
        feedback = feedback ?? SIQFeedbackTheme(),
        inAppNotification = inAppNotification ?? SIQInAppNotificationTheme();

  /// Converts this theme to a map that the native SDKs can read.
  Map<String, dynamic> toMap() {
    return {
      'themeColor': colorToHex(themeColor),
      'Launcher': launcher.toMap(),
      'TabBar': tabBar.toMap(),
      'Navigation': navigation.toMap(),
      'EmptyView': emptyView.toMap(),
      'OfflineBanner': offlineBanner.toMap(),
      'NetworkWaitingBanner': networkWaitingBanner.toMap(),
      'Conversation': conversation.toMap(),
      'FAQ': faq.toMap(),
      'Chat': chat.toMap(),
      'Form': form.toMap(),
      'Feedback': feedback.toMap(),
      'InAppNotification': inAppNotification.toMap(),
    };
  }
}
