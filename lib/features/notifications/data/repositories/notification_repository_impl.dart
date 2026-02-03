import 'package:sales_bets/features/notifications/data/datasources/notification_remote_datasource.dart';
import 'package:sales_bets/features/notifications/domain/entities/app_notification.dart';
import 'package:sales_bets/features/notifications/domain/repositories/notification_repository.dart';

/// Concrete [NotificationRepository] implementation.
///
/// Delegates all work to [NotificationRemoteDataSource].
class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this._dataSource);

  final NotificationRemoteDataSource _dataSource;

  @override
  Stream<List<AppNotification>> watchNotifications(String userId) {
    return _dataSource.watchNotifications(userId);
  }

  @override
  Stream<int> watchUnreadCount(String userId) {
    return _dataSource.watchUnreadCount(userId);
  }

  @override
  Future<void> markAsRead(String userId, String notificationId) async {
    await _dataSource.markAsRead(userId, notificationId);
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    await _dataSource.markAllAsRead(userId);
  }
}
