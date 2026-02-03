# Sales Bets

**FanDuel for Business Challenges** — A Flutter app where users bet on teams achieving business milestones. Win rewards, never lose.

## Quick Start

### Prerequisites
- Flutter SDK 3.38+ ([install](https://docs.flutter.dev/get-started/install))
- Dart SDK 3.10+
- A Firebase project (see [FIREBASE_SETUP.md](FIREBASE_SETUP.md))
- Android Studio / VS Code with Flutter extensions
- Chrome (for web testing)

### Setup

```bash
# 1. Clone the repository
git clone https://github.com/salesbet/salesbet.git
cd salesbet

# 2. Generate platform directories (if not present)
flutter create --platforms=ios,android,web .

# 3. Configure Firebase
# Follow FIREBASE_SETUP.md, then:
flutterfire configure

# 4. Install dependencies
flutter pub get

# 5. Generate code (freezed models, riverpod providers)
dart --old_gen_heap_size=4096 run build_runner build --delete-conflicting-outputs

# 6. Run the app
flutter run -d chrome    # Web
flutter run              # Default device (mobile)
```

### Build

```bash
flutter build web        # Web deployment
flutter build apk        # Android APK
flutter build appbundle   # Android App Bundle (Play Store)
flutter build ios         # iOS (requires macOS)
```

## Features

| Feature | Description |
|---------|------------|
| **No-Loss Betting** | Users start with 1,000 credits. Bet up to 500 per event. Win = 2x payout. Lose = credits returned. |
| **Live Events** | Real-time business challenges with countdown timers and live status updates |
| **Teams & Athletes** | Browse teams, follow favorites, view leaderboards and performance stats |
| **Live Streaming** | Watch event streams with real-time chat overlay |
| **Achievements** | Earn badges and bonus credits for milestones |
| **Wallet** | Track credit balance and full transaction history |
| **Push Notifications** | FCM-powered alerts for live streams, bet results, team updates |
| **Dark/Light Mode** | Toggle between dark and light themes |

## Architecture

Feature-first clean architecture with Riverpod state management. See [ARCHITECTURE.md](ARCHITECTURE.md) for details.

```
lib/
├── core/           # Shared infrastructure (theme, router, widgets, utils)
├── features/       # Feature modules (auth, betting, events, teams, etc.)
│   └── {feature}/
│       ├── data/           # Models, datasources, repository implementations
│       ├── domain/         # Entities, repository interfaces, use cases
│       └── presentation/   # Providers, screens, widgets
└── main.dart
```

## Tech Stack

| Category | Technology |
|----------|-----------|
| Framework | Flutter 3.38+ (iOS, Android, Web) |
| State Management | Riverpod 3.x (Notifier/NotifierProvider) |
| Navigation | go_router with StatefulShellRoute |
| Backend | Firebase (Auth, Firestore, Storage, FCM) |
| Models | Freezed 3.x + json_serializable |
| Video | Chewie (video_player wrapper) |
| Animations | Lottie, Confetti, flutter_animate |
| Charts | fl_chart |

## Project Structure

See [ARCHITECTURE.md](ARCHITECTURE.md) for the complete directory tree and architectural decisions.

## Firebase Collections

| Collection | Purpose |
|-----------|---------|
| `users` | User profiles, preferences, stats |
| `wallets` | Credit balances |
| `wallets/{id}/transactions` | Transaction history |
| `teams` | Team profiles and stats |
| `athletes` | Athlete profiles |
| `events` | Business challenges/events |
| `bets` | User bets |
| `streams` | Live stream metadata |
| `streams/{id}/messages` | Chat messages |
| `achievements` | Achievement definitions |
| `users/{id}/achievements` | Unlocked achievements |
| `users/{id}/notifications` | User notifications |

## Scripts

```bash
# Seed Firestore with demo data
dart run scripts/seed_data.dart

# Generate code after model changes
dart run build_runner build --delete-conflicting-outputs

# Watch mode during development
dart run build_runner watch --delete-conflicting-outputs
```

## License

Proprietary. All rights reserved.
