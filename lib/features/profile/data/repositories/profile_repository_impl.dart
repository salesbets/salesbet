import 'package:sales_bets/features/auth/domain/entities/app_user.dart';
import 'package:sales_bets/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:sales_bets/features/profile/domain/repositories/profile_repository.dart';

/// Concrete [ProfileRepository] implementation.
///
/// Delegates all work to [ProfileRemoteDataSource].
class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._dataSource);

  final ProfileRemoteDataSource _dataSource;

  @override
  Stream<AppUser> watchProfile(String userId) {
    return _dataSource.watchProfile(userId);
  }

  @override
  Future<void> updateProfile(
    String userId, {
    String? displayName,
    String? photoUrl,
  }) async {
    await _dataSource.updateProfile(
      userId,
      displayName: displayName,
      photoUrl: photoUrl,
    );
  }

  @override
  Future<String> uploadAvatar(String userId, String filePath) async {
    return await _dataSource.uploadAvatar(userId, filePath);
  }

  @override
  Future<void> updatePreferences(
    String userId, {
    bool? darkMode,
    bool? notificationsEnabled,
  }) async {
    await _dataSource.updatePreferences(
      userId,
      darkMode: darkMode,
      notificationsEnabled: notificationsEnabled,
    );
  }
}
