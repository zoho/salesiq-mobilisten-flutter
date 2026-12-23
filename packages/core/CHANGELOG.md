## Mobilisten Core Plugin Changelog

### 1.0.0 - 23 Dec 2026

The first stable release of 1.0.0, for `salesiq_mobilisten` 7.0.0. These are the changes since 1.0.0-beta.2.

#### ⚠️ Breaking changes

- `SalesIQConversation` is now a sealed class, and `SalesIQChatConversation` and `SalesIQCallConversation` are final.
- `MediaStatus` has a new value, `rejected`, which iOS reports for a rejected call. If a `switch` statement over `MediaStatus` has no `default` case, add the new case.

#### ✨ New

- The models for the trigger data provider of `salesiq_mobilisten`: `SalesIQTrigger` and `SalesIQTriggerSource`. A source is one of `TriggerSourceLandedOnApp`, `TriggerSourceAccessedPage`, `TriggerSourceClickedOnChatWidget`, or `TriggerSourcePerformedCustomAction`.
- `SalesIQTimeoutType`, for `ZohoSalesIQ.setTimeout`.

#### 📦 Native SDK and requirements

- Android core library 0.1.7 (was 0.1.5).
- Minimum Android API level 23 (was 21).
- Dart 3.0 or later (was 2.17), for the sealed classes.

### 1.0.0-beta.2 - 16 Oct 2026

- Updated the Android core library to version 0.1.5, to match the Android Mobilisten 9.0.2 release.
- Removed the JCenter repository from the Android build file. It now uses Google's Maven repository and Maven Central.
- Raised the Android `compileSdk` to 35.

### 1.0.0-beta.1 - 02 Sep 2026

- Major version bump aligning the core package with the 7.0.0-beta.1 Mobilisten release.
- Added the shared conversation model (`SalesIQConversation` with `Chat`/`Call` and `Media`), auth types (`SalesIQAuth`, `SalesIQUser`, `SalesIQGuestUser`), font configuration (`SalesIQFont`, `SalesIQFontType`), and `SalesIQConfiguration` session/theme options.
- Centralised the `SalesIQConversation`-to-map serialization (`getConversationMap`) shared by the mobilisten and calls plugins.


### 0.0.6 - 16 Oct 2026

- Updated the Android core library to version 0.0.5.
- The Android build now uses Maven Central instead of JCenter, for Gradle 9 support.

### 0.0.5 - 03 Sep 2026

- Updated the Android core library to version 0.0.4.

### 0.0.4 - 17 Feb 2026

- Updated Android core library to v0.0.3

### 0.0.3 - 24 Nov 2025

- Updated functions and pubspec.yaml.

### 0.0.2 - 28 Aug 2025

- Updated pubspec.yaml and README.md files.

### 0.0.1 - 28 Aug 2025

- Initial release of the plugin for the Android and iOS platforms.