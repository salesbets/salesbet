import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/features/notifications/domain/entities/app_notification.dart';

/// A list tile for displaying a single notification.
///
/// Icon varies by type:
/// - bet_result: trophy
/// - stream_live: play circle
/// - team_update: groups
/// - achievement_unlocked: star
/// - system: info
///
/// Unread notifications have a blue indicator dot.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    this.onTap,
  });

  /// The notification to display.
  final AppNotification notification;

  /// Callback when the tile is tapped.
  final VoidCallback? onTap;

  /// Returns the appropriate icon for the notification type.
  IconData get _icon {
    switch (notification.type) {
      case 'bet_result':
        return Icons.emoji_events_rounded;
      case 'stream_live':
        return Icons.play_circle_rounded;
      case 'team_update':
        return Icons.groups_rounded;
      case 'achievement_unlocked':
        return Icons.star_rounded;
      case 'system':
        return Icons.info_outline_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  /// Returns the icon color based on notification type.
  Color get _iconColor {
    switch (notification.type) {
      case 'bet_result':
        return AppColors.gold;
      case 'stream_live':
        return AppColors.live;
      case 'team_update':
        return AppColors.primary;
      case 'achievement_unlocked':
        return AppColors.accent;
      case 'system':
        return AppColors.info;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeAgoText = timeago.format(notification.createdAt);

    return Material(
      color: notification.isUnread
          ? AppColors.primary.withValues(alpha: 0.03)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Leading icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _icon,
                  color: _iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      notification.title,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: notification.isUnread
                            ? FontWeight.w600
                            : FontWeight.w500,
                        height: 1.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),

                    // Body preview
                    Text(
                      notification.body,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Time ago
                    Text(
                      timeAgoText,
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),

              // Unread indicator
              if (notification.isUnread)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 4),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.info,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.info.withValues(alpha: 0.4),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
