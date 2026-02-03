import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/widgets/sb_badge.dart';
import 'package:sales_bets/core/widgets/sb_credit_display.dart';

/// Custom AppBar for the Sales Bets app.
///
/// Provides a consistent top bar with optional credit display,
/// notification bell with badge, and custom actions.
class SbAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const SbAppBar({
    super.key,
    required this.title,
    this.showCredits = true,
    this.showNotifications = true,
    this.actions,
    this.leading,
    this.creditBalance,
    this.notificationCount = 0,
    this.onNotificationTap,
    this.centerTitle = false,
    this.elevation = 0,
  });

  /// The title displayed in the app bar.
  final String title;

  /// Whether to show the credit display in the center.
  final bool showCredits;

  /// Whether to show the notification bell icon.
  final bool showNotifications;

  /// Additional action widgets to display on the right.
  final List<Widget>? actions;

  /// Custom leading widget (overrides default back button).
  final Widget? leading;

  /// Current credit balance to display.
  final int? creditBalance;

  /// Number of unread notifications for the badge.
  final int notificationCount;

  /// Callback when the notification bell is tapped.
  final VoidCallback? onNotificationTap;

  /// Whether to center the title.
  final bool centerTitle;

  /// Elevation of the app bar.
  final double elevation;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: elevation,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: leading,
      centerTitle: showCredits || centerTitle,
      title: showCredits && creditBalance != null
          ? SbCreditDisplay(
              balance: creditBalance!,
              size: SbCreditDisplaySize.small,
            )
          : Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
      actions: _buildActions(),
      iconTheme: const IconThemeData(
        color: AppColors.textPrimary,
      ),
    );
  }

  List<Widget> _buildActions() {
    final allActions = <Widget>[];

    if (actions != null) {
      allActions.addAll(actions!);
    }

    if (showNotifications) {
      allActions.add(
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: SbBadge(
            count: notificationCount,
            child: IconButton(
              onPressed: onNotificationTap,
              icon: const Icon(
                Icons.notifications_outlined,
                color: AppColors.textSecondary,
                size: 24,
              ),
              splashRadius: 22,
              tooltip: 'Notifications',
            ),
          ),
        ),
      );
    }

    return allActions;
  }
}
