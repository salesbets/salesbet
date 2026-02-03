import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/features/teams/domain/entities/team.dart';

/// Firestore data model for [TeamStats].
///
/// Handles serialization to/from Firestore document maps.
class TeamStatsModel {
  final int totalChallengesParticipated;
  final int totalChallengesWon;
  final double winRate;
  final int currentRank;
  final double revenueGenerated;
  final int activeChallenges;

  const TeamStatsModel({
    required this.totalChallengesParticipated,
    required this.totalChallengesWon,
    required this.winRate,
    required this.currentRank,
    required this.revenueGenerated,
    required this.activeChallenges,
  });

  factory TeamStatsModel.fromJson(Map<String, dynamic> json) {
    return TeamStatsModel(
      totalChallengesParticipated:
          (json['totalChallengesParticipated'] as num?)?.toInt() ?? 0,
      totalChallengesWon:
          (json['totalChallengesWon'] as num?)?.toInt() ?? 0,
      winRate: (json['winRate'] as num?)?.toDouble() ?? 0.0,
      currentRank: (json['currentRank'] as num?)?.toInt() ?? 0,
      revenueGenerated:
          (json['revenueGenerated'] as num?)?.toDouble() ?? 0.0,
      activeChallenges:
          (json['activeChallenges'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalChallengesParticipated': totalChallengesParticipated,
      'totalChallengesWon': totalChallengesWon,
      'winRate': winRate,
      'currentRank': currentRank,
      'revenueGenerated': revenueGenerated,
      'activeChallenges': activeChallenges,
    };
  }

  TeamStats toEntity() {
    return TeamStats(
      totalChallengesParticipated: totalChallengesParticipated,
      totalChallengesWon: totalChallengesWon,
      winRate: winRate,
      currentRank: currentRank,
      revenueGenerated: revenueGenerated,
      activeChallenges: activeChallenges,
    );
  }

  factory TeamStatsModel.fromEntity(TeamStats stats) {
    return TeamStatsModel(
      totalChallengesParticipated: stats.totalChallengesParticipated,
      totalChallengesWon: stats.totalChallengesWon,
      winRate: stats.winRate,
      currentRank: stats.currentRank,
      revenueGenerated: stats.revenueGenerated,
      activeChallenges: stats.activeChallenges,
    );
  }
}

/// Firestore data model for [Team].
///
/// Converts between Firestore documents and the domain [Team] entity.
/// Handles Firestore-specific types like [Timestamp].
class TeamModel {
  final String id;
  final String name;
  final String shortName;
  final String logoUrl;
  final String? bannerUrl;
  final String description;
  final String category;
  final TeamStatsModel stats;
  final int memberCount;
  final int followerCount;
  final bool isActive;
  final DateTime createdAt;

  const TeamModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.logoUrl,
    this.bannerUrl,
    required this.description,
    required this.category,
    required this.stats,
    required this.memberCount,
    required this.followerCount,
    required this.isActive,
    required this.createdAt,
  });

  factory TeamModel.fromJson(Map<String, dynamic> json, {String? docId}) {
    return TeamModel(
      id: docId ?? json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      shortName: json['shortName'] as String? ?? '',
      logoUrl: json['logoUrl'] as String? ?? '',
      bannerUrl: json['bannerUrl'] as String?,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'sales',
      stats: json['stats'] != null
          ? TeamStatsModel.fromJson(json['stats'] as Map<String, dynamic>)
          : const TeamStatsModel(
              totalChallengesParticipated: 0,
              totalChallengesWon: 0,
              winRate: 0,
              currentRank: 0,
              revenueGenerated: 0,
              activeChallenges: 0,
            ),
      memberCount: (json['memberCount'] as num?)?.toInt() ?? 0,
      followerCount: (json['followerCount'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : json['createdAt'] is String
              ? DateTime.parse(json['createdAt'] as String)
              : DateTime.now(),
    );
  }

  factory TeamModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return TeamModel.fromJson(data, docId: doc.id);
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'shortName': shortName,
      'logoUrl': logoUrl,
      'bannerUrl': bannerUrl,
      'description': description,
      'category': category,
      'stats': stats.toJson(),
      'memberCount': memberCount,
      'followerCount': followerCount,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Team toEntity() {
    return Team(
      id: id,
      name: name,
      shortName: shortName,
      logoUrl: logoUrl,
      bannerUrl: bannerUrl,
      description: description,
      category: category,
      stats: stats.toEntity(),
      memberCount: memberCount,
      followerCount: followerCount,
      isActive: isActive,
      createdAt: createdAt,
    );
  }

  factory TeamModel.fromEntity(Team team) {
    return TeamModel(
      id: team.id,
      name: team.name,
      shortName: team.shortName,
      logoUrl: team.logoUrl,
      bannerUrl: team.bannerUrl,
      description: team.description,
      category: team.category,
      stats: TeamStatsModel.fromEntity(team.stats),
      memberCount: team.memberCount,
      followerCount: team.followerCount,
      isActive: team.isActive,
      createdAt: team.createdAt,
    );
  }
}
