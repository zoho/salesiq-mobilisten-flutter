## Mobilisten Calls Plugin Changelog

### 1.0.0 - 22 Dec 2026

The first stable release of 1.0.0, for `salesiq_mobilisten` 7.0.0. The changes below are relative to 1.0.0-beta.2.

#### ⚠️ Breaking changes

- `ZohoSalesIQCalls.currentState` now returns `Future<SalesIQCallState>` instead of `Future<SalesIQCallState?>`, because the native SDKs always return a state. When no call is active, the status is `SalesIQCallStatus.none`. Code that uses `?.` on the state still compiles.
- iOS: the `time` of a conversation's last message is now in milliseconds since the epoch. It was in seconds before.
- iOS: a rejected call now has the media status `MediaStatus.rejected` instead of `missed`. Android has no rejected status.

#### 🔧 Changed

- The plugin now depends on `salesiq_mobilisten` (`^7.0.0`), so `flutter pub get` adds it with this plugin. With CocoaPods on iOS, the calls frameworks use the Mobilisten frameworks that `salesiq_mobilisten` adds to your app.
- iOS: the plugin no longer installs MobilistenCalls from CocoaPods, because the CocoaPods trunk is read-only. With Swift Package Manager, it uses `SalesIQ-Mobilisten-iOS-SP` 11.2.1. With CocoaPods, `pod install` downloads the MobilistenCalls frameworks of the same release from GitHub and checks their SHA-256. The first `pod install` needs network access.
- Android: the Calls SDK now adds the permissions that every call needs to your app's manifest. `USE_FULL_SCREEN_INTENT` and `SYSTEM_ALERT_WINDOW` stay optional, because Google Play restricts them.

#### 🐞 Fixed

- iOS: the media `initiatedBy` of a conversation held the party that ended the call.
- iOS: call events now reach Dart on the main thread, as Flutter requires.
- iOS: `setAndroidReplyMessages` and `getStatusBarView` threw a `MissingPluginException`. They now log that they were skipped. `getStatusBarView` returns `{success: false, message: ...}`, the same map that it returns when the call view mode is not banner.

#### 📦 Native SDKs and requirements

- Android Calls SDK 0.1.6, from 0.1.4.
- iOS: MobilistenCalls from the [SalesIQ-Mobilisten-iOS-SP 11.2.1](https://github.com/zoho/SalesIQ-Mobilisten-iOS-SP/releases/tag/11.2.1) release, from MobilistenCalls 1.3.4 with CocoaPods and `SalesIQ-Mobilisten-iOS-SP` 11.0.3 with Swift Package Manager.
- Minimum Android version: API level 23 (Android 6.0), from 21.
- Minimum iOS version: 15.0, from 13.0.
- `salesiq_mobilisten` `^7.0.0` and `salesiq_mobilisten_core` `^1.0.0`.

### 1.0.0-beta.2 - 16 Oct 2026

- Updated Mobilisten Calls for Android to version 0.1.4, to match the Android Mobilisten 9.0.2 release.
- Removed the JCenter repository from the Android build file. It now uses Google's Maven repository and Maven Central.
- Raised the Android `compileSdk` to 35.
- Updated the `salesiq_mobilisten_core` dependency to `^1.0.0-beta.2`.

### 1.0.0-beta.1 - 02 Sep 2026

- Major version bump aligning the calls package with the 7.0.0-beta.1 Mobilisten release.
- Added Swift Package Manager support on iOS; the plugin can now be consumed via SPM or CocoaPods.
- Added iOS UIScene (SceneDelegate) lifecycle support. Legacy AppDelegate-only apps keep working unchanged.
- Raised the minimum requirements to Flutter 3.38.0 and Dart 3.10.
- Added VoIP support: `enableVoIP`, `handleVOIPNotificationAction`, and the `APNSMode` enum.
- Added `SalesIQCallViewMode` (banner / floating) and call view-mode controls.
- Conversation serialization now delegates to the shared core `getConversationMap`.


### 0.0.13 - 16 Oct 2026

- Added Swift Package Manager support on iOS. The plugin can now be added with Swift Package Manager or CocoaPods. If you use CocoaPods and upgrade an existing app, run `flutter clean` once, because the headers of the previous layout conflict with the new Swift module.
- Updated MobilistenCalls for iOS to version 1.2.8.
- The Android build now uses Maven Central instead of JCenter, for Gradle 9 support.

### 0.0.12 - 28 Jul 2026

- Updated the README.md file

### 0.0.11 - 12 Jul 2026

- Updated Mobilisten Native SDK of iOS to
  version [10.4.7](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.4.7)

### 0.0.10 - 15 Jun 2026

- Updated Mobilisten Native SDK of iOS to
  version [10.4.6](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.4.6)

- Updated MobilistenCalls Native SDK to
  version [1.2.4](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/Calls-1.2.4)

### 0.0.9 - 12 May 2026

- Updated Mobilisten Native SDK of iOS to
  version [10.4.4](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.4.4)

### 0.0.8 - 26 Mar 2026

- Updated Mobilisten Native SDK of iOS to
  version [10.4.3](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.4.3)

### 0.0.7 - 16 Mar 2026

- Updated Mobilisten Calls SDK in iOS to version 1.2.1.

### 0.0.6 - 17 Feb 2026

- Updated Mobilisten Calls SDK in Android to version 0.0.4.

### 0.0.5 - 24 Nov 2025

- Updated Mobilisten Calls SDK for Android to version 0.0.3 and iOS to 1.1.1.

### 0.0.4 - 18 Oct 2025

- Updated Mobilisten Calls SDK in iOS to version 1.1.0 and Native SDK to
  version [10.1.6](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.1.6)

### 0.0.3 - 01 Oct 2025

- Updated Mobilisten Native SDK of iOS to
  version [10.1.4](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/v10.1.4).

### 0.0.2 - 28 Aug 2025

- Fixed the build error with MobilistenCallsPlugin

### 0.0.1 - 28 Aug 2025

- Updated Mobilisten Calls SDK for Android to version 0.0.2 and iOS to
  version [1.0.1](https://github.com/zoho/SalesIQ-Mobilisten-iOS/releases/tag/Calls-1.0.1).
- Initial release of the plugin for the Android and iOS platforms.
