# Sales Bets — Project Status & Knowledge Base

## Current State (2026-02-02)

### Build Status
- **Flutter SDK**: 3.38.9 (stable), installed at `C:\Users\apmin\flutter`
- **Dart SDK**: 3.10.8
- **Platform directories**: Generated (android/, ios/, web/)
- **Dependencies**: 216 packages resolved (`flutter pub get` succeeds)
- **Code generation**: build_runner completed (10 .freezed.dart + 10 .g.dart files)
- **flutter analyze**: 0 errors (576 info/warnings — all style hints like prefer_relative_imports)
- **flutter build web**: SUCCESS — builds cleanly to build/web/
- **Firebase configured**: NO — user must run `flutterfire configure` to generate `lib/firebase_options.dart`
- **App runnable**: NO — requires firebase_options.dart to compile main.dart for actual runtime

### Flutter PATH
Flutter is installed at `C:\Users\apmin\flutter\bin` but is NOT in the system PATH permanently. It was added per-session via `export PATH="$PATH:/c/Users/apmin/flutter/bin"`. The user needs to add it permanently to Windows PATH.

---

## Resolved Package Versions (from pubspec.lock)

### Key Packages
| Package | Resolved Version | Code Written For | Migration Applied |
|---------|-----------------|-----------------|-------------------|
| flutter_riverpod | 3.1.0 | 2.5.1 | YES — StateNotifier→Notifier, StateProvider→NotifierProvider, FamilyNotifier removed, valueOrNull→value |
| riverpod | 3.1.0 | 2.x | YES |
| riverpod_annotation | 4.0.0 | 2.3.5 | YES |
| freezed | 3.2.3 | 2.5.7 | YES — added `abstract` to all @freezed classes |
| freezed_annotation | 3.1.0 | 2.4.4 | YES |
| firebase_core | 4.4.0 | 3.4.0 | Minimal changes |
| firebase_auth | 6.1.4 | 5.2.0 | YES — AuthProvider→AppAuthProvider, FirebaseAuthException→AppFirebaseAuthException |
| cloud_firestore | 6.1.2 | 5.4.0 | No API changes needed |
| firebase_storage | 13.0.6 | 12.3.0 | No API changes needed |
| firebase_messaging | 16.1.1 | 15.1.0 | No API changes needed |
| google_sign_in | 7.2.0 | 6.2.1 | YES — complete API rewrite: GoogleSignIn.instance singleton, .authenticate() replaces .signIn(), event-driven model |
| go_router | 17.0.1 | 14.2.0 | No API changes needed |
| share_plus | 12.0.1 | 9.0.0 | No API changes needed |
| chewie | 1.13.0 | 1.8.3 | No API changes needed |
| fl_chart | 1.1.1 | 0.68.0 | May need minor API updates |

### pubspec.yaml
Uses `any` version constraints (not pinned). The pubspec.lock pins exact versions. If re-resolving, versions may change.

---

## Migrations Applied (v2 → v3 package upgrades)

### 1. Freezed v2 → v3
**Change**: All `@freezed` classes must use `abstract class` instead of `class`.
**Files modified** (10 entity files):
- `lib/features/auth/domain/entities/app_user.dart` — UserPreferences, UserStats, AppUser
- `lib/features/betting/domain/entities/bet.dart` — Bet
- `lib/features/events/domain/entities/event.dart` — Event
- `lib/features/events/domain/entities/event_participant.dart` — EventParticipant
- `lib/features/notifications/domain/entities/app_notification.dart` — AppNotification
- `lib/features/streaming/domain/entities/chat_message.dart` — ChatMessage
- `lib/features/streaming/domain/entities/live_stream.dart` — LiveStream
- `lib/features/teams/domain/entities/athlete.dart` — AthleteStats, Athlete
- `lib/features/teams/domain/entities/team.dart` — TeamStats, Team
- `lib/features/wallet/domain/entities/wallet_transaction.dart` — WalletTransaction

### 2. Riverpod v2 → v3
**Changes**:
- `StateNotifier<T>` → `Notifier<T>` (extends Notifier, `build()` replaces constructor)
- `StateNotifierProvider` → `NotifierProvider`
- `StateProvider<T>` → `NotifierProvider` with simple Notifier class
- `FamilyNotifier<T, Arg>` → REMOVED. Use `Notifier<T>` with constructor parameter + `NotifierProvider.family`
- `AsyncValue.valueOrNull` → `AsyncValue.value`
- `ProviderListenable` → removed, use ChangeNotifier directly

**Files modified** (18 provider files):
- `lib/core/theme/theme_provider.dart` — StateNotifier→Notifier
- `lib/core/router/app_router.dart` — valueOrNull→value
- `lib/core/router/auth_guard.dart` — ProviderListenable→ChangeNotifier
- `lib/features/auth/presentation/providers/auth_provider.dart` — valueOrNull→value
- `lib/features/auth/presentation/providers/auth_controller.dart` — StateNotifier→Notifier
- `lib/features/betting/presentation/providers/bet_placement_controller.dart` — StateNotifier→Notifier
- `lib/features/events/presentation/providers/events_filter_provider.dart` — StateNotifier→Notifier
- `lib/features/onboarding/presentation/providers/onboarding_provider.dart` — StateNotifier→Notifier, StateProvider→Notifier
- `lib/features/profile/presentation/providers/profile_provider.dart` — StateNotifier→Notifier
- `lib/features/streaming/presentation/providers/chat_provider.dart` — FamilyNotifier→Notifier with constructor
- `lib/features/streaming/presentation/providers/stream_player_provider.dart` — FamilyNotifier→Notifier with constructor
- `lib/features/teams/presentation/providers/follow_provider.dart` — StateNotifier→Notifier
- `lib/features/teams/presentation/providers/leaderboard_provider.dart` — StateProvider→NotifierProvider
- `lib/features/achievements/presentation/providers/achievements_provider.dart` — StateProvider→NotifierProvider, valueOrNull→value
- `lib/features/home/presentation/providers/home_provider.dart` — valueOrNull→value
- `lib/features/notifications/presentation/screens/notifications_screen.dart` — valueOrNull→value
- `lib/features/notifications/presentation/widgets/notification_badge_icon.dart` — valueOrNull→value
- `lib/features/profile/presentation/screens/profile_screen.dart` — valueOrNull→value
- `lib/features/wallet/presentation/providers/transactions_provider.dart` — StateProvider→NotifierProvider

### 3. Google Sign-In v6 → v7
**Complete API rewrite:**
- No more `GoogleSignIn()` constructor — use `GoogleSignIn.instance` singleton
- No more `.signIn()` — use `.authenticate()` which returns `Future<GoogleSignInAccount>` (throws on cancel)
- `GoogleSignInAccount.authentication` now returns only `.idToken` (no `.accessToken`)
- Must call `GoogleSignIn.instance.initialize()` once at app startup
- `GoogleSignIn.instance.signOut()` still works

**File modified**: `lib/features/auth/data/datasources/auth_remote_datasource.dart`
- Removed GoogleSignIn constructor injection
- Used `GoogleSignIn.instance` singleton
- Changed `.signIn()` to `.authenticate()` with try/catch for cancellation
- Firebase credential now created with `idToken` only

### 4. Name Conflicts Fixed
- `AuthProvider` enum in `app_user.dart` → renamed to `AppAuthProvider` (conflicts with `firebase_auth`'s AuthProvider)
- Custom `FirebaseAuthException` → renamed to `AppFirebaseAuthException` (conflicts with firebase_auth's FirebaseAuthException)
- `auth_repository_impl.dart` updated to use new names

---

## File Inventory

### Total Files
- ~177 Dart source files in lib/
- 10 .freezed.dart generated files
- 10 .g.dart generated files
- 5 documentation files (README, ARCHITECTURE, EXPLANATION, FIREBASE_SETUP, PROJECT-STATUS)
- 2 Firebase rules files (firestore.rules, storage.rules)
- 1 seed data script
- 3 config files (pubspec.yaml, analysis_options.yaml, .gitignore)
- Platform directories (android/, ios/, web/, test/)

### Feature File Counts
| Feature | Dart Files |
|---------|-----------|
| Core (constants, theme, router, extensions, utils, errors, services) | 21 |
| Core Widgets (sb_* library) | 16 |
| Entry Points (main.dart, app.dart) | 2 |
| Auth | 12 |
| Events | 15 |
| Betting | 18 |
| Teams & Athletes | 19 |
| Streaming | 22 |
| Wallet | 11 |
| Profile | 11 |
| Home | 7 |
| Onboarding | 4 |
| Achievements | 10 |
| Notifications | 9 |

### Documentation Files
- `README.md` — Project overview, quick start, feature table
- `ARCHITECTURE.md` — Architecture layers, provider graph, navigation, color palette
- `EXPLANATION.md` — Detailed code architecture, betting flow, state management, Firebase design
- `FIREBASE_SETUP.md` — Step-by-step Firebase configuration guide
- `PROJECT-STATUS.md` — This file (complete project state)
- `firebase/firestore.rules` — Firestore security rules
- `firebase/storage.rules` — Storage security rules
- `scripts/seed_data.dart` — Demo data generator

---

## Remaining Steps (What the User Must Do)

### 1. Add Flutter to System PATH (Required)
Flutter is at `C:\Users\apmin\flutter\bin`. Add to Windows PATH:
- Open Windows Settings → System → About → Advanced system settings → Environment Variables
- Under System variables, find `Path`, click Edit
- Add: `C:\Users\apmin\flutter\bin`
- Restart terminal

### 2. Configure Firebase (Required to run app)
Follow FIREBASE_SETUP.md:
1. Create Firebase project at console.firebase.google.com
2. Enable Email/Password and Google auth
3. Create Firestore database
4. Enable Storage
5. Run: `dart pub global activate flutterfire_cli`
6. Run: `flutterfire configure --project=YOUR_PROJECT_ID`
7. This generates `lib/firebase_options.dart`
8. Deploy security rules from firebase/firestore.rules and firebase/storage.rules

### 3. Initialize Google Sign-In (Required for Google auth)
In `lib/core/services/firebase_service.dart` or `main.dart`, add after Firebase.initializeApp():
```dart
await GoogleSignIn.instance.initialize();
```
This must be called before any Google Sign-In operations.

### 4. Run the App
```bash
flutter run -d chrome       # Web
flutter run -d android      # Android (needs emulator/device)
```

### 5. Seed Demo Data (Optional)
```bash
dart run scripts/seed_data.dart
```
Or manually import JSON data via Firebase Console.

### 6. Push to GitHub (Optional)
```bash
git init
git add .
git commit -m "Initial Sales Bets Flutter app"
git remote add origin https://github.com/salesbet/salesbet.git
git push -u origin main
```

---

## Known Issues & Warnings

1. **576 analyzer info/warnings**: All are style hints (prefer_relative_imports, prefer_const_constructors). These don't affect compilation or runtime. Can be silenced in analysis_options.yaml if desired.

2. **build_runner memory**: Requires `dart --old_gen_heap_size=4096 run build_runner build` on this machine due to the large number of files. Default heap size causes OOM crash.

3. **pubspec.yaml uses `any` constraints**: This was done to resolve version conflicts between old pinned versions. For production, pin to resolved versions from pubspec.lock.

4. **GoogleSignIn.instance.initialize()**: Must be called at app startup before any Google auth. This call is NOT yet added to main.dart — user needs to add it after generating firebase_options.dart.

5. **fl_chart 1.1.1**: Major version jump from 0.68.0 — some chart APIs may have changed. The team_stats_chart.dart widget may need updates if charts render incorrectly.

6. **Seed data script**: Uses direct Firestore admin writes. May need adjustment depending on Firebase project configuration.

---

## Design Decisions Summary

| Decision | Choice | Why |
|----------|--------|-----|
| Architecture | Feature-first Clean Architecture | Independent, testable feature modules |
| State Management | Riverpod 3.x (Notifier/NotifierProvider) | Compile-safe, Firebase stream integration |
| Navigation | GoRouter 17.x with StatefulShellRoute | Tab state preservation, auth guards |
| Models | Freezed 3.x (abstract classes) | Immutable, value equality, JSON codegen |
| Video | Chewie (video_player wrapper) | Material UI controls, maintained |
| Theme | Dark with vibrant accents | Matches betting platform energy |
| No-Loss | Refund on loss via Firestore transaction | Core business differentiator |
| Auth | Firebase Auth + Google Sign-In v7 | Event-driven, singleton pattern |
| Credits | 1000 initial, 2x payout, max 500/bet | Simple, engagement-focused |

---

## Commands Reference

```bash
# Add Flutter to PATH (per-session)
export PATH="$PATH:/c/Users/apmin/flutter/bin"

# Install dependencies
flutter pub get

# Generate freezed/json code (needs extra memory)
dart --old_gen_heap_size=4096 run build_runner build --delete-conflicting-outputs

# Analyze (should show 0 errors)
flutter analyze

# Build for web
flutter build web

# Run on Chrome
flutter run -d chrome

# Run on Android
flutter run -d android

# Check Flutter installation
flutter doctor
```
