import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';
import 'package:sales_bets/features/notifications/data/datasources/notification_remote_datasource.dart';
import 'package:sales_bets/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:sales_bets/features/notifications/domain/entities/app_notification.dart';
import 'package:sales_bets/features/notifications/domain/repositories/notification_repository.dart';

// ── Data source ──────────────────────────────────────────────────────────────

/// Provides the [NotificationRemoteDataSource] singleton.
final notificationRemoteDataSourceProvider =
    Provider<NotificationRemoteDataSource>((ref) {
  return NotificationRemoteDataSource();
});

// ── Repository ───────────────────────────────────────────────────────────────

/// Provides the [NotificationRepository] implementation.
final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) {
  final dataSource = ref.watch(notificationRemoteDataSourceProvider);
  return NotificationRepositoryImpl(dataSource);
});

// ── Notifications stream ─────────────────────────────────────────────────────

/// Watches all notifications for the current user.
///
/// Returns an empty list when not authenticated.
final notificationsProvider =
    StreamProvider<List<AppNotification>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value([]);

  final repository = ref.watch(notificationRepositoryProvider);
  return repository.watchNotifications(userId);
});

// ── Unread count stream ──────────────────────────────────────────────────────

/// Watches the number of unread notifications for the current user.
///
/// Returns 0 when not authenticated.
final unreadCountProvider = StreamProvider<int>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(0);

  final repository = ref.watch(notificationRepositoryProvider);
  return repository.watchUnreadCount(userId);
});
