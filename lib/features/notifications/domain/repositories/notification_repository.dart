import 'package:sales_bets/features/notifications/domain/entities/app_notification.dart';

/// Contract for notification data access.
///
/// All notification documents live in `users/{uid}/notifications`.
abstract class NotificationRepository {
  /// Watches all notifications for a user.
  ///
  /// Ordered by [createdAt] descending (newest first).
  Stream<List<AppNotification>> watchNotifications(String userId);

  /// Watches the count of unread notifications.
  ///
  /// This is a derived stream that counts notifications where
  /// `isRead == false`.
  Stream<int> watchUnreadCount(String userId);

  /// Marks a single notification as read.
  Future<void> markAsRead(String userId, String notificationId);

  /// Marks all notifications as read for the given user.
  Future<void> markAllAsRead(String userId);
}
