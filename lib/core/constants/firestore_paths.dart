/// Firestore collection and document path constants.
///
/// All path strings are centralised here so that typos are caught at
/// compile-time and refactors only need to touch one file.
class FirestorePaths {
  FirestorePaths._();

  // ── Top-level collections ─────────────────────────────────────────────
  static const String users = 'users';
  static const String wallets = 'wallets';
  static const String teams = 'teams';
  static const String athletes = 'athletes';
  static const String events = 'events';
  static const String bets = 'bets';
  static const String streams = 'streams';
  static const String achievements = 'achievements';
  static const String leaderboard = 'leaderboard';
  static const String appConfig = 'app_config';

  // ── Subcollections ────────────────────────────────────────────────────
  static const String transactions = 'transactions';
  static const String messages = 'messages';
  static const String userAchievements = 'user_achievements';
  static const String notifications = 'notifications';
  static const String participants = 'participants';
  static const String comments = 'comments';

  // ── Document helpers ──────────────────────────────────────────────────

  /// Path to a single user document: `users/{uid}`
  static String userDoc(String uid) => '$users/$uid';

  /// Path to a single wallet document: `wallets/{uid}`
  static String walletDoc(String uid) => '$wallets/$uid';

  /// Path to the transactions subcollection under a wallet:
  /// `wallets/{uid}/transactions`
  static String walletTransactions(String uid) =>
      '$wallets/$uid/$transactions';

  /// Path to a single transaction document:
  /// `wallets/{uid}/transactions/{txnId}`
  static String transactionDoc(String uid, String txnId) =>
      '$wallets/$uid/$transactions/$txnId';

  /// Path to a single team document: `teams/{teamId}`
  static String teamDoc(String teamId) => '$teams/$teamId';

  /// Path to a single athlete document: `athletes/{athleteId}`
  static String athleteDoc(String athleteId) => '$athletes/$athleteId';

  /// Path to a single event document: `events/{eventId}`
  static String eventDoc(String eventId) => '$events/$eventId';

  /// Path to a single bet document: `bets/{betId}`
  static String betDoc(String betId) => '$bets/$betId';

  /// Path to a single stream document: `streams/{streamId}`
  static String streamDoc(String streamId) => '$streams/$streamId';

  /// Path to the messages subcollection under a stream:
  /// `streams/{streamId}/messages`
  static String streamMessages(String streamId) =>
      '$streams/$streamId/$messages';

  /// Path to a single message document:
  /// `streams/{streamId}/messages/{messageId}`
  static String messageDoc(String streamId, String messageId) =>
      '$streams/$streamId/$messages/$messageId';

  /// Path to a single achievement document: `achievements/{achievementId}`
  static String achievementDoc(String achievementId) =>
      '$achievements/$achievementId';

  /// Path to the user_achievements subcollection under a user:
  /// `users/{uid}/user_achievements`
  static String userAchievementsSub(String uid) =>
      '$users/$uid/$userAchievements';

  /// Path to a single user achievement document:
  /// `users/{uid}/user_achievements/{achievementId}`
  static String userAchievementDoc(String uid, String achievementId) =>
      '$users/$uid/$userAchievements/$achievementId';

  /// Path to the notifications subcollection under a user:
  /// `users/{uid}/notifications`
  static String userNotifications(String uid) =>
      '$users/$uid/$notifications';

  /// Path to a single notification document:
  /// `users/{uid}/notifications/{notificationId}`
  static String notificationDoc(String uid, String notificationId) =>
      '$users/$uid/$notifications/$notificationId';

  /// Path to the participants subcollection under an event:
  /// `events/{eventId}/participants`
  static String eventParticipants(String eventId) =>
      '$events/$eventId/$participants';

  /// Path to the comments subcollection under an event:
  /// `events/{eventId}/comments`
  static String eventComments(String eventId) =>
      '$events/$eventId/$comments';

  /// Path to the app configuration singleton document.
  static String get appConfigDoc => '$appConfig/settings';
}
