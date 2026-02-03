import 'package:sales_bets/features/auth/domain/entities/app_user.dart';

/// Contract for profile data access and updates.
///
/// Profile operations modify the same Firestore `users/{uid}` document
/// used by the auth layer. Avatar uploads go to Firebase Storage.
abstract class ProfileRepository {
  /// Watches the user profile document in real time.
  ///
  /// Emits a new [AppUser] every time the Firestore document changes.
  Stream<AppUser> watchProfile(String userId);

  /// Updates profile fields on the user document.
  ///
  /// Only non-null parameters are written; null values are skipped.
  Future<void> updateProfile(
    String userId, {
    String? displayName,
    String? photoUrl,
  });

  /// Uploads a local image file to Firebase Storage and returns the
  /// download URL.
  ///
  /// The image is stored at `avatars/{userId}/profile.jpg`.
  /// Any previous avatar at that path is overwritten.
  Future<String> uploadAvatar(String userId, String filePath);

  /// Updates user preference fields (nested in the `preferences` map).
  ///
  /// Uses dot-notation field paths to avoid overwriting the entire
  /// preferences object.
  Future<void> updatePreferences(
    String userId, {
    bool? darkMode,
    bool? notificationsEnabled,
  });
}
