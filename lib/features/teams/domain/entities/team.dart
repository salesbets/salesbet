import 'package:freezed_annotation/freezed_annotation.dart';

part 'team.freezed.dart';
part 'team.g.dart';

/// Statistics tracked for a team across all challenges.
@freezed
abstract class TeamStats with _$TeamStats {
  const factory TeamStats({
    /// Total number of challenges this team has participated in.
    @Default(0) int totalChallengesParticipated,

    /// Total number of challenges this team has won.
    @Default(0) int totalChallengesWon,

    /// Calculated win rate as a percentage (0.0 - 100.0).
    @Default(0.0) double winRate,

    /// Current rank on the global leaderboard.
    @Default(0) int currentRank,

    /// Total revenue generated across all challenges.
    @Default(0.0) double revenueGenerated,

    /// Number of currently active challenges.
    @Default(0) int activeChallenges,
  }) = _TeamStats;

  factory TeamStats.fromJson(Map<String, dynamic> json) =>
      _$TeamStatsFromJson(json);
}

/// Core domain entity representing a team in Sales Bets.
///
/// Teams are groups of sales athletes that participate in challenges.
/// Users can follow teams and place bets on their performance.
@freezed
abstract class Team with _$Team {
  const Team._();

  const factory Team({
    /// Unique identifier for this team.
    required String id,

    /// Full display name of the team.
    required String name,

    /// Abbreviated team name (e.g. "ENG", "MKT").
    required String shortName,

    /// URL to the team's logo image.
    required String logoUrl,

    /// Optional banner/hero image URL for the team profile.
    String? bannerUrl,

    /// Description of the team and their focus.
    required String description,

    /// Team category: sales, marketing, engineering, support, or product.
    required String category,

    /// Aggregated performance statistics.
    @Default(TeamStats()) TeamStats stats,

    /// Number of athletes currently on this team.
    @Default(0) int memberCount,

    /// Number of users following this team.
    @Default(0) int followerCount,

    /// Whether this team is currently active and participating.
    @Default(true) bool isActive,

    /// When this team was created.
    required DateTime createdAt,
  }) = _Team;

  factory Team.fromJson(Map<String, dynamic> json) => _$TeamFromJson(json);

  /// Human-readable category label.
  String get categoryLabel {
    switch (category) {
      case 'sales':
        return 'Sales';
      case 'marketing':
        return 'Marketing';
      case 'engineering':
        return 'Engineering';
      case 'support':
        return 'Support';
      case 'product':
        return 'Product';
      default:
        return category;
    }
  }

  /// Whether the team has any active challenges right now.
  bool get hasActiveChallenges => stats.activeChallenges > 0;

  /// Formatted win rate string (e.g. "75.0%").
  String get formattedWinRate => '${stats.winRate.toStringAsFixed(1)}%';
}
