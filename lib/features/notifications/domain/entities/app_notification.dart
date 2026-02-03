import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_notification.freezed.dart';
part 'app_notification.g.dart';

/// An in-app notification delivered to a user.
///
/// Notifications are stored in `users/{uid}/notifications` and can
/// optionally link to a target screen and entity for deep navigation.
@freezed
abstract class AppNotification with _$AppNotification {
  const AppNotification._();

  const factory AppNotification({
    /// Unique identifier for this notification.
    required String id,

    /// Type of notification.
    /// One of: bet_result, stream_live, team_update,
    /// achievement_unlocked, system.
    required String type,

    /// The notification headline.
    required String title,

    /// The notification body text.
    required String body,

    /// Optional image URL (e.g., team logo, event banner).
    String? imageUrl,

    /// Route name to navigate to when tapped.
    String? targetScreen,

    /// ID of the entity on the target screen (event, bet, team, etc.).
    String? targetEntityId,

    /// Whether the user has read this notification.
    @Default(false) bool isRead,

    /// When this notification was created.
    required DateTime createdAt,
  }) = _AppNotification;

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      _$AppNotificationFromJson(json);

  /// Whether this notification is unread.
  bool get isUnread => !isRead;

  /// Whether this notification links to a specific screen.
  bool get isNavigable => targetScreen != null && targetScreen!.isNotEmpty;

  /// Human-readable type label.
  String get typeLabel {
    switch (type) {
      case 'bet_result':
        return 'Bet Result';
      case 'stream_live':
        return 'Stream Live';
      case 'team_update':
        return 'Team Update';
      case 'achievement_unlocked':
        return 'Achievement';
      case 'system':
        return 'System';
      default:
        return type;
    }
  }
}
