# Field Notes

Field Notes is an offline-first Flutter app for field agents to record shop visits. Agents can review today's visits, add an outcome and note, and optionally attach a photo. Visits are stored on the device first and queued for Firestore sync when internet is available.

## Demo and APK

- [Watch the app demonstration](https://drive.google.com/file/d/1qXZK1_Wit2inKiX8xyfgbJvLhb7Gizoe/view?usp=sharing)
- [Download the Android APK](https://drive.google.com/drive/folders/1ixC_1RJQr-0n31KxmwKqzPKJcJMpT4iW?usp=sharing)

## Features

- Log a shop name, visit outcome, and optional note.
- Capture a new shop-front photo or select one from the device.
- Keep visits and photos on the device with Floor and SQLite, including across app restarts.
- Show each visit's sync status and retry queued visits when internet is available.
- Sync visit details and compressed, base64-encoded photos to the Firestore `visits` collection. Firebase Storage is not used.
- Tap a visit to view its details and photo.

## Run locally

### Requirements

- Flutter SDK with Dart 3.3 or later.
- Android Studio and an Android emulator/device for Android, or Xcode and an iOS simulator/device for iOS.

From the project root, install packages and launch the app:

```bash
flutter pub get
flutter run
```

To build an Android APK:

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Firebase setup

Android Firebase configuration is in `android/app/google-services.json`. It must belong to a Firebase Android app with application ID `com.example.field_notes`. Enable Cloud Firestore in that Firebase project and configure Firestore security rules for the app before using cloud sync. The app still saves visits locally if Firebase cannot initialize, but cloud sync will be unavailable.

For iOS, add the Firebase-generated `GoogleService-Info.plist` to `ios/Runner/` and register the iOS bundle ID in the same Firebase project before running on an iOS device. Local visit storage works independently of Firebase.

## Structure

The app follows Clean Architecture with presentation, domain, and data layers:

- `lib/presentation/` — Flutter screens and Cubit state management.
- `lib/domain/` — visit entities, repositories, and use cases.
- `lib/data/` — Floor database, repository implementation, connectivity checks, and Firestore sync.

## What I'd do next

1. Add Firebase Authentication and user-scoped Firestore rules so visits are associated with the correct field agent.
2. Add automated coverage for local persistence, app restart recovery, offline-to-online retries, and photo handling.
3. Add a signed release build pipeline and validate the Android and iOS builds on physical devices.
4. Add sync diagnostics and a visit history screen for dates beyond today.
