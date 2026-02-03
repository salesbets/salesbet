import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/teams/domain/entities/team.dart';
import 'package:sales_bets/features/teams/presentation/providers/teams_provider.dart';

/// Available sort options for the leaderboard.
enum LeaderboardSortBy {
  wins('wins', 'Wins'),
  revenue('revenue', 'Revenue'),
  winRate('winRate', 'Win Rate');

  final String value;
  final String label;

  const LeaderboardSortBy(this.value, this.label);
}

/// Watches the team leaderboard sorted by the given criteria.
///
/// Usage: `ref.watch(leaderboardProvider('wins'))`
///
/// The [sortBy] parameter accepts: 'wins', 'revenue', or 'winRate'.
final leaderboardProvider =
    StreamProvider.family<List<Team>, String>((ref, sortBy) {
  final repository = ref.watch(teamRepositoryProvider);
  return repository.watchLeaderboard(sortBy);
});


class LeaderboardSortNotifier extends Notifier<LeaderboardSortBy> {
  @override
  LeaderboardSortBy build() => LeaderboardSortBy.wins;

  void setSortBy(LeaderboardSortBy sortBy) {
    state = sortBy;
  }
}

/// Tracks the currently selected sort option for the leaderboard screen.
final leaderboardSortProvider =
    NotifierProvider<LeaderboardSortNotifier, LeaderboardSortBy>(LeaderboardSortNotifier.new);

/// Convenience provider that watches the leaderboard with the currently
/// selected sort option. Re-emits whenever the sort changes.
final activeLeaderboardProvider = StreamProvider<List<Team>>((ref) {
  final sortBy = ref.watch(leaderboardSortProvider);
  final repository = ref.watch(teamRepositoryProvider);
  return repository.watchLeaderboard(sortBy.value);
});
