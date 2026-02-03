import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/features/achievements/domain/entities/achievement.dart';

/// Firestore data model for [Achievement].
///
/// Handles serialisation between Firestore documents and the domain
/// entity, including [Timestamp] <-> [DateTime] conversion. The
/// computed per-user fields ([isUnlocked], [unlockedAt], [progress])
/// default to their base values and are populated later at the
/// provider layer by merging with user-specific unlock data.
class AchievementModel {
  AchievementModel._();

  // ── Deserialisation ─────────────────────────────────────────────────────

  /// Creates an [Achievement] from a raw JSON / Firestore map.
  static Achievement fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      iconName: json['iconName'] as String? ?? 'emoji_events',
      category: json['category'] as String? ?? 'milestone',
      criteriaType: json['criteriaType'] as String? ?? 'bets_placed',
      criteriaThreshold:
          (json['criteriaThreshold'] as num?)?.toInt() ?? 1,
      rewardCredits: (json['rewardCredits'] as num?)?.toInt() ?? 0,
      rarity: json['rarity'] as String? ?? 'common',
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      unlockedAt: _parseDateTime(json['unlockedAt']),
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Creates an [Achievement] from a Firestore [DocumentSnapshot].
  ///
  /// Merges the document ID into the data map so the domain entity
  /// always has a valid id regardless of whether the `id` field exists
  /// in the document body.
  static Achievement fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    data['id'] = doc.id;
    return fromJson(data);
  }

  // ── Serialisation ───────────────────────────────────────────────────────

  /// Converts an [Achievement] to a Firestore-writable map.
  ///
  /// Excludes computed fields ([isUnlocked], [unlockedAt], [progress])
  /// since those are per-user and stored in the user's subcollection.
  static Map<String, dynamic> toJson(Achievement achievement) {
    return {
      'title': achievement.title,
      'description': achievement.description,
      'iconName': achievement.iconName,
      'category': achievement.category,
      'criteriaType': achievement.criteriaType,
      'criteriaThreshold': achievement.criteriaThreshold,
      'rewardCredits': achievement.rewardCredits,
      'rarity': achievement.rarity,
      'sortOrder': achievement.sortOrder,
    };
  }

  // ── Private helpers ────────────────────────────────────────────────────

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
