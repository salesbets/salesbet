import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/router/auth_guard.dart';
import 'package:sales_bets/core/router/route_names.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';
import 'package:sales_bets/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:sales_bets/features/auth/presentation/screens/login_screen.dart';
import 'package:sales_bets/features/auth/presentation/screens/register_screen.dart';
import 'package:sales_bets/features/achievements/presentation/screens/achievements_screen.dart';
import 'package:sales_bets/features/betting/presentation/screens/bet_confirmation_screen.dart';
import 'package:sales_bets/features/betting/presentation/screens/bet_result_screen.dart';
import 'package:sales_bets/features/betting/presentation/screens/my_bets_screen.dart';
import 'package:sales_bets/features/betting/presentation/screens/place_bet_screen.dart';
import 'package:sales_bets/features/events/presentation/screens/event_detail_screen.dart';
import 'package:sales_bets/features/events/presentation/screens/events_list_screen.dart';
import 'package:sales_bets/features/home/presentation/screens/home_screen.dart';
import 'package:sales_bets/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:sales_bets/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:sales_bets/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:sales_bets/features/profile/presentation/screens/profile_screen.dart';
import 'package:sales_bets/features/streaming/presentation/screens/stream_viewer_screen.dart';
import 'package:sales_bets/features/streaming/presentation/screens/streams_list_screen.dart';
import 'package:sales_bets/features/teams/presentation/screens/athlete_detail_screen.dart';
import 'package:sales_bets/features/teams/presentation/screens/leaderboard_screen.dart';
import 'package:sales_bets/features/teams/presentation/screens/team_detail_screen.dart';
import 'package:sales_bets/features/teams/presentation/screens/teams_screen.dart';
import 'package:sales_bets/features/wallet/presentation/screens/wallet_screen.dart';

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
        builder: (context, state) => const _SplashScreen(),
      ),

      // Onboarding
      GoRoute(
        path: '/onboarding',
        name: RouteNames.onboarding,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const OnboardingScreen(),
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
          return PlaceBetScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/bet-confirm/:eventId',
        name: RouteNames.betConfirm,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final eventId = state.pathParameters['eventId']!;
          return BetConfirmationScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/bet-result/:betId',
        name: RouteNames.betResult,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final betId = state.pathParameters['betId']!;
          return BetResultScreen(betId: betId);
        },
      ),
      GoRoute(
        path: '/stream-viewer/:id',
        name: RouteNames.streamViewer,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final streamId = state.pathParameters['id']!;
          return StreamViewerScreen(streamId: streamId);
        },
      ),
      GoRoute(
        path: '/edit-profile',
        name: RouteNames.editProfile,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/wallet',
        name: RouteNames.wallet,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: '/achievements',
        name: RouteNames.achievements,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: '/my-bets',
        name: RouteNames.myBets,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const MyBetsScreen(),
      ),
      GoRoute(
        path: '/notifications',
        name: RouteNames.notifications,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/leaderboard',
        name: RouteNames.leaderboard,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const LeaderboardScreen(),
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
                builder: (context, state) => const HomeScreen(),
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
                builder: (context, state) => const EventsListScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: RouteNames.eventDetail,
                    builder: (context, state) {
                      final eventId = state.pathParameters['id']!;
                      return EventDetailScreen(eventId: eventId);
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
                builder: (context, state) => const StreamsListScreen(),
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
                builder: (context, state) => const TeamsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: RouteNames.teamDetail,
                    builder: (context, state) {
                      final teamId = state.pathParameters['id']!;
                      return TeamDetailScreen(teamId: teamId);
                    },
                    routes: [
                      GoRoute(
                        path: 'athlete/:athleteId',
                        name: RouteNames.athleteDetail,
                        builder: (context, state) {
                          final athleteId = state.pathParameters['athleteId']!;
                          return AthleteDetailScreen(athleteId: athleteId);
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
                builder: (context, state) => const ProfileScreen(),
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

// ── Splash screen ───────────────────────────────────────────────────────────

/// Splash screen shown briefly while Firebase initializes and auth state
/// is determined. Auto-navigates to /login or /home after delay.
class _SplashScreen extends ConsumerStatefulWidget {
  const _SplashScreen();

  @override
  ConsumerState<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<_SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final authState = ref.read(authStateProvider);
    final isLoggedIn = authState.value != null;

    if (isLoggedIn) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App icon/logo
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.emoji_events,
                size: 56,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            // App name
            const Text(
              'Sales Bets',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No-loss business betting',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 3,
            ),
          ],
        ),
      ),
    );
  }
}
