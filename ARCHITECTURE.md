# Architecture Documentation

## Overview

Sales Bets follows a **feature-first clean architecture** pattern with Riverpod for state management and GoRouter for navigation. Each feature module is self-contained with its own data, domain, and presentation layers.

## Architectural Layers

```
┌─────────────────────────────────────────┐
│           PRESENTATION LAYER            │
│  Screens, Widgets, Riverpod Providers   │
├─────────────────────────────────────────┤
│             DOMAIN LAYER                │
│    Entities, Repository Interfaces,     │
│              Use Cases                  │
├─────────────────────────────────────────┤
│              DATA LAYER                 │
│   Models, Datasources, Repository       │
│        Implementations                  │
├─────────────────────────────────────────┤
│          EXTERNAL SERVICES              │
│   Firebase Auth, Firestore, Storage,    │
│              FCM, etc.                  │
└─────────────────────────────────────────┘
```

### Domain Layer (Pure Dart)
- **Entities**: Immutable data classes (Freezed). Represent core business objects.
- **Repository Interfaces**: Abstract classes defining data operations. No implementation details.
- **Use Cases** (optional): Single-responsibility business logic operations.

### Data Layer
- **Models**: JSON-serializable versions of entities. Handle Firestore ↔ Dart conversion.
- **Datasources**: Direct Firebase/API calls. One class per data source.
- **Repository Implementations**: Concrete implementations of domain interfaces. Handle error mapping.

### Presentation Layer
- **Providers**: Riverpod providers and controllers. Bridge between domain and UI.
- **Screens**: Full page widgets. Consume providers, handle navigation.
- **Widgets**: Reusable UI components specific to the feature.

## State Management (Riverpod)

### Provider Types Used

| Type | Purpose | Example |
|------|---------|---------|
| `Provider` | Dependency injection | `authRepositoryProvider` |
| `StreamProvider` | Real-time Firestore data | `walletBalanceProvider` |
| `FutureProvider` | One-time async data | `getCurrentUserProvider` |
| `NotifierProvider` | Mutable state + logic | `authControllerProvider` |
| `NotifierProvider.family` | Parameterized mutable state | `chatControllerProvider` |

**Note**: Riverpod 3.x removed `StateNotifier`, `StateNotifierProvider`, `StateProvider`, and `FamilyNotifier`. All mutable state uses `Notifier` + `NotifierProvider`. Family providers use `NotifierProvider.family` with constructor-injected arguments.

### Provider Dependency Graph

```
authStateProvider (StreamProvider<User?>)
    │
    ├── currentUserProvider (StreamProvider<AppUser?>)
    │       │
    │       ├── walletBalanceProvider
    │       ├── activeBetsProvider
    │       ├── followControllerProvider
    │       ├── notificationsProvider
    │       ├── unlockedAchievementsProvider
    │       └── profileProvider
    │
    └── appRouterProvider (watches auth for redirects)

eventsProvider ──── (independent, all authenticated users)
teamsProvider  ──── (independent, all authenticated users)
streamsProvider ─── (independent, all authenticated users)
```

## Navigation (GoRouter)

### Shell Route Architecture

```
GoRouter
├── /splash (root)
├── /onboarding (root)
├── /login (root)
├── /register (root)
├── /forgot-password (root)
│
├── StatefulShellRoute.indexedStack (bottom nav)
│   ├── Tab 0: /home
│   ├── Tab 1: /events → /events/:id
│   ├── Tab 2: /streams
│   ├── Tab 3: /teams → /teams/:id → /teams/:id/athletes/:aId
│   └── Tab 4: /profile
│
├── /events/:id/bet (fullscreen, no bottom nav)
├── /events/:id/bet/confirm (fullscreen)
├── /events/:id/bet/result/:betId (fullscreen)
├── /streams/:id (fullscreen video player)
├── /profile/edit (fullscreen)
├── /profile/wallet (fullscreen)
├── /profile/achievements (fullscreen)
├── /profile/my-bets (fullscreen)
└── /notifications (fullscreen)
```

### Auth Guard
- Unauthenticated users → redirect to `/login`
- Authenticated users on auth pages → redirect to `/home`
- New users (onboarding not completed) → redirect to `/onboarding`

## Data Flow

### Betting Flow (Core Business Logic)

```
User taps "Place Bet"
    │
    ▼
PlaceBetScreen
    │ selectParticipant()
    │ setAmount() ← validates: 1-500, ≤ balance
    │
    ▼
BetConfirmationScreen
    │ confirmBet()
    │
    ▼
BetPlacementController.placeBet()
    │
    ├── Firestore Transaction (atomic):
    │   ├── 1. Read wallet balance
    │   ├── 2. Validate amount ≤ balance
    │   ├── 3. Decrement wallet balance
    │   ├── 4. Create debit transaction
    │   ├── 5. Create bet document (status: pending)
    │   └── 6. Increment event bet count
    │
    ▼
BetResultScreen
    │ watches bet.status via StreamProvider
    │
    ├── status == 'won':
    │   ├── Credit wallet with amount × 2
    │   ├── Create credit transaction
    │   ├── Show confetti animation
    │   └── Check achievement unlocks
    │
    └── status == 'lost':
        ├── Credit wallet with original amount (NO LOSS)
        ├── Create refund transaction
        └── Show "Better luck next time"
```

### No-Loss Mechanic

The core differentiator: **credits never decrease on a loss**.

```
Balance: 1,000
Place bet: 250 → Balance: 750 (debit)

If WIN:  750 + 500 (2×250) = 1,250 (net +250)
If LOSE: 750 + 250 (refund)  = 1,000 (net 0, no loss)
```

Implementation: On bet settlement, losing bets trigger a refund transaction that returns the original stake.

## Firebase Architecture

### Security Model

| Collection | Client Read | Client Write | Server Write |
|-----------|:-----------:|:------------:|:------------:|
| users | ✅ (any auth'd) | ✅ (own doc) | ✅ |
| wallets | ✅ (own doc) | ❌ | ✅ |
| wallets/transactions | ✅ (own) | ❌ | ✅ |
| teams | ✅ | ❌ | ✅ |
| athletes | ✅ | ❌ | ✅ |
| events | ✅ | ❌ | ✅ |
| bets | ✅ (own) | ✅ (create only) | ✅ |
| streams | ✅ | ❌ | ✅ |
| streams/messages | ✅ | ✅ (create only) | ✅ |
| achievements | ✅ | ❌ | ✅ |

**Critical**: Wallet writes are SERVER-ONLY. For the demo, the client performs wallet operations within Firestore transactions with validation. In production, this would use Cloud Functions.

### Real-Time Streams

All data is delivered via Firestore `snapshots()` → wrapped in Riverpod `StreamProvider`:
- Wallet balance updates instantly when a bet is placed or won
- Chat messages appear in real-time during streams
- Event status changes propagate to all viewers
- Bet results update live

## Design System

### Color Palette

| Token | Hex | Usage |
|-------|-----|-------|
| background | `#0D0D1A` | Scaffold, primary background |
| surface | `#1A1A2E` | Cards, dialogs, bottom sheets |
| surfaceLight | `#252542` | Elevated surfaces, hover states |
| primary | `#00D4AA` | CTAs, active states, links |
| secondary | `#FF6B35` | Live badges, warnings |
| accent | `#7C4DFF` | Achievements, special features |
| gold | `#FFD700` | Credits, rewards, premium |
| live | `#FF3B3B` | Live indicators (pulsing) |

### Widget Library (Sb* prefix)

All reusable widgets are in `core/widgets/` with the `Sb` prefix:
- `SbAppBar` — App bar with credits + notifications
- `SbBottomNav` — 5-tab navigation
- `SbButton` — Multi-variant button (primary/secondary/outlined/text)
- `SbCard` — Base card with dark theme
- `SbCreditDisplay` — Animated credit counter
- `SbCountdownTimer` — Event countdown
- `SbProgressBar` — Animated progress/odds bar
- `SbShimmer` — Skeleton loading
- `SbSnackbar` — Toast notifications
- `SbAvatar` — Circular avatar with fallback
- `SbBadge` — Count badge overlay

## Key Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Architecture | Feature-first Clean Architecture | Each feature is independently modifiable and testable |
| State | Riverpod | Compile-safe, excellent Firestore stream integration |
| Navigation | go_router + StatefulShellRoute | Official Flutter team package, preserves tab state |
| Models | Freezed | Immutable, equality, copyWith, JSON serialization |
| Video | Chewie | Best maintained Flutter video player with Material UI |
| Animations | Lottie + Confetti | Complex win animations, lightweight particle effects |
| Real-time | Firestore snapshots → StreamProvider | Native real-time with automatic UI updates |
