import 'package:sales_bets/features/achievements/data/datasources/achievement_remote_datasource.dart';
import 'package:sales_bets/features/achievements/domain/entities/achievement.dart';
import 'package:sales_bets/features/achievements/domain/repositories/achievement_repository.dart';

/// Concrete [AchievementRepository] implementation.
///
/// Delegates all work to [AchievementRemoteDataSource]. Exceptions from
/// the data source propagate upward so callers (providers / controllers)
/// can handle them and show appropriate UI feedback.
class AchievementRepositoryImpl implements AchievementRepository {
  const AchievementRepositoryImpl(this._dataSource);

  final AchievementRemoteDataSource _dataSource;

  @override
  Stream<List<Achievement>> watchAllAchievements() {
    return _dataSource.watchAllAchievements();
  }

  @override
  Stream<Set<String>> watchUnlockedIds(String userId) {
    return _dataSource.watchUnlockedIds(userId);
  }

  @override
  Future<void> unlockAchievement(String userId, String achievementId) async {
    await _dataSource.unlockAchievement(userId, achievementId);
  }
}
