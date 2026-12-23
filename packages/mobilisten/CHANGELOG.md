## Mobilisten Plugin Changelog

### 7.0.0 - 22 Dec 2026

The first stable release of 7.0.0. It includes 7.0.0-beta.1 to 7.0.0-beta.3, listed below, and these changes since 7.0.0-beta.3.

> **Upgrading from 6.x?** 7.0.0 works only on SalesIQ portals migrated to Brands v2.0. It needs Flutter 3.38, Dart 3.10, iOS 15.0, and Android API level 23. Read the Migration guide in the [Flutter SDK documentation](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-installation.html) first.

#### ⚠️ Breaking changes

- Knowledge Base: `Resource` is a sealed class, either a `ResourceArticle` (`title`, `content`) or a `ResourceFAQ` (`defaultQuestion`, `questions`, `answer`, with the question as `title`). `questions` is available only on Android. The models are immutable, and `Resource.id`, `User.id`, `ResourceCategory.id`, `ResourceDepartment.id`, and `ResourceDepartment.name` are required. `Stats` and `ResourceCategory` counts are `int`, and `-1` when not available. `Result.resources` is a `List<Resource>` that leaves out items without an ID.
- Screens: `SIQScreen`, `SIQConversationList`, and `SIQSessionBehavior` are sealed classes. `SIQSessionBehavior.alwaysNew()` and `.continueOrNew()` need a session type, kept in `type`. `SIQConversationScreen.withId()` needs a `sessionType`, and `SIQConversationScreen.withList()` needs a `list`. `SIQConversationList.chat()` and `.call()` now show ongoing conversations instead of all of them, and `withId()` shows no list by default.
- `SalesIQNotificationPayload` is sealed with final subclasses, and `SalesIQNotificationPayloadCallDetails.operation` is required.
- New enum values (`ResourceType.faqs`, `SIQWidget.faqs`, `MediaStatus.rejected`, and `SIQConfiguration` keys) need a case in any `switch` statement that has no `default`.
- The queue position event is now `chatQueuePositionChanged` on both platforms. Change any comparison with the string `'chatQueuePositionChange'`. The `SIQEvent` constant keeps working.
- iOS: `SIQConfiguration.SecretFieldsProviderTimeout` and `DisplayFieldsProviderTimeout` take milliseconds, as `setTimeout` does. Multiply any value that you set in seconds by 1000.
- iOS: from iOS SDK 11.1.0, `processNotificationWithInfoForiOS` no longer opens the chat. If you handle notifications yourself, pass taps to `notification.handlePushNotificationAction`.
- iOS theme: use `incomingCommentBackgroundColor` and `outgoingCommentBackgroundColor` in `SIQFileMessageTheme`, and `repliedMessageHighlightColor` in `SIQMessageCommonTheme`.
- `SIQConfiguration`: use `ChatBotCarouselCardPropertiesOrientation` and `ChatBotCarouselCardImageVisibility` for the carousel cards of a bot. These keys have new names.
- Android: five string keys that apps can override are renamed. If you override one in `strings.xml`, use the new name.

  | Old key | New key |
  |---|---|
  | `siq_faqs_count_single` | `siq_mobilisten_resource_faqs_count_one` (now `%1$d FAQ`) |
  | `siq_faqs_count_many` | `siq_mobilisten_resource_faqs_count_other` |
  | `siq_articles_count_single` | `siq_mobilisten_resource_articles_count_one` (now `%1$d article`) |
  | `siq_articles_count_many` | `siq_mobilisten_resource_articles_count_other` |
  | `siq_phone_number_bottom_sheet` | `siq_mobilisten_country_phone_number_bottom_sheet` |

#### ✨ New

- FAQs on iOS: `ResourceType.faqs` works with every `knowledgeBase` API on both platforms, with `SIQWidget.faqs` for the homepage and `SIQKnowledgeBaseScreen.faqs()` to open them. `SIQKnowledgeBaseScreen.both()` opens articles and FAQs together on Android.
- `ZohoSalesIQ.trigger.setDataProvider()` gives the SDK visitor display fields each time it starts a trigger. `SalesIQTrigger.source` tells you what started it.
- `ZohoSalesIQ.chat.getList()` returns the visitor's chats as `SalesIQConversation` objects. Pass a `SIQChatStatus` to filter them. Every status works on both platforms.
- `ZohoSalesIQ.setTimeout()` sets how long the SDK waits for your data provider, in milliseconds.
- Android `SIQConfiguration` keys: `FeedbackCardsDeletionExpiryDuration`, `ReplyEnabled`, and `AllowTriggersInsideSDKChatWidget`. iOS ignores them.
- iOS theme: `SIQMessageTheme.commandActionButton` styles the **Restart** and **Setback** buttons of a bot.
- From the native SDKs, with no code change: Dynamic FAQs, AI agent (Zia Agent) chats, and **Restart** and **Setback** bot actions on both platforms. On Android, also a leave-a-message option when all operators are busy, follow-ups and attachments on articles and FAQs, and video playback in the media viewer. The `siq_dialog_sub_text_color` theme attribute colors the text below the title of SDK dialogs.

#### 🔧 Changed

- iOS: the plugin no longer installs the iOS SDK from CocoaPods. With Swift Package Manager, it uses `SalesIQ-Mobilisten-iOS-SP` 11.2.1. With CocoaPods, `pod install` downloads the same release from GitHub and checks its SHA-256, so the first `pod install` needs network access.
- iOS: `ZohoSalesIQ.present()` without a screen opens the SDK the way a tap on the chat button does, and follows `showHomepage`.
- iOS: when the plugin handles push notifications, it passes taps and the **Reply**, **Accept**, and **Decline** actions to `handlePushNotificationAction`, which opens the chat. Notifications that arrive while the app is open also play their sound and update the badge.
- iOS: when an operator reopens a closed or missed chat, it becomes active again in the visitor's app. `knowledgeBase.isEnabled` returns `false` after `setVisibility` hides a resource type, and `getCategories` fails when the Knowledge Base is turned off.
- Android: the chat button follows the **Avail floating chat button for your app** setting in the SalesIQ console. To keep showing it, call `ZohoSalesIQ.launcher.show(VisibilityMode.always)`.
- Android: the `chatReopened` event also fires when an operator reopens a chat. To rename the folder for images and videos downloaded from a chat, override the `siq_mobilisten_media_folder_name` string resource.
- A notification payload includes the `department` whenever SalesIQ sends one, even without an ID.

#### 🐞 Fixed

- Futures that never completed: `chat.end`, `sendEvent`, `visitor.performCustomAction`, and `notification.registerPush` on both platforms, `conversation.setDataProvider` and `setCustomFont` on Android, and `enablePushForiOS`, `processNotificationWithInfoForiOS`, `handleNotificationResponseForiOS`, and completing a chat action on iOS.
- Platform-only methods threw a `MissingPluginException` or never completed on the other platform. They now log that they were skipped and complete, except `logger.writeLogForiOS`, which fails with the code `-1007` on Android.
- Android:
  - `getChatsWithFilter()` with `SIQChatStatus.triggered` or `proactive` failed with the code `604`. It now returns those chats.
  - Chat events crashed in Dart, because the last message time arrived as a string.
  - The rating and feedback events are now `chatRatingReceived` and `chatFeedbackReceived`, so they match the `SIQEvent` constants.
  - A message that failed to send had a `null` status. It is now `Status.failed`.
  - `getPayload` returned `null` for call notifications. It now returns a `SalesIQNotificationPayloadCallDetails`.
  - `updateConfiguration` crashed the app on a value of the wrong type. It now logs the error and skips the setting.
- iOS:
  - Events now reach Dart on the main thread.
  - `SIQSendEvent.completeChatAction` ignored the success flag when there was no message, and two runs of an action at the same time replaced each other's result.
  - The conversation data provider made the SDK wait for its timeout for a kind of field that your app does not provide.
  - `launcher.setMinimumPressDuration` read milliseconds as seconds, so the visitor had to press the launcher much longer before they could drag it.
  - The plugin marked every notification as handled, so other push plugins, such as `firebase_messaging`, missed your app's own notifications.
  - From iOS SDK 11.2.1: a freeze of the calendar card on iOS 27, and a picker sheet that showed black in dark mode.

#### 🗑️ Deprecated

- `ZohoSalesIQ.handleNotificationResponseForiOS`, which now does the same as `processNotificationWithInfoForiOS`. To open the chat from a tap, use `notification.handlePushNotificationAction`.
- `SIQEvent.chatQueuePositionChange`. Use `SIQEvent.chatQueuePositionChanged`. The old constant has the new value.

#### 📦 Native SDKs and requirements

- Android SDK 9.1.0 (core 0.1.7, Calls 0.1.6), from 9.0.2. iOS SDK [11.2.1](https://github.com/zoho/SalesIQ-Mobilisten-iOS-SP/releases/tag/11.2.1), from 11.0.4 with CocoaPods and 11.0.3 with Swift Package Manager.
- Minimum Android API level 23 (Android 6.0), from 21, and minimum iOS 15.0, from 13.0. The native SDKs already needed both.
- `salesiq_mobilisten_core` `^1.0.0`.

### 7.0.0-beta.3 - 16 Oct 2026

- Updated Mobilisten SDK for Android to version 9.0.2 (core 0.1.5, Calls 0.1.4): a rebuilt image viewer, a steadier connection banner, automatic reconnection when a visitor taps an action, message times in the device's time, and fixes for crashes with very large images, multi-finger touches in the image viewer, and some formatted messages, for bot trigger messages that disappeared, for a rare second conversation, and for a rare freeze after a missed chat.
- Added the Android-only `SIQConfiguration.ConnectionUIDelayDuration` key for `ZohoSalesIQ.updateConfiguration`, which sets how long the chat waits, in milliseconds, before it shows the connection banner. The default is 3000.
- Removed the JCenter repository from the Android build files of the plugins. They now use Google's Maven repository and Maven Central, so they no longer block Gradle 9.
- Updated the `salesiq_mobilisten_core` dependency to `^1.0.0-beta.2`.

### 7.0.0-beta.2 - 08 Sep 2026

- Updated salesiq_mobilisten_core module to the version ^1.0.0-beta.1.

### 7.0.0-beta.1 - 02 Sep 2026

- Major API-sync release aligning the Flutter wrapper with the latest native SalesIQ SDKs (Android 9.0.0-beta06.1 / iOS 11.0.3).
- Added Swift Package Manager support on iOS; the plugin can now be consumed via SPM or CocoaPods.
- Added iOS UIScene (SceneDelegate) lifecycle support; notification-launch handling now also works in scene-based apps. Legacy AppDelegate-only apps keep working unchanged.
- Raised the minimum requirements to Flutter 3.38.0 and Dart 3.10.
- Reworked the public API into namespaced modules on `ZohoSalesIQ`: `chat`, `chatActions`, `conversation`, `helpCenter`, `homepage`, `knowledgeBase`, `launcher`, `notification`, `tracking`, and `visitor`.
- Added `ChatActions`, `HelpCenter`, and `Homepage` modules.
- Added the Knowledge Base `Resource` model with `ResourceType.articles`. (The FAQ resource type is prepared in the API but disabled until iOS support lands.)
- Custom launcher now supports four icons (chat, call, create, close) via `LauncherProperties`.
- `present()` now returns `Future<void>` (previously `Future<bool>`).
- Renamed the start-flow config flag `DontNeedHomePageInStartFlow` to `EnableHomePageBackStackForChatInitiation` (inverted semantics).
- Deprecated `ZohoSalesIQ.init(appKey, accessKey)`; use `ZohoSalesIQ.initialize(SalesIQConfiguration)` instead.
- Removed the attribute-based `startConversation` / `startConversationWithTrigger` (SalesIQConversation-returning) chat-start APIs until iOS supports conversation attributes; use `chat.start` / `chat.startWithTrigger` meanwhile.
- Removed `setNotificationIconForAndroid`; set the notification icon via the `siq_notification_small_icon` Android resource attribute.
- Removed `userId` / `auth` from `SalesIQConfiguration` (the authentication flow is being reworked separately).
- Retired the legacy FAQ API layer (article events + `ZohoSalesIQ.FAQ` methods); use the Knowledge Base module (`knowledgeBase.getResources` / `knowledgeBase.eventChannel`) instead.
- Removed `Tracking.performCustomAction` (use `Visitor.performCustomAction`) and the `mediaCapture` chat component.
- Async APIs now return `Future`. The deprecated `ZohoSalesIQ.performCustomAction` is fire-and-forget (`void`); the recommended `visitor.performCustomAction` returns `Future<void>`.
- See the Migration Guide for the full list of breaking changes.


### 6.6.12 - 16 Oct 2026

- Added Swift Package Manager support on iOS. The plugin can now be added with Swift Package Manager or CocoaPods. If you use CocoaPods and upgrade an existing app, run `flutter clean` once, because the headers of the previous layout conflict with the new Swift module.
- Updated Mobilisten SDK for Android to version [8.3.11](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.3.11) and for iOS to version [10.4.9](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.4.9).
- The Android build now uses Maven Central instead of JCenter, for Gradle 9 support.

### 6.6.11 - 28 Jul 2026

- Updated Mobilisten SDK for Android
  to
  version [8.3.10](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.3.10)

### 6.6.10 - 01 Jul 2026

- Updated Mobilisten SDK for iOS
  to version [10.4.8](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.4.8)
- Updated Mobilisten SDK for Android
  to version [8.3.9](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.3.9)
- Miscellaneous bug fixes and performance improvements.

### 6.6.9 - 15 Jun 2026

- Updated Mobilisten SDK for Android
  to version [8.3.8](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.3.8)
  and iOS to version [10.4.6](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.4.6)
- Miscellaneous bug fixes and performance improvements.

### 6.6.8 - 13 May 2026

- Updated Mobilisten SDK for Android
  to version [8.3.7](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.3.7)

### 6.6.7 - 12 May 2026

- Updated Mobilisten SDK for iOS to
  version [10.4.4](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.4.4) and Android
  to version [8.3.6](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.3.6)
- Miscellaneous bug fixes and performance improvements.
 

### 6.6.6 - 24 Apr 2026

- Miscellaneous bug fixes and performance improvements.
 

### 6.6.5 - 02 Apr 2026

- Updated Mobilisten SDK for Android
  to version [8.3.4](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.3.4)
- Miscellaneous bug fixes and performance improvements.

### 6.6.4 - 26 Mar 2026

- Updated Mobilisten SDK for iOS to
  version [10.4.3](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.4.3) and Android
  to version [8.3.3](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.3.3)
- Miscellaneous bug fixes and performance improvements.

### 6.6.3 - 16 Mar 2026

- Updated Mobilisten SDK for iOS
  to version [10.4.2](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.4.2)
- Miscellaneous bug fixes and performance improvements.

### 6.6.2 - 09 Mar 2026

- Updated Mobilisten SDK for Android
  to version [8.3.2](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.3.2)
- Miscellaneous bug fixes and performance improvements.

### 6.6.1 - 17 Feb 2026

- Updated Mobilisten SDK for iOS to
  version [10.4.1](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.4.1) and Android
  to version [8.3.1](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.3.1)
- Miscellaneous bug fixes and performance improvements.

### 6.6.0 - 24 Nov 2025

- Updated Mobilisten SDK for iOS to
  version [10.2.1](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.2.1) and Android
  to version [8.3.0](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.3.0)
- Miscellaneous bug fixes and performance improvements.

### 6.5.4 - 17 Oct 2025

- Updated Mobilisten SDK for iOS to version [10.1.6](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.1.6)
- Miscellaneous bug fixes and performance improvements.

### 6.5.3 - 02 Oct 2025

- Miscellaneous bug fixes and performance improvements.

### 6.5.2 - 01 Oct 2025

- Added new setAndroidUriScheme() API to set the custom URI scheme for Android.
- Updated Mobilisten SDK for Android to
  version [8.2.5](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.2.5) and
  iOS to version [10.1.4](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.1.4)
- Miscellaneous bug fixes and performance improvements.

### 6.5.1 - 28 Aug 2025

- Update pubspec.yaml and README.md files

### 6.5.0 - 28 Aug 2025

- Updated Mobilisten SDK for Android to
  version [8.2.3](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.2.3) and
  iOS to version [10.1.0](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/10.1.0).
- Supported the new calls feature in the Mobilisten SDK for iOS and Android.
- Miscellaneous bug fixes and performance improvements.

### 6.4.3 - 02 Jul 2025

- Code formatting improvements for better readability and consistency.
- No functional changes.

### 6.4.2 - 24 Jun 2025

- Updated Mobilisten SDK for Android to
  version [8.2.1](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.2.1)
- Miscellaneous bug fixes and performance improvements.

### 6.4.1 - 16 Jun 2025

- Updated Mobilisten SDK for iOS to version [9.3.1](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v9.3.1) and Android to version [8.2.1-beta01](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.2.1-beta01)
- The ZohoSalesIQ.chat.initiateWithTrigger() and ZohoSalesIQ.chat.start() APIs supports secret fields that can be used with plugs.
- Miscellaneous bug fixes and performance improvements.

### 6.4.0 - 9 May 2025

- Updated Mobilisten SDK for iOS to version [9.3.0](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v9.3.0) and Android to version [8.2.0-beta01](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.2.0-beta01)
- The ZohoSalesIQ.chat.initiateWithTrigger() API allows initiating a bot/intelligent trigger chat.
- Miscellaneous bug fixes and performance improvements.

### 6.3.3 - 19 Feb 2025

- Updated Mobilisten SDK for iOS to version [9.2.3](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v9.2.3) and Android to version [8.0.9](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.0.9)

### 6.3.2 - 24 Jan 2025

- Updated Mobilisten SDK for iOS to version [9.2.2](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v9.2.2) and Android to version [8.0.8](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.0.8)

### 6.3.1 - 23 Sep 2024
- Updated Mobilisten SDK for iOS to version [9.2.0](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v9.2.0) and Android to version [8.0.6](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.0.6)

### 6.3.0 - 23 Sep 2024
- Updated Mobilisten SDK for Android to version [8.0.5](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.0.5)

### 6.2.2 - 27 Aug 2024
- Miscellaneous bug fixes and performance improvements.

### 6.2.1 - 26 Aug 2024
- Updated Mobilisten SDK for Android to version [8.0.4](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.0.4)

### 6.2.0 - 16 Aug 2024
- Updated Mobilisten SDK for iOS to version [9.1.1](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v9.1.1) Android to version [8.0.3](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.0.3)

- The [Chat.start()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-chat-start.html) API helps initiate a chat.
- The [Chat.startWithTrigger()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-chat-start-trigger.html) API allows initiating a chatbot-triggered chat.
- The [Chat.setWaitingTime()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-chat-wait-time.html) API allows customizing the chat's waiting time.
- The [Chat.get()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-chat-get.html) API retrieves chat details for the specified chat ID.
- The [present()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-present.html) API allows displaying the SDK (Conversation or Knowledge Base) as per your requirement.
- The [setThemeForiOS()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-ui-customization.html) API enables customizing the SDK's appearance on iOS.

### 6.1.0 - 14 Jun 2024
- Updated Mobilisten SDK for Android to version [8.0.0](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v8.0.0)

### 6.0.0 - 8 May 2024
- Updated Mobilisten SDK for iOS to version [9.0.1](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v9.0.1) 
  
### 5.1.1 - 30 Apr 2024
- Updated Mobilisten SDK for iOS to version [8.1.3](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v8.1.3)

### 5.1.0 - 29 Apr 2024
- Updated Mobilisten SDK for iOS to
  version [8.1.1](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v8.1.1) and Android to
  version [7.1.1](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v7.1.1)

### 5.0.0 - 04 Jan 2024

- Introduced a new set of APIs for more SDK customizations.
- The [ZohoSalesIQ.Launcher.show()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-launcher-show.html)
API to customize the launcher's visibility (show, hide, or show during an ongoing chat) based on
your preferences. The previously
utilized [showLauncher()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-show-launcher.html)
API has now been deprecated.
- The [ZohoSalesIQ.Launcher.enableDragToDismiss()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-launcher-enable-drag-dismiss.html)
API enables closing the mobilisten launcher by drag and drop.
- Mobilisten now supports ten regional languages, including Tamil, Kannada, Bengali, Hindi,
  Gujarati, Marathi, Telugu, Punjabi, Oriya, and Malayalam.
- The [ZohoSalesIQ.dismissUI()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-dismiss-ui.html)
API allows users to navigate back to your app instantly by dismissing all Mobilisten UI elements.
- Introducing the ability to add custom icons for rating/feedback in
  both [iOS](https://www.zoho.com/salesiq/help/developer-section/ios-mobile-sdk-theme-customization-feedback.html)
  and [Android](https://www.zoho.com/salesiq/help/developer-guides/android-mobile-sdk-theme-customization-chat-feedback-2.0.html).
- The [Chat.showFeedbackAfterSkip()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-chat-show-feedback-after-skip.html)
API to control the flow of rating/feedback after the chat ends.
- Miscellaneous bug fixes and performance improvements.

### 4.0.0 - 24 Nov 2023

- The article sub-categories are supported.
- Introduced a new versions of APIs for
  the [Knowledge base](https://www.zoho.com/salesiq/help/developer-section/flutter-sdk-knowledgebase.html) (
  Deprecated the old FAQ APIs)
- An update in
  the [setTabOrder() API](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-set-tab-order.html),
  the param value "FAQ" is deprecated, and a new value "KnowledgeBase" is introduced.
- Supported managing the author's information visibility and a provision to like/dislike the
  articles for the visitors from
  the [brand settings](https://help.zoho.com/portal/en/kb/salesiq-2-0/for-administrators/setup-brand/articles/personalize#Articles).
- Multi-lingual support for the articles and their categories.
- Miscellaneous bug fixes and performance improvements.

### 3.1.2 - 4 Oct 2023

- Updated Mobilisten SDK for iOS to
  version [6.0.2](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v6.0.2) and Android to
  version [6.0.2](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v6.0.2)

### 3.1.1 - 30 Aug 2023

- Updated Mobilisten SDK for iOS to
  version [6.0.1](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v6.0.1).
- Upgraded `compileSdkVersion` of Android to 33

 ### 3.1.0 - 24 Aug 2023

- Updated Mobilisten SDK for iOS to
  version [6.0.1](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v6.0.1).

### 3.0.0 - 9 Aug 2023

- Updated Mobilisten SDK for iOS to version [6.0.0](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v6.0.0).

### 2.3.0 - 3 Jun 2023

- Updated the Android SDK to
  version [5.1.0](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v5.1.0) and
  iOS SDK version to [5.4.0](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v5.4.0).
- The ZohoSalesIQ.setCustomAction() API now includes the 'shouldOpenChatWindow' parameter, allowing
  you to open the chat window when there is a trigger.
- Miscellaneous bug fixes and performance improvements.

### 2.2.0 - 5 May 2023

- Experience the brand new version of Android SDK [5.0.0](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v5.0.0).
- Addressed the GitHub issues - [#30](https://github.com/zoho/salesiq-mobilisten-flutter/issues/30)
  , [#31](https://github.com/zoho/salesiq-mobilisten-flutter/issues/31)
  , [#32](https://github.com/zoho/salesiq-mobilisten-flutter/issues/32).
- lastMessage, lastMessageSender and lastMessageTime
  in [getChats()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-chat-getchats.html)
  and [getChatsWithFilter()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-getChatsWithFilter.html)
  APIs is deprecated. Use recentMessage instead.

### 2.1.2 - 13 Apr 2023

- Updated Mobilisten SDK for iOS to
  version [5.3.2](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v5.3.2).

### 2.1.1 - 29 Mar 2023

- Updated Mobilisten SDK for iOS to
  version [5.3.1](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v5.3.1).

### 2.1.0 - 13 Mar 2023

- Updated Mobilisten SDK for iOS to
  version [5.3.0](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v5.3.0) and Android to
  version [4.4.0](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v4.4.0).
- Added support for Georgian [ka], Armenian [hy], and Persian [fa] languages. You can change to
  these languages using
  the [.setLanguage()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-chat-setlanguage.html)
  API.
- Addressed the GitHub issue - [#28](https://github.com/zoho/salesiq-mobilisten-flutter/issues/28).

### 2.0.0 - 03 Jan 2023

- Experience the brand new version of iOS
  SDK [5.0.0](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v5.0.0) and improved
  Android
  SDK [4.3.3](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v4.3.3).
- Get debug logs for your application from app users instantly with a click using
  new [Logger APIs](https://www.zoho.com/salesiq/help/developer-section/flutter-sdk-logger-set-enabled.html).
- Added support to change the order of tabs in SalesIQ SDK inside your mobile app
  using [setTabOrder()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-set-tab-order.html).
- A new
  method, [shouldOpenURL()](https://www.zoho.com/salesiq/help/developer-guides/flutter-should-open-url.html)
  introduced to customize URL redirection.
- Implemented [setNotificationIconForAndroid()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-notification-android.html)
API.
- Implemented [sendEvent()](https://www.zoho.com/salesiq/help/developer-guides/flutter-send-event.html)
API and deprecated
the [completeChatAction()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-chat-actions-completeChatAction.html)
and [completeChatActionWithMessage()](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-chat-actions-completeChatActionWithMessage.html)
APIs.

- Implemented [launcherProperties](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-launcher-button-customization.html)
for Android to customize the SalesIQ launcher.

- Implemented the EVENT_HANDLE_URL event
  in [event listener](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-event-handler-chatEventChannel.html),
  refer [sendEvent()](https://www.zoho.com/salesiq/help/developer-guides/flutter-send-event.html)
  API for more details.
- Other miscellaneous bug fixes.

### 1.0.4 - 30 Aug 2022

- Updated Mobilisten SDK for Android to version
  4.2.9. [Learn More about the update](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v4.2.9).

### 1.0.3 - 10 Aug 2022

- Updated Mobilisten SDK for Android to version
  4.2.8. [Learn More about the update](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/v4.2.8).
- Updated Mobilisten SDK for iOS to version
  4.2.8. [Learn More about the update](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v4.2.8).

### 1.0.2 - 21 Feb 2022

- Updated Mobilisten SDK for Android to version
  4.2.3. [Learn More about the update](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/4.2.3).
- Updated Mobilisten SDK for iOS to version
  4.2.6. [Learn More about the update](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v4.2.6).
- Added .chatUnreadCount API to fetch the current unread count of the
  chats. [Learn More](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-chat-unread-count.html).
- Added chatUnreadCountChanged event in chatEventChannel to track the change in the
  unreadCount. [Learn More](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-event-handler-chatEventChannel.html).

### 1.0.1 - 08 Dec 2021

- Updated Mobilisten SDK for iOS to version
  4.2.3. [Learn More about the update](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v4.2.3).
- Updated Mobilisten SDK for Android to version
  4.2.1. [Learn More about the update](https://github.com/zoho/salesiq-mobilisten-android-sample/releases/tag/4.2.1).

### 1.0.0 - 30 Sep 2021

- Initial release of the plugin for the iOS and Android platforms.
