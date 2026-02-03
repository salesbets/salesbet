# Firebase Setup Guide

Step-by-step guide to configure Firebase for Sales Bets.

## 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click **Add project**
3. Name it `sales-bets` (or your preferred name)
4. Enable Google Analytics (optional but recommended)
5. Click **Create project**

## 2. Enable Authentication

1. In Firebase Console → **Authentication** → **Sign-in method**
2. Enable **Email/Password**
   - Toggle "Enable" → Save
3. Enable **Google**
   - Toggle "Enable"
   - Set project support email
   - Save

## 3. Create Firestore Database

1. Firebase Console → **Firestore Database** → **Create database**
2. Choose **Start in production mode**
3. Select your preferred region (e.g., `us-central1`)
4. Click **Enable**

### Deploy Security Rules

After creating the database, go to **Rules** tab and paste the contents of `firebase/firestore.rules` from this project, then click **Publish**.

## 4. Enable Firebase Storage

1. Firebase Console → **Storage** → **Get started**
2. Choose **Start in production mode**
3. Select the same region as Firestore
4. After creation, go to **Rules** tab and paste the contents of `firebase/storage.rules`

## 5. Enable Cloud Messaging (FCM)

1. Firebase Console → **Cloud Messaging**
2. FCM is enabled by default for new projects
3. For **Web**: Generate a VAPID key:
   - Go to Project Settings → Cloud Messaging → Web Push certificates
   - Click **Generate key pair**
   - Save the key — you'll need it in the app

## 6. Configure Flutter Platforms

### Install FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
```

### Run Configuration

```bash
flutterfire configure --project=YOUR_PROJECT_ID
```

This generates `lib/firebase_options.dart` with all platform configs.

### Google Sign-In v7 Setup

Google Sign-In v7 uses an event-driven API. After `flutterfire configure`:

1. **Initialize at app startup**: In `main.dart`, after `Firebase.initializeApp()`, add:
   ```dart
   await GoogleSignIn.instance.initialize();
   ```

2. **Android**: No additional setup beyond SHA-1 fingerprint (see below).

3. **iOS**: Add the reversed client ID URL scheme from `GoogleService-Info.plist` to `Info.plist`.

4. **Web**: Google Sign-In v7 handles web configuration through `firebase_options.dart`. Ensure your OAuth client ID is set in the Google Cloud Console.

**Note**: The v7 API uses `GoogleSignIn.instance.authenticate()` instead of the old `GoogleSignIn().signIn()`. The auth flow is event-driven and returns a `GoogleSignInAccount` with `.authentication.idToken` for Firebase credential creation.

### Android-Specific Setup

1. The `google-services.json` is auto-downloaded by `flutterfire configure`
2. For **Google Sign-In**, add your SHA-1 fingerprint:
   ```bash
   # Debug key
   cd android && ./gradlew signingReport
   ```
3. Copy the SHA-1 fingerprint
4. Firebase Console → Project Settings → Your apps → Android → Add fingerprint

### iOS-Specific Setup

1. The `GoogleService-Info.plist` is auto-configured by `flutterfire configure`
2. For **Google Sign-In**, add the reversed client ID as a URL scheme:
   - Open `ios/Runner/Info.plist`
   - Under `CFBundleURLTypes`, add the `REVERSED_CLIENT_ID` from `GoogleService-Info.plist`

### Web-Specific Setup

1. Configuration is embedded in `firebase_options.dart`
2. Ensure `web/index.html` includes the Firebase scripts (already configured by `flutterfire configure`)

## 7. Seed Demo Data

After Firebase is configured and the app compiles:

```bash
dart run scripts/seed_data.dart
```

This populates Firestore with:
- 8 teams
- 24 athletes (3 per team)
- 12 events (mix of upcoming, live, completed)
- 4 streams with sample video URLs
- 8 achievement definitions

## 8. Environment Variables

No `.env` file is needed — all Firebase config is in `firebase_options.dart` (auto-generated, gitignored).

If you need to customize:
- VAPID key for FCM web push: set in `lib/core/services/notification_service.dart`

## 9. Firebase Project Structure

```
Firebase Console
├── Authentication
│   ├── Email/Password (enabled)
│   └── Google (enabled)
├── Firestore Database
│   ├── users/
│   ├── wallets/
│   ├── teams/
│   ├── athletes/
│   ├── events/
│   ├── bets/
│   ├── streams/
│   └── achievements/
├── Storage
│   └── users/{uid}/avatar/
└── Cloud Messaging
    └── Push notifications
```

## Troubleshooting

### "Firebase not initialized"
Ensure `Firebase.initializeApp()` is called in `main.dart` before `runApp()`.

### Google Sign-In fails on Android
- Verify SHA-1 fingerprint is added in Firebase Console
- Re-download `google-services.json` after adding fingerprint

### Google Sign-In fails on iOS
- Check that reversed client ID URL scheme is in `Info.plist`

### Firestore permission denied
- Check that security rules are deployed from `firebase/firestore.rules`
- Verify the user is authenticated before accessing protected collections

### FCM notifications not received
- Android: Check that `google-services.json` is in `android/app/`
- iOS: Ensure push notification capability is enabled in Xcode
- Web: Verify VAPID key is correct
