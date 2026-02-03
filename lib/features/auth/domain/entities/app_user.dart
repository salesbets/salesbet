import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';
part 'app_user.g.dart';

/// The authentication provider used to create the account.
///
/// Renamed from [AuthProvider] to avoid a name collision with
/// firebase_auth's own AuthProvider class.
enum AppAuthProvider {
  @JsonValue('email')
  email,
  @JsonValue('google')
  google,
}

/// User preferences stored alongside the user profile.
@freezed
abstract class UserPreferences with _$UserPreferences {
  const factory UserPreferences({
    @Default(false) bool darkMode,
    @Default(true) bool notificationsEnabled,
    @Default([]) List<String> favoriteTeamIds,
  }) = _UserPreferences;

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);
}

/// Aggregate stats tracked per user.
@freezed
abstract class UserStats with _$UserStats {
  const factory UserStats({
    @Default(0) int totalBetsPlaced,
    @Default(0) int totalBetsWon,
    @Default(0) int totalCreditsWon,
    @Default(0) int currentStreak,
    @Default(0) int longestStreak,
  }) = _UserStats;

  factory UserStats.fromJson(Map<String, dynamic> json) =>
      _$UserStatsFromJson(json);
}

/// Core domain entity representing an authenticated user.
///
/// This is the single source of truth for user data throughout the app.
/// Backed by a Firestore `users/{uid}` document.
@freezed
abstract class AppUser with _$AppUser {
  const AppUser._();

  const factory AppUser({
    required String uid,
    required String email,
    required String displayName,
    String? photoUrl,
    @Default(AppAuthProvider.email) AppAuthProvider authProvider,
    required DateTime createdAt,
    @Default(false) bool onboardingCompleted,
    @Default(UserPreferences()) UserPreferences preferences,
    @Default(UserStats()) UserStats stats,
  }) = _AppUser;

  factory AppUser.fromJson(Map<String, dynamic> json) =>
      _$AppUserFromJson(json);

  /// Convenience getter for the user's win rate as a percentage.
  double get winRate {
    if (stats.totalBetsPlaced == 0) return 0;
    return (stats.totalBetsWon / stats.totalBetsPlaced) * 100;
  }

  /// Whether the user signed in via a social provider.
  bool get isSocialLogin => authProvider != AppAuthProvider.email;
}
