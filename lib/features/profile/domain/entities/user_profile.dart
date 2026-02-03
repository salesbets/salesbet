/// Profile-specific extensions on the AppUser entity.
///
/// Rather than creating a separate domain entity, the profile feature
/// re-exports and extends [AppUser] from the auth layer. This keeps a
/// single source of truth for user data while providing profile-specific
/// computed properties.
///
/// Import this file when you need profile-specific helpers.
/// Import the auth entity directly when you only need the base user data.

export 'package:sales_bets/features/auth/domain/entities/app_user.dart';

import 'package:sales_bets/features/auth/domain/entities/app_user.dart';
import 'package:intl/intl.dart';

/// Extension methods providing profile-specific computed properties
/// on [AppUser].
extension UserProfileExtensions on AppUser {
  /// Returns a formatted "Member since" string.
  ///
  /// Example: "Member since Jan 2024".
  String get memberSinceFormatted {
    final formatter = DateFormat('MMM yyyy');
    return 'Member since ${formatter.format(createdAt)}';
  }

  /// Returns the user's initials for avatar fallback.
  ///
  /// Uses the first character of each word in the display name,
  /// up to 2 characters. Falls back to "?" if the name is empty.
  String get initials {
    if (displayName.isEmpty) return '?';
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  /// The win rate formatted as a percentage string.
  ///
  /// Example: "75.0%". Returns "0%" if no bets have been placed.
  String get winRateFormatted {
    if (stats.totalBetsPlaced == 0) return '0%';
    return '${winRate.toStringAsFixed(1)}%';
  }
}
