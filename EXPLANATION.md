# Sales Bets — Code Architecture, Decisions & How It Works

## Table of Contents
1. [App Overview](#app-overview)
2. [Architecture Decisions](#architecture-decisions)
3. [How the App Works](#how-the-app-works)
4. [Feature Deep Dives](#feature-deep-dives)
5. [State Management Strategy](#state-management-strategy)
6. [Firebase Data Design](#firebase-data-design)
7. [UI/UX Design Decisions](#uiux-design-decisions)
8. [Security Considerations](#security-considerations)
9. [Scalability & Production Readiness](#scalability--production-readiness)

---

## App Overview

Sales Bets is a Flutter application that gamifies business performance. Think FanDuel, but for business challenges. Users bet on teams achieving milestones, watch live streams of events, follow teams and athletes, and earn achievements — all with a unique **no-loss mechanic** where users can win credits but never lose them.

### Key Differentiator: No-Loss Betting

Unlike traditional betting platforms, Sales Bets guarantees users can never lose their staked credits. This creates a risk-free, engagement-driven experience:

```
User has 1,000 credits
Places a 250-credit bet on Team NYC

If NYC WINS:  User receives 500 credits (2× payout) → Balance: 1,250
If NYC LOSES: User receives 250 credits back (refund) → Balance: 1,000
```

The user's balance **never decreases** from a bet outcome. This mechanic is enforced at the data layer through Firestore transactions.

---

## Architecture Decisions

### Why Feature-First Clean Architecture?

I chose a **feature-first** approach over a **layer-first** approach for several reasons:

**Feature-first** (what we use):
```
features/
  betting/
    data/
    domain/
    presentation/
  teams/
    data/
    domain/
    presentation/
```

**Layer-first** (what we avoided):
```
data/
  betting/
  teams/
domain/
  betting/
  teams/
presentation/
  betting/
  teams/
```

**Rationale:**
1. **Cohesion**: Everything related to "betting" lives in one folder. When you need to modify betting, you open one directory, not three.
2. **Independence**: Features can be developed, tested, and even removed independently. Deleting `features/achievements/` removes the entire feature cleanly.
3. **Scalability**: New features are added by creating a new directory under `features/` without touching existing code.
4. **Team-friendly**: Different developers can own different features without merge conflicts.

### Why Riverpod (not BLoC, not Provider)?

| Criteria | Riverpod | BLoC | Provider |
|----------|----------|------|----------|
| Compile-time safety | ✅ Strong | ⚠️ Moderate | ❌ Runtime errors |
| Firebase stream integration | ✅ Native StreamProvider | ⚠️ Manual mapping | ⚠️ Manual |
| Boilerplate | Low (with codegen) | High (events, states, bloc) | Low |
| Dependency injection | ✅ Built-in | ❌ Separate package | ⚠️ Limited |
| Testing | ✅ Excellent (ProviderContainer) | ✅ Good | ⚠️ Context-dependent |
| Learning curve | Moderate | Steep | Easy |

Riverpod was the ideal choice because:
1. **StreamProvider** maps perfectly to Firestore's real-time `snapshots()` streams
2. **Family providers** let us parameterize queries (e.g., `eventDetailProvider(eventId)`)
3. **No BuildContext dependency** — providers work anywhere, including in data layer code
4. **Automatic disposal** — resources are cleaned up when no longer watched

### Why GoRouter?

1. **Official Flutter team package** — best long-term support
2. **StatefulShellRoute** — preserves state across bottom navigation tabs (critical for UX)
3. **Declarative routing** — routes are defined in one place with type-safe parameters
4. **Deep linking** — works out of the box for web and mobile deep links
5. **Auth redirect** — built-in redirect logic for authentication guards

### Why Freezed for Models?

Every data model (Event, Bet, Team, etc.) uses Freezed because:
1. **Immutability**: Prevents accidental state mutation
2. **Value equality**: `Event(id: '1') == Event(id: '1')` works correctly
3. **copyWith**: Easy to create modified copies without mutation
4. **JSON serialization**: Auto-generated `fromJson`/`toJson` via json_serializable
5. **Union types**: Used for state classes (loading/data/error pattern)

---

## How the App Works

### User Journey

```
1. LAUNCH
   └── Splash Screen (check auth state)
       ├── Not authenticated → Login Screen
       │   ├── Email/Password login
       │   ├── Google Sign-In
       │   └── Register new account
       │       └── Creates: user doc + wallet (1000 credits) + signup bonus transaction
       │
       └── Authenticated
           ├── Onboarding not complete → Onboarding (4 pages)
           └── Onboarding complete → Home Dashboard

2. HOME DASHBOARD
   ├── Credit balance (real-time from Firestore)
   ├── Live Now banner (active events/streams)
   ├── Featured Events carousel
   ├── Trending Teams section
   └── Quick Bet cards

3. EVENTS TAB
   ├── Filter by category (Sales, Deals, Leads, Demos, Revenue)
   ├── Filter by status (Upcoming, Live, Completed)
   └── Event Detail → Place Bet flow

4. LIVE TAB
   ├── Live Now streams (with real-time chat)
   └── Upcoming streams

5. TEAMS TAB
   ├── Team grid with search
   ├── Team detail (stats, members, events)
   ├── Athlete profiles
   ├── Leaderboards
   └── Follow/Unfollow

6. PROFILE TAB
   ├── User stats (bets, wins, credits)
   ├── Wallet (balance + transaction history)
   ├── My Bets (active + history)
   ├── Achievements (badges + progress)
   ├── Settings (dark/light mode, notifications)
   └── Sign Out
```

### The Betting Flow (Step by Step)

This is the core user experience. Here's exactly how it works:

#### Step 1: Select an Event
User browses events on the Events tab or Home dashboard. Taps an event card to see details.

#### Step 2: Event Detail Screen
Shows:
- Event title, description, category
- Status (Live with pulsing badge, Upcoming with countdown, Completed with result)
- Participants with real-time progress bars and scores
- "Place Bet" CTA button

#### Step 3: Place Bet Screen
User selects:
1. **Which participant** to bet on (radio selection)
2. **How much** to bet (slider 1–500, preset buttons: 50, 100, 250, 500)
3. Sees **potential payout** calculated in real-time (amount × 2)
4. Sees **current balance** and **"Your credits are safe!"** no-loss badge

Validation:
- Amount must be 1–500
- Amount must be ≤ current balance
- Must select a participant

#### Step 4: Confirmation Screen
Summary of the bet with:
- Event name, selected participant
- Amount and potential payout
- No-loss guarantee message
- "Confirm Bet" and "Cancel" buttons

#### Step 5: Bet Execution (Firestore Transaction)
When confirmed, a **Firestore transaction** atomically:
1. Reads current wallet balance
2. Validates amount ≤ balance
3. Decrements wallet balance by bet amount
4. Creates a debit transaction in wallet subcollection
5. Creates a bet document with status `pending`
6. Increments the event's total bets placed counter

This is atomic — if any step fails, nothing changes.

#### Step 6: Result Screen
The screen watches the bet document via a `StreamProvider`. When the bet status changes:

**If Won:**
- Full-screen confetti animation (ConfettiController)
- "YOU WON!" text with bounce animation
- Payout amount counting up from 0 to total
- Auto-dismisses after 4 seconds
- Wallet is credited with amount × 2

**If Lost:**
- "Better luck next time!" message
- "Your credits are safe" reassurance
- Wallet is credited with original amount (refund)
- Balance returns to pre-bet level

### Real-Time Data Flow

```
Firestore Document Change
    │
    ▼
snapshots() Stream (Firestore SDK)
    │
    ▼
StreamProvider (Riverpod)
    │
    ▼
Widget rebuilds with new data (automatic)
```

Every piece of dynamic data flows through this pipeline:
- **Wallet balance**: Changes instantly when a bet is placed or settled
- **Chat messages**: Appear in real-time during live streams
- **Event status**: Updates propagate to all viewers simultaneously
- **Bet results**: Users see outcomes as they happen

---

## Feature Deep Dives

### Authentication

**Providers:**
- `authStateProvider` — Root reactive provider. Wraps `FirebaseAuth.authStateChanges()` as a `StreamProvider<User?>`. Every other user-dependent provider watches this.
- `currentUserProvider` — Derived provider that fetches the full user document from Firestore when auth state changes.
- `authControllerProvider` — `Notifier` handling login/signup/logout actions with loading and error states.

**Signup Flow:**
1. Create Firebase Auth account (email/password or Google)
2. Create user document in `users/{uid}` with profile data
3. Create wallet document in `wallets/{uid}` with balance: 1000
4. Create initial transaction in `wallets/{uid}/transactions` (category: signup_bonus)

**Auth Guard (Router):**
GoRouter's `redirect` callback checks `authStateProvider`:
- If not authenticated and trying to access protected route → redirect to `/login`
- If authenticated and on auth pages → redirect to `/home`
- If authenticated but onboarding not complete → redirect to `/onboarding`

### Live Streaming

**Implementation Strategy:** Simulated streaming UI with real backend chat.

The video player uses **Chewie** (a Material wrapper around `video_player`) to play sample MP4 videos from Google's public test video bucket. This demonstrates the full streaming UX without requiring actual streaming infrastructure.

**What's real:**
- Chat messages stored in Firestore `streams/{id}/messages` subcollection
- Real-time message delivery via Firestore snapshots
- Viewer count display
- Share functionality

**What's simulated:**
- Video content (sample videos, not live camera feeds)
- Viewer count (static from Firestore, not dynamically tracked)

**To upgrade to real streaming:**
Replace the Chewie player with an Agora, Mux, or WebRTC integration. The chat system, UI shell, and all surrounding features remain unchanged.

### Achievements System

**Design:** A two-collection system.

1. `achievements` (master list) — Defines all possible achievements with criteria
2. `users/{id}/achievements` (user progress) — Records which achievements a user has unlocked

**Achievement checking** happens after key user actions:
- After placing a bet → check "First Bet", "High Roller"
- After winning a bet → check "Hot Streak", "Big Winner", "Legendary"
- After following a team → check "Social Butterfly"
- After watching a stream → check "Stream Surfer"

When an achievement unlocks:
1. Write to `users/{id}/achievements/{achievementId}`
2. Credit bonus credits to wallet
3. Show celebration dialog with animation

### Wallet & No-Loss Mechanic

The wallet is the financial backbone. Key design decisions:

1. **Balance is stored in `wallets/{userId}.balance`** — A single source of truth for the user's credit count.

2. **Every change creates a transaction** — Full audit trail in `wallets/{userId}/transactions`. Types:
   - `signup_bonus` (+1000): Account creation
   - `bet_placed` (-amount): When a bet is placed
   - `bet_won` (+amount×2): When a bet wins
   - `bet_refund` (+amount): When a bet loses (NO-LOSS refund)
   - `achievement_bonus` (+credits): When an achievement unlocks

3. **Atomic operations** — Wallet balance changes use Firestore transactions to prevent race conditions. If two bets are placed simultaneously, each transaction reads the current balance and validates independently.

4. **No-loss enforcement** — The settlement logic in `bet_remote_datasource.dart` guarantees that a losing bet always triggers a refund transaction equal to the original bet amount.

---

## State Management Strategy

### Provider Organization

```
INFRASTRUCTURE PROVIDERS (core/)
├── themeProvider          ← Notifier + SharedPreferences (dark/light mode)
├── appRouterProvider      ← Watches authStateProvider for redirects
└── firebaseProvider       ← Firebase instances

AUTH PROVIDERS (features/auth/)
├── authStateProvider      ← StreamProvider<User?> (Firebase Auth)
├── currentUserProvider    ← StreamProvider<AppUser?> (Firestore)
├── currentUserIdProvider  ← Provider<String?> (derived)
└── authControllerProvider ← Notifier (actions)

FEATURE PROVIDERS (each feature/)
├── {feature}RepositoryProvider  ← Provider (dependency injection)
├── {feature}DataProvider        ← StreamProvider (real-time data)
└── {feature}ControllerProvider  ← Notifier (user actions)
```

### Data Flow Pattern

Every feature follows the same pattern:

```dart
// 1. Repository provider (dependency injection)
final eventRepositoryProvider = Provider((ref) {
  return EventRepositoryImpl(EventRemoteDataSource(FirebaseFirestore.instance));
});

// 2. Data provider (real-time stream)
final eventsProvider = StreamProvider((ref) {
  return ref.watch(eventRepositoryProvider).watchEvents();
});

// 3. UI consumes provider
class EventsListScreen extends ConsumerWidget {
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsProvider);
    return eventsAsync.when(
      data: (events) => ListView(...),
      loading: () => SbShimmer(...),
      error: (e, _) => SbErrorWidget(...),
    );
  }
}
```

This pattern provides:
- **Automatic loading states** — `.when()` handles data/loading/error
- **Automatic refresh** — Firestore streams push new data, UI rebuilds
- **Memory management** — Riverpod disposes providers when not watched
- **Testability** — Override `eventRepositoryProvider` in tests with mock data

---

## Firebase Data Design

### Collection Structure

```
Firestore
├── users/{userId}
│   ├── achievements/{achievementId}    (subcollection)
│   └── notifications/{notificationId}  (subcollection)
├── wallets/{userId}
│   └── transactions/{transactionId}    (subcollection)
├── teams/{teamId}
├── athletes/{athleteId}
├── events/{eventId}
├── bets/{betId}
├── streams/{streamId}
│   └── messages/{messageId}            (subcollection)
└── achievements/{achievementId}        (master definitions)
```

### Why This Structure?

1. **User-scoped subcollections** (`wallets/{id}/transactions`): Only the owner queries their transactions. Subcollection enables efficient security rules and queries scoped to a single user.

2. **Denormalized data**: Team name is stored on both `athletes.teamName` and `bets.selectedParticipantName`. This avoids joins (which Firestore doesn't support) at the cost of potential inconsistency. For a demo, this trade-off is acceptable. In production, Cloud Functions would sync denormalized fields.

3. **Master achievements collection**: Achievement definitions are global (not per-user). User progress is tracked in a subcollection. This separates content management from user state.

4. **Flat bets collection**: Bets are queried by `userId` (for "my bets") and could also be queried by `eventId` (for event stats). A top-level collection with compound indexes handles both use cases.

### Indexes Required

Firestore will auto-create single-field indexes. Compound indexes needed:
- `bets`: `userId` + `status` + `createdAt` (desc) — for active/history bets
- `events`: `status` + `isFeatured` + `startTime` — for featured live events
- `streams/messages`: `createdAt` (desc) — for chat message ordering

---

## UI/UX Design Decisions

### Color Palette Rationale

The dark theme with vibrant accents was chosen to match the excitement and energy of a betting platform while maintaining readability:

| Color | Hex | Why |
|-------|-----|-----|
| Background (#0D0D1A) | Deep navy | Professional, reduces eye strain, makes vibrant colors pop |
| Primary (#00D4AA) | Teal/mint | High contrast on dark, energetic without being aggressive |
| Secondary (#FF6B35) | Orange | Urgency, "live" indicators, draws attention |
| Accent (#7C4DFF) | Purple | Special/premium feel for achievements |
| Gold (#FFD700) | Gold | Credits, rewards — universally associated with value |
| Live (#FF3B3B) | Red | Standard "live" indicator color, creates urgency |

### Navigation Design

5-tab bottom navigation was chosen over drawer or top tabs because:
1. **Thumb-friendly** — Primary actions are reachable without stretching
2. **Always visible** — Users always know what the main sections are
3. **Tab state preservation** — `StatefulShellRoute.indexedStack` keeps each tab's navigation state alive

### Widget Library (Sb* prefix)

Every reusable component uses the `Sb` prefix to:
1. Avoid naming conflicts with Flutter's built-in widgets
2. Make it instantly clear which widgets are custom
3. Create a consistent design language

### Loading States

All lists use **shimmer loading** (skeleton placeholders) instead of spinners because:
1. Perceived performance is better (users feel the page is loading faster)
2. The layout structure is visible immediately
3. Matches modern app design patterns (Instagram, Facebook, LinkedIn)

### Win Animation

The bet win experience uses multiple animation layers:
1. **Confetti** (confetti package) — Full-screen particle burst
2. **Text animation** — "YOU WON!" bounces in with scale transition
3. **Credit counter** — Animated number counting from 0 to payout amount
4. **Haptic feedback** — Device vibration on win (mobile only)

This multi-sensory approach creates an emotional "reward moment" that encourages continued engagement.

---

## Security Considerations

### Firestore Security Rules

The rules enforce several critical constraints:

1. **Wallet manipulation prevention**: In a production environment, wallet writes would be SERVER-ONLY via Cloud Functions. For this demo, we use Firestore transactions with validation, but the rules structure is designed for easy migration to server-only writes.

2. **Bet validation**: Clients can only create bets (not update), and the amount must be 1–500 with status `pending`.

3. **Chat moderation**: Messages can be created but never edited or deleted. Max 500 characters.

4. **Profile protection**: Users cannot change their `uid`, `email`, or `createdAt` after account creation.

### Production Security Upgrades

For a production deployment, I would add:
1. **Cloud Functions for wallet operations** — Remove client write access to wallets
2. **Rate limiting** — Via Cloud Functions to prevent chat spam and rapid bet placement
3. **Content moderation** — Chat message scanning for inappropriate content
4. **Fraud detection** — Monitor for patterns like rapid bet-and-cancel cycles

---

## Scalability & Production Readiness

### What's Ready for Production

1. **Architecture** — Clean architecture scales well. New features are isolated modules.
2. **Real-time data** — Firestore handles millions of concurrent listeners.
3. **Auth** — Firebase Auth scales automatically.
4. **Security rules** — Properly structured for role-based access.
5. **Code generation** — Freezed + Riverpod codegen reduces bugs and boilerplate.

### What Needs Work for Production

1. **Cloud Functions** — Move wallet writes, bet settlement, achievement checking to server side
2. **Pagination** — Add cursor-based pagination for large lists (events, bets, transactions)
3. **Caching** — Add local caching layer (Hive or SQLite) for offline support
4. **Error reporting** — Integrate Crashlytics for production error tracking
5. **Analytics** — Add Firebase Analytics events for user behavior tracking
6. **Testing** — Add comprehensive unit, widget, and integration tests
7. **CI/CD** — Set up GitHub Actions for automated testing and deployment
8. **App signing** — Configure production signing keys for Android/iOS

### Performance Optimizations

1. **Image caching** — `cached_network_image` handles this
2. **Lazy loading** — Only load data when tabs are visited
3. **Stream management** — Riverpod auto-disposes unused streams
4. **Widget optimization** — `const` constructors, `RepaintBoundary` where needed
5. **Code splitting** — Deferred loading for web builds

---

## Summary

Sales Bets demonstrates a modern Flutter application with:

- **Feature-first clean architecture** for maintainability
- **Riverpod** for reactive, type-safe state management
- **Firebase** for scalable backend services
- **Real-time data** flowing from Firestore through StreamProviders to UI
- **No-loss betting** as a unique business mechanic, enforced at the data layer
- **Dark theme** with vibrant accents for an engaging betting experience
- **Comprehensive feature set**: auth, betting, streaming, teams, achievements, wallet

The codebase is structured for both demo purposes and production extensibility. Each feature module is independently modifiable, and the upgrade path from demo to production is clearly defined through Cloud Functions migration and infrastructure hardening.
