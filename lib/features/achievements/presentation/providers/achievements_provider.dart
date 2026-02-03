import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/achievements/data/datasources/achievement_remote_datasource.dart';
import 'package:sales_bets/features/achievements/data/repositories/achievement_repository_impl.dart';
import 'package:sales_bets/features/achievements/domain/entities/achievement.dart';
import 'package:sales_bets/features/achievements/domain/repositories/achievement_repository.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';

// ── Data source ──────────────────────────────────────────────────────────────

/// Provides the [AchievementRemoteDataSource] singleton.
///
/// Override in tests to inject a mock data source.
final achievementRemoteDataSourceProvider =
    Provider<AchievementRemoteDataSource>((ref) {
  return AchievementRemoteDataSource();
});

// ── Repository ───────────────────────────────────────────────────────────────

/// Provides the [AchievementRepository] implementation.
final achievementRepositoryProvider =
    Provider<AchievementRepository>((ref) {
  final dataSource = ref.watch(achievementRemoteDataSourceProvider);
  return AchievementRepositoryImpl(dataSource);
});

// ── All achievements (master list) ───────────────────────────────────────────

/// Watches the master achievement list from Firestore.
///
/// Emits the full list of [Achievement] definitions ordered by [sortOrder].
/// These do not include per-user unlock/progress data.
final allAchievementsProvider =
    StreamProvider<List<Achievement>>((ref) {
  final repository = ref.watch(achievementRepositoryProvider);
  return repository.watchAllAchievements();
});

// ── Unlocked IDs for current user ────────────────────────────────────────────

/// Watches which achievement IDs the current user has unlocked.
///
/// Returns an empty set when no user is authenticated.
final unlockedAchievementIdsProvider =
    StreamProvider<Set<String>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(<String>{});

  final repository = ref.watch(achievementRepositoryProvider);
  return repository.watchUnlockedIds(userId);
});

// ── Combined achievements with unlock / progress state ───────────────────────

/// Merges the master achievement list with per-user unlock data and
/// user stats to produce a list of [Achievement] objects with
/// [isUnlocked] and [progress] populated.
///
/// Uses Riverpod's built-in dependency tracking: watches both
/// [allAchievementsProvider] and [unlockedAchievementIdsProvider] and
/// combines them when both have data.
final combinedAchievementsProvider =
    Provider<AsyncValue<List<Achievement>>>((ref) {
  final achievementsAsync = ref.watch(allAchievementsProvider);
  final unlockedIdsAsync = ref.watch(unlockedAchievementIdsProvider);
  final user = ref.watch(currentUserProvider);

  // Wait for both streams to have data.
  return achievementsAsync.when(
    data: (achievements) {
      return unlockedIdsAsync.when(
        data: (unlockedIds) {
          // Build user stats map for progress calculation.
          final stats = <String, int>{};
          if (user != null) {
            stats['bets_placed'] = user.stats.totalBetsPlaced;
            stats['bets_won'] = user.stats.totalBetsWon;
            stats['credits_earned'] = user.stats.totalCreditsWon;
            stats['streak'] = user.stats.currentStreak;
            stats.putIfAbsent(
                'streams_watched', () => 0);
            stats.putIfAbsent(
                'teams_followed',
                () => user.preferences.favoriteTeamIds.length);
          }

          final combined = achievements.map((a) {
            final isUnlocked = unlockedIds.contains(a.id);
            final currentValue = stats[a.criteriaType] ?? 0;
            final progress = a.criteriaThreshold > 0
                ? (currentValue / a.criteriaThreshold).clamp(0.0, 1.0)
                : 0.0;

            return a.copyWith(
              isUnlocked: isUnlocked,
              progress: progress,
            );
          }).toList()
            ..sort((a, b) {
              // Unlocked achievements first, then by sort order.
              if (a.isUnlocked != b.isUnlocked) {
                return a.isUnlocked ? -1 : 1;
              }
              return a.sortOrder.compareTo(b.sortOrder);
            });

          return AsyncValue.data(combined);
        },
        loading: () => const AsyncValue.loading(),
        error: (e, st) => AsyncValue.error(e, st),
      );
    },
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
  );
});

// ── Achievement filter ───────────────────────────────────────────────────────

/// The active category filter for achievements.
/// `'all'` shows everything; other values filter by [Achievement.category].
class AchievementFilterNotifier extends Notifier<String> {
  @override
  String build() => "all";

  void setFilter(String filter) {
    state = filter;
  }
}

final achievementFilterProvider = NotifierProvider<AchievementFilterNotifier, String>(AchievementFilterNotifier.new);

/// Filtered achievements based on the active category filter.
final filteredAchievementsProvider =
    Provider<AsyncValue<List<Achievement>>>((ref) {
  final combinedAsync = ref.watch(combinedAchievementsProvider);
  final filter = ref.watch(achievementFilterProvider);

  return combinedAsync.whenData((achievements) {
    if (filter == 'all') return achievements;
    return achievements.where((a) => a.category == filter).toList();
  });
});

// ── Unlock counts ────────────────────────────────────────────────────────────

/// Total number of achievements available.
final totalAchievementsCountProvider = Provider<int>((ref) {
  return ref.watch(allAchievementsProvider).value?.length ?? 0;
});

/// Number of achievements the current user has unlocked.
final unlockedCountProvider = Provider<int>((ref) {
  return ref.watch(unlockedAchievementIdsProvider).value?.length ?? 0;
});
