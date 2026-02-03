# Sales Bets - Fixes and Architecture Documentation

## Project Overview

**Sales Bets** is a Flutter cross-platform app (iOS, Android, Web) - "FanDuel for business challenges" where users bet on teams achieving sales milestones with a **no-loss mechanic**.

**Core Mechanic:**
- Start with 1,000 credits
- Bet 1-500 credits per event
- **WIN:** 2x payout (bet 250 → get 500)
- **LOSE:** Original amount refunded (bet 250 → get 250 back = no loss)

## Technology Stack

| Category | Technology |
|----------|------------|
| Framework | Flutter 3.38+ (Dart 3.10+) |
| State Management | Riverpod 3.x |
| Navigation | GoRouter 17.x |
| Backend | Firebase (Auth, Firestore, FCM) |
| Models | Freezed 3.x |

## Issues Found and Fixed

### 1. Router Used Placeholder Screens
**File:** `lib/core/router/app_router.dart`
- Connected 22 real screens
- Created SplashScreen

### 2. Hardcoded Mock Data
**Files:** `place_bet_screen.dart`, `bet_confirmation_screen.dart`, `my_bets_screen.dart`
- Replaced `_mockBalance` with `walletBalanceProvider`
- Replaced `_mockUserId` with `currentUserIdProvider`

### 3. Duplicate Provider
**File:** `lib/features/teams/presentation/providers/follow_provider.dart`
- Removed duplicate `currentUserIdProvider`
- Added import from `auth_provider.dart`

### 4. Google Sign-In Crash
**File:** `lib/core/services/firebase_service.dart`
- Made Google Sign-In init optional

### 5. Missing Import
**File:** `lib/features/streaming/presentation/screens/stream_viewer_screen.dart`
- Added `auth_provider.dart` import

## Files Modified

| File | Change |
|------|--------|
| `lib/core/router/app_router.dart` | Connected screens, SplashScreen |
| `lib/core/services/firebase_service.dart` | Optional Google Sign-In |
| `lib/features/teams/.../follow_provider.dart` | Removed duplicate provider |
| `lib/features/betting/.../place_bet_screen.dart` | Real balance provider |
| `lib/features/betting/.../bet_confirmation_screen.dart` | Real providers |
| `lib/features/betting/.../my_bets_screen.dart` | Real userId provider |
| `lib/features/streaming/.../stream_viewer_screen.dart` | Auth import |

## Running the App

```bash
cd C:\Claude\projects\salesbets
flutter pub get
flutter run -d chrome
```

## Firebase Config

Project: `sales-bets-83844`
- Email/Password: Enabled
- Google: Enabled
