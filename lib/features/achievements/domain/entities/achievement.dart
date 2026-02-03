/// Domain entity representing a single achievement in the Sales Bets app.
///
/// Achievements are earned by completing specific criteria such as placing
/// bets, winning streaks, following teams, or watching streams. Each
/// achievement belongs to a [category] and has a [rarity] that determines
/// its visual treatment and reward value.
///
/// The [isUnlocked] / [progress] fields are populated by merging the
/// global achievement definition with the user's personal progress at the
/// provider layer.
class Achievement {
  /// Unique identifier (Firestore document ID).
  final String id;

  /// Human-readable title, e.g. "First Bet".
  final String title;

  /// Short description of how to earn the achievement.
  final String description;

  /// Material icon name used to display the achievement graphic.
  final String iconName;

  /// Grouping category: `betting`, `social`, `streak`, or `milestone`.
  final String category;

  /// The metric that is tracked to determine progress:
  /// `bets_placed`, `bets_won`, `credits_earned`, `streak`,
  /// `streams_watched`, `teams_followed`.
  final String criteriaType;

  /// The target value the user must reach to unlock the achievement.
  final int criteriaThreshold;

  /// Number of credits awarded when the achievement is unlocked.
  final int rewardCredits;

  /// Visual rarity tier: `common`, `uncommon`, `rare`, `epic`, `legendary`.
  final String rarity;

  /// Display order within a category (lower = first).
  final int sortOrder;

  /// Whether the current user has unlocked this achievement.
  final bool isUnlocked;

  /// The moment the user unlocked this achievement.
  final DateTime? unlockedAt;

  /// Current progress toward the threshold as a fraction from 0.0 to 1.0.
  final double progress;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.category,
    required this.criteriaType,
    required this.criteriaThreshold,
    required this.rewardCredits,
    required this.rarity,
    required this.sortOrder,
    this.isUnlocked = false,
    this.unlockedAt,
    this.progress = 0.0,
  });

  /// Creates a copy of this achievement with the given fields replaced.
  Achievement copyWith({
    bool? isUnlocked,
    DateTime? unlockedAt,
    double? progress,
  }) {
    return Achievement(
      id: id,
      title: title,
      description: description,
      iconName: iconName,
      category: category,
      criteriaType: criteriaType,
      criteriaThreshold: criteriaThreshold,
      rewardCredits: rewardCredits,
      rarity: rarity,
      sortOrder: sortOrder,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      progress: progress ?? this.progress,
    );
  }

  /// Human-readable category label.
  String get categoryLabel {
    switch (category) {
      case 'betting':
        return 'Betting';
      case 'social':
        return 'Social';
      case 'streak':
        return 'Streak';
      case 'milestone':
        return 'Milestone';
      default:
        return category;
    }
  }

  /// Human-readable rarity label.
  String get rarityLabel {
    switch (rarity) {
      case 'common':
        return 'Common';
      case 'uncommon':
        return 'Uncommon';
      case 'rare':
        return 'Rare';
      case 'epic':
        return 'Epic';
      case 'legendary':
        return 'Legendary';
      default:
        return rarity;
    }
  }

  /// Progress as a formatted fraction string (e.g., "3/10").
  String progressFraction(int currentValue) {
    return '$currentValue/$criteriaThreshold';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Achievement &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'Achievement(id: $id, title: $title, unlocked: $isUnlocked)';
}
