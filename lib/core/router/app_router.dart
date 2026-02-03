import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/router/auth_guard.dart';
import 'package:sales_bets/core/router/route_names.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';
import 'package:sales_bets/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:sales_bets/features/auth/presentation/screens/login_screen.dart';
import 'package:sales_bets/features/auth/presentation/screens/register_screen.dart';

// ── Navigator keys ──────────────────────────────────────────────────────────
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _homeNavKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _eventsNavKey = GlobalKey<NavigatorState>(debugLabel: 'events');
final _streamsNavKey = GlobalKey<NavigatorState>(debugLabel: 'streams');
final _teamsNavKey = GlobalKey<NavigatorState>(debugLabel: 'teams');
final _profileNavKey = GlobalKey<NavigatorState>(debugLabel: 'profile');

/// Set of route paths that are considered auth screens.
const _authPaths = {'/login', '/register', '/forgot-password'};

/// Creates and configures the application [GoRouter].
///
/// Accepts a [Ref] so it can read the current auth state for redirects
/// and wire up [AuthGuard] as the refresh listenable.
GoRouter createRouter(Ref ref) {
  // Initialise the auth guard with the provider before building routes.
  AuthGuard.init(authStateProvider);

  final authGuard = AuthGuard(ref);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    refreshListenable: authGuard,

    // ── Global redirect ───────────────────────────────────────────────────
    redirect: (BuildContext context, GoRouterState state) {
      final authState = ref.read(authStateProvider);
      final isLoggedIn = authState.value != null;
      final currentPath = state.matchedLocation;

      // Let splash always through – it handles its own transition.
      if (currentPath == '/splash') return null;

      // Allow onboarding before auth check.
      if (currentPath == '/onboarding') return null;

      // Unauthenticated user trying to access a protected page.
      if (!isLoggedIn && !_authPaths.contains(currentPath)) {
        return '/login';
      }

      // Authenticated user trying to access an auth page.
      if (isLoggedIn && _authPaths.contains(currentPath)) {
        return '/home';
      }

      return null;
    },

    // ── Route tree ────────────────────────────────────────────────────────
    routes: [
      // Splash
      GoRoute(
        path: '/splash',
        name: RouteNames.splash,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const _PlaceholderScreen('Splash'),
      ),

      // Onboarding
      GoRoute(
        path: '/onboarding',
        name: RouteNames.onboarding,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const _PlaceholderScreen('Onboarding'),
      ),

      // Auth routes (full-screen, no bottom nav)
      GoRoute(
        path: '/login',
        name: RouteNames.login,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: RouteNames.register,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: RouteNames.forgotPassword,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // ── Full-screen routes (over bottom nav) ───────────────────────────
      GoRoute(
        path: '/place-bet/:id',
        name: RouteNames.placeBet,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final eventId = state.pathParameters['id']!;
          return _PlaceholderScreen('Place Bet – $eventId');
        },
      ),
      GoRoute(
        path: '/bet-confirm/:betId',
        name: RouteNames.betConfirm,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final betId = state.pathParameters['betId']!;
          return _PlaceholderScreen('Bet Confirm – $betId');
        },
      ),
      GoRoute(
        path: '/bet-result/:betId',
        name: RouteNames.betResult,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final betId = state.pathParameters['betId']!;
          return _PlaceholderScreen('Bet Result – $betId');
        },
      ),
      GoRoute(
        path: '/stream-viewer/:id',
        name: RouteNames.streamViewer,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final streamId = state.pathParameters['id']!;
          return _PlaceholderScreen('Stream Viewer – $streamId');
        },
      ),
      GoRoute(
        path: '/edit-profile',
        name: RouteNames.editProfile,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const _PlaceholderScreen('Edit Profile'),
      ),
      GoRoute(
        path: '/wallet',
        name: RouteNames.wallet,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const _PlaceholderScreen('Wallet'),
      ),
      GoRoute(
        path: '/achievements',
        name: RouteNames.achievements,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const _PlaceholderScreen('Achievements'),
      ),
      GoRoute(
        path: '/my-bets',
        name: RouteNames.myBets,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const _PlaceholderScreen('My Bets'),
      ),
      GoRoute(
        path: '/notifications',
        name: RouteNames.notifications,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const _PlaceholderScreen('Notifications'),
      ),
      GoRoute(
        path: '/leaderboard',
        name: RouteNames.leaderboard,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const _PlaceholderScreen('Leaderboard'),
      ),

      // ── Bottom navigation shell ─────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state, navigationShell) {
          return ScaffoldWithBottomNav(navigationShell: navigationShell);
        },
        branches: [
          // Tab 0 – Home
          StatefulShellBranch(
            navigatorKey: _homeNavKey,
            routes: [
              GoRoute(
                path: '/home',
                name: RouteNames.home,
                builder: (context, state) =>
                    const _PlaceholderScreen('Home'),
              ),
            ],
          ),

          // Tab 1 – Events
          StatefulShellBranch(
            navigatorKey: _eventsNavKey,
            routes: [
              GoRoute(
                path: '/events',
                name: RouteNames.events,
                builder: (context, state) =>
                    const _PlaceholderScreen('Events'),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: RouteNames.eventDetail,
                    builder: (context, state) {
                      final eventId = state.pathParameters['id']!;
                      return _PlaceholderScreen('Event Detail – $eventId');
                    },
                  ),
                ],
              ),
            ],
          ),

          // Tab 2 – Streams
          StatefulShellBranch(
            navigatorKey: _streamsNavKey,
            routes: [
              GoRoute(
                path: '/streams',
                name: RouteNames.streams,
                builder: (context, state) =>
                    const _PlaceholderScreen('Streams'),
              ),
            ],
          ),

          // Tab 3 – Teams
          StatefulShellBranch(
            navigatorKey: _teamsNavKey,
            routes: [
              GoRoute(
                path: '/teams',
                name: RouteNames.teams,
                builder: (context, state) =>
                    const _PlaceholderScreen('Teams'),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: RouteNames.teamDetail,
                    builder: (context, state) {
                      final teamId = state.pathParameters['id']!;
                      return _PlaceholderScreen('Team Detail – $teamId');
                    },
                    routes: [
                      GoRoute(
                        path: 'athlete/:athleteId',
                        name: RouteNames.athleteDetail,
                        builder: (context, state) {
                          final athleteId =
                              state.pathParameters['athleteId']!;
                          return _PlaceholderScreen(
                              'Athlete Detail – $athleteId');
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // Tab 4 – Profile
          StatefulShellBranch(
            navigatorKey: _profileNavKey,
            routes: [
              GoRoute(
                path: '/profile',
                name: RouteNames.profile,
                builder: (context, state) =>
                    const _PlaceholderScreen('Profile'),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Riverpod provider for the application router.
///
/// Created once and kept alive for the lifetime of the app.
final routerProvider = Provider<GoRouter>((ref) {
  return createRouter(ref);
});

// ── Scaffold with bottom navigation ─────────────────────────────────────────

/// Shell widget that wraps the [StatefulNavigationShell] with a
/// [BottomNavigationBar] for the five main tabs.
class ScaffoldWithBottomNav extends StatelessWidget {
  const ScaffoldWithBottomNav({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.live_tv_outlined),
            selectedIcon: Icon(Icons.live_tv),
            label: 'Streams',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Teams',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// ── Placeholder screen (replaced once feature screens are built) ────────────

/// Temporary placeholder used during development so the router
/// compiles before all feature screens exist.
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(label)),
      body: Center(
        child: Text(
          label,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}
