import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/features/auth/domain/entities/app_user.dart';

/// Firestore data-layer model for [AppUser].
///
/// Handles serialisation to/from Firestore documents, including
/// [Timestamp] <-> [DateTime] conversion.
class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final AppAuthProvider authProvider;
  final DateTime createdAt;
  final bool onboardingCompleted;
  final UserPreferences preferences;
  final UserStats stats;

  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.authProvider,
    required this.createdAt,
    required this.onboardingCompleted,
    required this.preferences,
    required this.stats,
  });

  // -- From domain entity ---------------------------------------------------

  factory UserModel.fromEntity(AppUser user) {
    return UserModel(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoUrl,
      authProvider: user.authProvider,
      createdAt: user.createdAt,
      onboardingCompleted: user.onboardingCompleted,
      preferences: user.preferences,
      stats: user.stats,
    );
  }

  // -- JSON / Map serialisation ---------------------------------------------

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String,
      photoUrl: json['photoUrl'] as String?,
      authProvider: AppAuthProvider.values.firstWhere(
        (e) => e.name == (json['authProvider'] as String? ?? 'email'),
        orElse: () => AppAuthProvider.email,
      ),
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.parse(json['createdAt'] as String),
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      preferences: json['preferences'] != null
          ? UserPreferences.fromJson(
              Map<String, dynamic>.from(json['preferences'] as Map))
          : const UserPreferences(),
      stats: json['stats'] != null
          ? UserStats.fromJson(
              Map<String, dynamic>.from(json['stats'] as Map))
          : const UserStats(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'authProvider': authProvider.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'onboardingCompleted': onboardingCompleted,
      'preferences': {
        'darkMode': preferences.darkMode,
        'notificationsEnabled': preferences.notificationsEnabled,
        'favoriteTeamIds': preferences.favoriteTeamIds,
      },
      'stats': {
        'totalBetsPlaced': stats.totalBetsPlaced,
        'totalBetsWon': stats.totalBetsWon,
        'totalCreditsWon': stats.totalCreditsWon,
        'currentStreak': stats.currentStreak,
        'longestStreak': stats.longestStreak,
      },
    };
  }

  // -- Firestore factories --------------------------------------------------

  /// Creates a [UserModel] from a Firestore [DocumentSnapshot].
  ///
  /// Falls back gracefully when optional fields are missing, which is
  /// common when documents are first created or migrated.
  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    // Ensure uid is present (may not be stored in the doc body).
    final json = <String, dynamic>{
      ...data,
      'uid': doc.id,
    };
    return UserModel.fromJson(json);
  }

  // -- To domain entity -----------------------------------------------------

  AppUser toEntity() {
    return AppUser(
      uid: uid,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      authProvider: authProvider,
      createdAt: createdAt,
      onboardingCompleted: onboardingCompleted,
      preferences: preferences,
      stats: stats,
    );
  }

  @override
  String toString() =>
      'UserModel(uid: $uid, email: $email, displayName: $displayName)';
}
