import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/core/constants/firestore_paths.dart';
import 'package:sales_bets/features/achievements/data/models/achievement_model.dart';
import 'package:sales_bets/features/achievements/domain/entities/achievement.dart';

/// Low-level data source for achievement operations against Cloud Firestore.
///
/// Reads from the master `achievements` collection and manages per-user
/// unlock records in `users/{uid}/user_achievements`.
class AchievementRemoteDataSource {
  AchievementRemoteDataSource({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // ── Watch all achievements ─────────────────────────────────────────────

  /// Watches the master achievement list ordered by [sortOrder].
  ///
  /// Emits a new list every time any achievement document is created,
  /// modified, or deleted.
  Stream<List<Achievement>> watchAllAchievements() {
    return _firestore
        .collection(FirestorePaths.achievements)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => AchievementModel.fromFirestore(doc))
          .toList();
    });
  }

  // ── Watch unlocked IDs ─────────────────────────────────────────────────

  /// Watches which achievements a user has unlocked.
  ///
  /// Returns a [Set] of achievement document IDs from the user's
  /// `user_achievements` subcollection. Emits a new set whenever
  /// the subcollection changes.
  Stream<Set<String>> watchUnlockedIds(String userId) {
    return _firestore
        .collection(FirestorePaths.userAchievementsSub(userId))
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc.id).toSet();
    });
  }

  // ── Unlock achievement ─────────────────────────────────────────────────

  /// Creates a record in the user's achievements subcollection.
  ///
  /// Uses `set()` so it is idempotent -- calling twice for the same
  /// achievement is harmless and does not overwrite the timestamp.
  Future<void> unlockAchievement(String userId, String achievementId) async {
    await _firestore
        .doc(FirestorePaths.userAchievementDoc(userId, achievementId))
        .set({
      'unlockedAt': FieldValue.serverTimestamp(),
      'achievementId': achievementId,
    });
  }
}
