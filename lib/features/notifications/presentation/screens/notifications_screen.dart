import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/core/widgets/sb_loading.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';
import 'package:sales_bets/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:sales_bets/features/notifications/presentation/widgets/notification_tile.dart';

/// Screen displaying all notifications for the current user.
///
/// Features:
/// - "Mark All as Read" button in the app bar.
/// - Scrollable list of [NotificationTile] widgets.
/// - Tapping a notification marks it as read and navigates to target.
/// - Empty state when no notifications exist.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);
    final userId = ref.watch(currentUserIdProvider);
    final unreadCount = ref.watch(unreadCountProvider).value ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () => _markAllAsRead(ref, userId),
              child: const Text(
                'Mark All Read',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return _EmptyNotifications();
          }

          return ListView.separated(
            padding: const EdgeInsets.only(bottom: 32),
            itemCount: notifications.length,
            separatorBuilder: (_, __) => const Divider(
              color: AppColors.divider,
              height: 1,
              indent: 70,
            ),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return NotificationTile(
                notification: notification,
                onTap: () => _handleNotificationTap(
                  context,
                  ref,
                  userId,
                  notification.id,
                  notification.targetScreen,
                  notification.targetEntityId,
                ),
              );
            },
          );
        },
        loading: () => const SbLoading(
          message: 'Loading notifications...',
        ),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.error,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  'Failed to load notifications',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Marks all notifications as read.
  Future<void> _markAllAsRead(WidgetRef ref, String? userId) async {
    if (userId == null) return;
    final repository = ref.read(notificationRepositoryProvider);
    await repository.markAllAsRead(userId);
  }

  /// Handles tapping a notification: marks it as read and navigates
  /// to the target screen if available.
  Future<void> _handleNotificationTap(
    BuildContext context,
    WidgetRef ref,
    String? userId,
    String notificationId,
    String? targetScreen,
    String? targetEntityId,
  ) async {
    if (userId == null) return;

    // Mark as read.
    final repository = ref.read(notificationRepositoryProvider);
    await repository.markAsRead(userId, notificationId);

    // Navigate to target screen if available.
    if (targetScreen != null && targetScreen.isNotEmpty && context.mounted) {
      if (targetEntityId != null && targetEntityId.isNotEmpty) {
        context.pushNamed(
          targetScreen,
          pathParameters: {'id': targetEntityId},
        );
      } else {
        context.pushNamed(targetScreen);
      }
    }
  }
}

/// Empty state for the notifications screen.
class _EmptyNotifications extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_off_outlined,
                color: AppColors.textTertiary,
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No notifications yet',
              style: AppTextStyles.heading4.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We\'ll notify you about bet results, live streams, and achievements.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
