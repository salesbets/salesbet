import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/features/notifications/domain/entities/app_notification.dart';

/// Firestore data model for [AppNotification].
///
/// Handles serialisation between Firestore documents and the domain
/// entity, including [Timestamp] <-> [DateTime] conversion.
class NotificationModel {
  NotificationModel._();

  /// Creates an [AppNotification] from a raw JSON / Firestore map.
  static AppNotification fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? 'system',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      targetScreen: json['targetScreen'] as String?,
      targetEntityId: json['targetEntityId'] as String?,
      isRead: json['isRead'] as bool? ?? false,
      createdAt: _parseDateTime(json['createdAt']),
    );
  }

  /// Creates an [AppNotification] from a Firestore [DocumentSnapshot].
  static AppNotification fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    data['id'] = doc.id;
    return fromJson(data);
  }

  /// Converts an [AppNotification] to a Firestore-writable map.
  static Map<String, dynamic> toJson(AppNotification notification) {
    return {
      'type': notification.type,
      'title': notification.title,
      'body': notification.body,
      'imageUrl': notification.imageUrl,
      'targetScreen': notification.targetScreen,
      'targetEntityId': notification.targetEntityId,
      'isRead': notification.isRead,
      'createdAt': Timestamp.fromDate(notification.createdAt),
    };
  }

  /// Creates a Firestore-writable map with server timestamp.
  static Map<String, dynamic> toJsonForCreate(AppNotification notification) {
    return {
      'type': notification.type,
      'title': notification.title,
      'body': notification.body,
      'imageUrl': notification.imageUrl,
      'targetScreen': notification.targetScreen,
      'targetEntityId': notification.targetEntityId,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  // ── Private helpers ──────────────────────────────────────────────────────

  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
