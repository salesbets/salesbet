import 'package:sales_bets/features/achievements/domain/entities/achievement.dart';

/// Contract for achievement data access.
///
/// The master list of achievements lives in the top-level `achievements`
/// collection. Per-user unlock records live in
/// `users/{uid}/user_achievements`. Implementations handle reading from
/// both sources and recording new unlocks.
abstract class AchievementRepository {
  /// Watches all achievements from the master list.
  ///
  /// Returns the base achievement definitions without user-specific
  /// unlock/progress data. Ordered by [sortOrder].
  Stream<List<Achievement>> watchAllAchievements();

  /// Watches the set of achievement IDs that a user has unlocked.
  ///
  /// Returns a [Set<String>] of achievement document IDs from the
  /// user's `user_achievements` subcollection.
  Stream<Set<String>> watchUnlockedIds(String userId);

  /// Records that a user has unlocked a specific achievement.
  ///
  /// Creates a document in `users/{uid}/user_achievements/{achievementId}`
  /// with a server timestamp. This is idempotent -- calling it again for
  /// an already-unlocked achievement is a no-op.
  Future<void> unlockAchievement(String userId, String achievementId);
}
