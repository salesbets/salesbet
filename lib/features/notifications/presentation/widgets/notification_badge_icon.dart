import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/widgets/sb_badge.dart';
import 'package:sales_bets/features/notifications/presentation/providers/notifications_provider.dart';

/// A bell icon with a red badge showing the unread notification count.
///
/// Wraps [SbBadge] around a notification bell icon and binds to
/// [unreadCountProvider] for live updates. The badge automatically
/// hides when the count is 0.
///
/// Usage:
/// ```dart
/// NotificationBadgeIcon(
///   onTap: () => context.pushNamed(RouteNames.notifications),
/// )
/// ```
class NotificationBadgeIcon extends ConsumerWidget {
  const NotificationBadgeIcon({
    super.key,
    this.onTap,
    this.iconColor,
    this.iconSize = 24.0,
  });

  /// Callback when the icon is tapped.
  final VoidCallback? onTap;

  /// Custom color for the bell icon.
  final Color? iconColor;

  /// Size of the bell icon.
  final double iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadCountProvider).value ?? 0;

    return SbBadge(
      count: unreadCount,
      child: IconButton(
        onPressed: onTap,
        icon: Icon(
          Icons.notifications_outlined,
          color: iconColor ?? AppColors.textSecondary,
          size: iconSize,
        ),
        splashRadius: 22,
        tooltip: 'Notifications',
      ),
    );
  }
}
