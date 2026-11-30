# Platform setup

Use Flutter stable 3.47.9 (Dart 3.13.7). Run `flutter doctor -v` and `flutter pub get --enforce-lockfile`. Keep signing credentials outside the repository.

## Android

The development machine uses Java 17.0.11 for Flutter, Android SDK platform 37.0, build tools 36.1.0, Gradle 9.3.1 and Android Gradle Plugin 9.1.0. The Kotlin Compose plugin is 2.4.0. Install the SDK packages requested by Gradle and accept the Android SDK licenses. Run `flutter run -d <device-id>`.

Long-press the launcher, open Widgets, select Reclaim Today and place it on the home screen. Tap it to open Reclaim. This static feasibility widget carries no user data. [Android Glance documentation](https://developer.android.com/develop/ui/compose/glance/create-app-widget)

## iOS

On macOS with Xcode, run `flutter build ios --simulator --debug` and open ios/Runner.xcworkspace. Choose an owned Runner identifier and development team for a physical device.

The M0 iOS widget spike needs a Mac. In Xcode add a Widget Extension named ReclaimWidgets, embed it in Runner and use iOS 16 as its deployment target. Use a SwiftUI StaticConfiguration with kind ReclaimTodayWidget and a neutral Open Reclaim entry. Enable App Groups on both targets and register the same group.<owned-bundle-id>.shared with the developer team. Verify extension embedding, provisioning, picker placement and opening Runner on device before reporting support. M2 adds the read-only snapshot, timeline and routes. [WidgetKit](https://developer.apple.com/documentation/widgetkit/)

Family Controls remains gated until a team chooses to distribute the feature, requests Apple's distribution entitlement and verifies the signed extensions on hardware. [Apple entitlement process](https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement)
