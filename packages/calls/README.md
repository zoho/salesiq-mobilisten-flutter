[![SupportedLanguages](https://img.shields.io/badge/Platforms-iOS%20%7C%20%20Android-green.svg)](https://flutter.dev/) [![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://mobilisten.io/)

# Zoho SalesIQ Mobilisten Calls Flutter Plugin

## Installation:

Please follow the steps mentioned below to install the Mobilisten Calls plugin in your Flutter
mobile application.

### Requirements

**Android**:
Ensure that your project meets the following requirements:

- Minimum Android Version: Android 6.0 (Marshmallow) (API Level 23)
- Compile SDK Version: 35 (Android 15)
- Permissions: The SDK adds the permissions that every call needs to your app's manifest. Two more are
  optional. Google Play restricts both, so add them only if your app needs them:
  - android.permission.USE_FULL_SCREEN_INTENT (Shows an incoming call over the lock screen.)
  - android.permission.SYSTEM_ALERT_WINDOW (Lets the floating call view stay on the screen over other apps.)

**iOS**: iOS 15 or above is required.

### Installation steps:

1. Add Mobilisten Calls as a dependency. Run the following command, which adds the latest versions to your `pubspec.yaml` file:

```bash
flutter pub add salesiq_mobilisten salesiq_mobilisten_calls
```

Or add them to the `pubspec.yaml` file yourself, as shown below.

```diff
dependencies:
  flutter:
    sdk: flutter
+ salesiq_mobilisten: ^7.0.0
+ salesiq_mobilisten_calls: ^1.0.0
```

2. If you edited the `pubspec.yaml` file yourself, run `flutter pub get` to fetch dependencies for the project.

3. If your app uses CocoaPods, navigate to the `ios` directory and run the `pod install` command. The first run downloads the iOS SDK (about 80 MB), so it needs network access, also in CI. If your app uses Swift Package Manager, skip this step.

4. Add the following permissions in the **Info.plist** file for the iOS Runner project.
   ![Mobilisten iOS Permissions Info.plist](https://www.zohowebstatic.com/sites/default/files/u71249/SDK2/cordova-installation-step2.png)

5. Open the `android` directory in Android Studio or any IDE used for Android development. Open the
   project `build.gradle` or `settings.gradle` file and add the following maven repository.

For Gradle version 6.7 and below

```Gradle
// Add the following to your project's root build.gradle file.

allprojects {
   repositories {
      google()
      mavenCentral()
      // ...
      maven { url 'https://maven.zohodl.com' }
   }
}
```

For Gradle version 6.8 and above

```Gradle
// Add the following to your settings.gradle file.

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
        // Add the Zoho Maven URL here
        maven { url 'https://maven.zohodl.com' }
    }
}
```

<img alt class="screenshot" src="https://www.zohowebstatic.com/sites/default/files/u7370/rn1.png" alt="Mobilisten Android Gradle Sync"/>

Now, click on **Sync Now** or use the **Sync Project with Gradle Files** option under the File menu.

6. Build and run the flutter application on Android and iOS.

## API Documentation

You can find the list of all APIs and their
documentation [here](https://www.zoho.com/salesiq/help/developer-guides/flutter-sdk-installation.html)
under the **API Reference** section.
