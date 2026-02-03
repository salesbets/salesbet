import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/events/domain/entities/event.dart';
import 'package:sales_bets/features/events/presentation/providers/events_provider.dart';
import 'package:sales_bets/features/teams/domain/entities/team.dart';
import 'package:sales_bets/features/teams/presentation/providers/teams_provider.dart';
import 'package:sales_bets/features/wallet/presentation/providers/wallet_provider.dart';

// ═══════════════════════════════════════════════════════════════════════════
//  Re-exports for convenience
// ═══════════════════════════════════════════════════════════════════════════
//
// Widgets inside the home feature can import this single file rather than
// reaching into events, teams, and wallet internals directly.

/// The user's current credit balance, defaulting to 0 when unavailable.
final homeBalanceProvider = Provider<int>((ref) {
  return ref.watch(walletBalanceProvider).value ?? 0;
});

/// Featured events for the home carousel.
///
/// Delegates to the events feature's [featuredEventsProvider].
final homeFeaturedEventsProvider = Provider<AsyncValue<List<Event>>>((ref) {
  return ref.watch(featuredEventsProvider);
});

/// Live events for the "Live Now" banner.
///
/// Delegates to the events feature's [liveEventsProvider].
final homeLiveEventsProvider = Provider<AsyncValue<List<Event>>>((ref) {
  return ref.watch(liveEventsProvider);
});

/// All events (used for the Quick Bets section).
///
/// Delegates to the events feature's [eventsProvider].
final homeEventsProvider = Provider<AsyncValue<List<Event>>>((ref) {
  return ref.watch(eventsProvider);
});

/// All teams for the Trending Teams section.
///
/// Delegates to the teams feature's [teamsProvider].
final homeTeamsProvider = Provider<AsyncValue<List<Team>>>((ref) {
  return ref.watch(teamsProvider);
});

// ═══════════════════════════════════════════════════════════════════════════
//  Aggregated dashboard state
// ═══════════════════════════════════════════════════════════════════════════

/// Combined state for the home dashboard.
///
/// Aggregates data from multiple providers so the home screen can
/// react to a single, unified loading / error / data state.
class HomeDashboardState {
  const HomeDashboardState({
    this.balance = 0,
    this.featuredEvents = const [],
    this.liveEvents = const [],
    this.upcomingEvents = const [],
    this.teams = const [],
    this.isLoading = true,
    this.errorMessage,
  });

  final int balance;
  final List<Event> featuredEvents;
  final List<Event> liveEvents;
  final List<Event> upcomingEvents;
  final List<Team> teams;
  final bool isLoading;
  final String? errorMessage;
}

/// Provides the aggregated home dashboard state.
final homeDashboardProvider = Provider<HomeDashboardState>((ref) {
  final balance = ref.watch(homeBalanceProvider);
  final featured = ref.watch(featuredEventsProvider);
  final live = ref.watch(liveEventsProvider);
  final allEvents = ref.watch(eventsProvider);
  final teams = ref.watch(teamsProvider);

  final isLoading =
      featured.isLoading || live.isLoading || allEvents.isLoading || teams.isLoading;
  final error =
      featured.error ?? live.error ?? allEvents.error ?? teams.error;

  // Filter upcoming events from the full events list.
  final upcoming = (allEvents.value ?? [])
      .where((e) => e.isUpcoming || e.isLive)
      .take(5)
      .toList();

  return HomeDashboardState(
    balance: balance,
    featuredEvents: featured.value ?? [],
    liveEvents: live.value ?? [],
    upcomingEvents: upcoming,
    teams: teams.value ?? [],
    isLoading: isLoading,
    errorMessage: error?.toString(),
  );
});
