# MediPet — Setup Guide

## Prerequisites

- Flutter SDK ≥ 3.3.0 installed
- Firebase CLI + flutterfire CLI installed
- Xcode (for iOS) / Android Studio (for Android)

---

## 1. Firebase Setup

1. Create Firebase project at console.firebase.google.com
   - Project name: `medipet`
   - Region: `asia-southeast1` (Singapore)

2. Enable **Anonymous Auth**:
   - Firebase Console → Authentication → Sign-in method → Anonymous → Enable

3. Register platform apps:
   - iOS: bundle ID `com.example.medipet` → download `GoogleService-Info.plist` → place in `ios/Runner/`
   - Android: package `com.example.medipet` → download `google-services.json` → place in `android/app/`

4. Run flutterfire:
   ```bash
   flutterfire configure --project=medipet
   ```
   This overwrites `lib/firebase_options.dart` with real credentials.

5. Create Firestore composite indexes:
   - `doseLogs`: `userId ASC` + `scheduledAt DESC`
   - `medications`: `userId ASC` + `active ASC`

6. Set Firestore security rules (paste into Console → Firestore → Rules):
   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{uid} {
         allow read, write: if request.auth.uid == uid;
       }
       match /medications/{docId} {
         allow read, write: if request.auth.uid == resource.data.userId;
         allow create: if request.auth.uid == request.resource.data.userId;
       }
       match /doseLogs/{docId} {
         allow read, write: if request.auth.uid == resource.data.userId;
         allow create: if request.auth.uid == request.resource.data.userId;
       }
     }
   }
   ```

---

## 2. Rive Animation

Place `pet.riv` in `assets/animations/pet.riv`.

The state machine must match these exact names (see `lib/utils/constants.dart`):
- State machine: `PetStateMachine`
- Number input: `healthLevel`
- Trigger input: `happyTrigger`

Without the file, the app shows an emoji placeholder and works fully.

---

## 3. iOS Configuration

- Open `ios/Runner.xcworkspace` in Xcode
- Enable **Push Notifications** capability (required for local notifications on device)
- Set the correct bundle ID if changed from `com.example.medipet`

---

## 4. Android Configuration

`android/app/src/main/AndroidManifest.xml` already includes:
- `SCHEDULE_EXACT_ALARM`
- `POST_NOTIFICATIONS`
- `RECEIVE_BOOT_COMPLETED`

---

## 5. Run

```bash
cd medipet
flutter pub get
flutter run
```

---

## 6. Run Tests

```bash
flutter test
```
