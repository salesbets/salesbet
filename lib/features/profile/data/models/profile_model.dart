/// Profile data model that re-exports and extends [UserModel].
///
/// The profile feature uses the same Firestore user document as the
/// auth feature. This file provides update-specific helper methods
/// while keeping [UserModel] as the single serialisation class.

export 'package:sales_bets/features/auth/data/models/user_model.dart';

/// Helper class for building partial update maps for profile fields.
///
/// Unlike [UserModel.toJson()] which serialises the entire document,
/// these methods produce minimal maps suitable for
/// [DocumentReference.update()] calls.
class ProfileUpdateData {
  ProfileUpdateData._();

  /// Builds a Firestore update map for display name changes.
  static Map<String, dynamic> displayName(String name) {
    return {'displayName': name};
  }

  /// Builds a Firestore update map for photo URL changes.
  static Map<String, dynamic> photoUrl(String url) {
    return {'photoUrl': url};
  }

  /// Builds a Firestore update map for both name and photo.
  static Map<String, dynamic> nameAndPhoto({
    required String displayName,
    required String photoUrl,
  }) {
    return {
      'displayName': displayName,
      'photoUrl': photoUrl,
    };
  }

  /// Builds a Firestore update map for user preferences.
  static Map<String, dynamic> preferences({
    bool? darkMode,
    bool? notificationsEnabled,
  }) {
    final updates = <String, dynamic>{};
    if (darkMode != null) {
      updates['preferences.darkMode'] = darkMode;
    }
    if (notificationsEnabled != null) {
      updates['preferences.notificationsEnabled'] = notificationsEnabled;
    }
    return updates;
  }
}
