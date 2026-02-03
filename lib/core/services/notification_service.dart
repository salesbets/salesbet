import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../constants/firestore_paths.dart';
import '../utils/logger.dart';

/// Manages Firebase Cloud Messaging (FCM) setup.
///
/// Responsibilities:
/// - Request notification permissions from the OS.
/// - Obtain and persist the device FCM token.
/// - Handle foreground messages.
/// - Provide a static handler for background messages.
class NotificationService {
  NotificationService._();

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static StreamSubscription<RemoteMessage>? _foregroundSub;
  static String? _cachedToken;

  /// Initialises the notification pipeline.
  ///
  /// 1. Requests permissions.
  /// 2. Retrieves the FCM token and writes it to the user's Firestore doc.
  /// 3. Subscribes to foreground messages.
  ///
  /// [userId] is required so the token can be persisted under the
  /// correct user document.
  static Future<void> initialize({required String userId}) async {
    await _requestPermissions();
    await _getAndSaveToken(userId);
    _listenToForegroundMessages();
    _listenToTokenRefresh(userId);

    AppLogger.info('NotificationService initialised for user $userId', tag: 'FCM');
  }

  /// Tears down listeners. Call on sign-out.
  static Future<void> dispose() async {
    await _foregroundSub?.cancel();
    _foregroundSub = null;
    _cachedToken = null;
    AppLogger.info('NotificationService disposed.', tag: 'FCM');
  }

  /// The latest device token (may be `null` if not yet fetched).
  static String? get token => _cachedToken;

  // ── Permissions ───────────────────────────────────────────────────────

  static Future<void> _requestPermissions() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    AppLogger.info(
      'Notification permission status: ${settings.authorizationStatus}',
      tag: 'FCM',
    );
  }

  // ── Token management ──────────────────────────────────────────────────

  static Future<void> _getAndSaveToken(String userId) async {
    try {
      final token = await _messaging.getToken();
      if (token == null) {
        AppLogger.warning('FCM token is null.', tag: 'FCM');
        return;
      }

      _cachedToken = token;
      await _saveTokenToFirestore(userId, token);
      AppLogger.debug('FCM token saved.', tag: 'FCM');
    } catch (e, st) {
      AppLogger.error(
        'Failed to get/save FCM token.',
        tag: 'FCM',
        error: e,
        stackTrace: st,
      );
    }
  }

  static void _listenToTokenRefresh(String userId) {
    _messaging.onTokenRefresh.listen((newToken) async {
      _cachedToken = newToken;
      await _saveTokenToFirestore(userId, newToken);
      AppLogger.debug('FCM token refreshed and saved.', tag: 'FCM');
    });
  }

  static Future<void> _saveTokenToFirestore(
    String userId,
    String token,
  ) async {
    try {
      await FirebaseFirestore.instance
          .doc(FirestorePaths.userDoc(userId))
          .set(
        {
          'fcmTokens': FieldValue.arrayUnion([token]),
          'lastTokenUpdate': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e, st) {
      AppLogger.error(
        'Failed to persist FCM token to Firestore.',
        tag: 'FCM',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Removes the current device token from the user's Firestore record.
  /// Call this during sign-out so the user stops receiving push on
  /// this device.
  static Future<void> removeToken(String userId) async {
    if (_cachedToken == null) return;

    try {
      await FirebaseFirestore.instance
          .doc(FirestorePaths.userDoc(userId))
          .update({
        'fcmTokens': FieldValue.arrayRemove([_cachedToken]),
      });
      AppLogger.debug('FCM token removed from Firestore.', tag: 'FCM');
    } catch (e, st) {
      AppLogger.error(
        'Failed to remove FCM token from Firestore.',
        tag: 'FCM',
        error: e,
        stackTrace: st,
      );
    }
  }

  // ── Foreground messages ───────────────────────────────────────────────

  static void _listenToForegroundMessages() {
    _foregroundSub?.cancel();
    _foregroundSub = FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
  }

  static void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    AppLogger.info(
      'Foreground notification: ${notification.title}',
      tag: 'FCM',
    );

    // Foreground notifications are not automatically shown on Android.
    // In a production app you would use flutter_local_notifications here
    // to display a heads-up notification. The data payload is available
    // in message.data for in-app handling.
    _onForegroundMessage?.call(message);
  }

  /// Optional callback that features can register to react to foreground
  /// messages (e.g. showing an in-app banner).
  static void Function(RemoteMessage)? _onForegroundMessage;

  /// Registers a listener that fires whenever a notification arrives while
  /// the app is in the foreground.
  static void setForegroundHandler(void Function(RemoteMessage) handler) {
    _onForegroundMessage = handler;
  }

  // ── Background handler ────────────────────────────────────────────────

  /// Top-level function required by Firebase Messaging for background
  /// message handling. Must be a top-level or static function.
  ///
  /// Register in `main()`:
  /// ```dart
  /// FirebaseMessaging.onBackgroundMessage(NotificationService.backgroundHandler);
  /// ```
  @pragma('vm:entry-point')
  static Future<void> backgroundHandler(RemoteMessage message) async {
    // Background messages are handled automatically on both platforms.
    // Add custom processing here if needed (e.g. updating a local DB).
    debugPrint('Background message: ${message.messageId}');
  }

  // ── Topic subscriptions ───────────────────────────────────────────────

  /// Subscribes the device to a named FCM topic.
  static Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      AppLogger.debug('Subscribed to topic: $topic', tag: 'FCM');
    } catch (e) {
      AppLogger.warning('Failed to subscribe to topic: $topic', tag: 'FCM', error: e);
    }
  }

  /// Unsubscribes the device from a named FCM topic.
  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      AppLogger.debug('Unsubscribed from topic: $topic', tag: 'FCM');
    } catch (e) {
      AppLogger.warning('Failed to unsubscribe from topic: $topic', tag: 'FCM', error: e);
    }
  }
}
