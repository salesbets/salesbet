import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/core/constants/firestore_paths.dart';
import 'package:sales_bets/features/notifications/data/models/notification_model.dart';
import 'package:sales_bets/features/notifications/domain/entities/app_notification.dart';

/// Low-level data source for notification operations.
///
/// Communicates with Cloud Firestore on the
/// `users/{uid}/notifications` subcollection.
class NotificationRemoteDataSource {
  NotificationRemoteDataSource({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // ── Watch notifications ────────────────────────────────────────────────

  /// Watches all notifications ordered by creation time (newest first).
  Stream<List<AppNotification>> watchNotifications(String userId) {
    return _firestore
        .collection(FirestorePaths.userNotifications(userId))
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => NotificationModel.fromFirestore(doc))
          .toList();
    });
  }

  // ── Watch unread count ─────────────────────────────────────────────────

  /// Watches the number of unread notifications.
  ///
  /// Uses a Firestore query on `isRead == false` and counts the
  /// resulting documents.
  Stream<int> watchUnreadCount(String userId) {
    return _firestore
        .collection(FirestorePaths.userNotifications(userId))
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  // ── Mark as read ───────────────────────────────────────────────────────

  /// Marks a single notification as read.
  Future<void> markAsRead(String userId, String notificationId) async {
    await _firestore
        .doc(FirestorePaths.notificationDoc(userId, notificationId))
        .update({'isRead': true});
  }

  // ── Mark all as read ───────────────────────────────────────────────────

  /// Marks all unread notifications as read using a batched write.
  Future<void> markAllAsRead(String userId) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.userNotifications(userId))
        .where('isRead', isEqualTo: false)
        .get();

    if (snapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}
