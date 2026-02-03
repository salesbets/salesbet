import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/features/teams/domain/entities/athlete.dart';

/// Firestore data model for [AthleteStats].
///
/// Handles serialization to/from Firestore document maps.
class AthleteStatsModel {
  final int challengesParticipated;
  final int challengesWon;
  final double winRate;
  final double totalRevenueGenerated;
  final double averageDealSize;
  final int currentStreak;
  final int ranking;

  const AthleteStatsModel({
    required this.challengesParticipated,
    required this.challengesWon,
    required this.winRate,
    required this.totalRevenueGenerated,
    required this.averageDealSize,
    required this.currentStreak,
    required this.ranking,
  });

  factory AthleteStatsModel.fromJson(Map<String, dynamic> json) {
    return AthleteStatsModel(
      challengesParticipated:
          (json['challengesParticipated'] as num?)?.toInt() ?? 0,
      challengesWon: (json['challengesWon'] as num?)?.toInt() ?? 0,
      winRate: (json['winRate'] as num?)?.toDouble() ?? 0.0,
      totalRevenueGenerated:
          (json['totalRevenueGenerated'] as num?)?.toDouble() ?? 0.0,
      averageDealSize:
          (json['averageDealSize'] as num?)?.toDouble() ?? 0.0,
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      ranking: (json['ranking'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'challengesParticipated': challengesParticipated,
      'challengesWon': challengesWon,
      'winRate': winRate,
      'totalRevenueGenerated': totalRevenueGenerated,
      'averageDealSize': averageDealSize,
      'currentStreak': currentStreak,
      'ranking': ranking,
    };
  }

  AthleteStats toEntity() {
    return AthleteStats(
      challengesParticipated: challengesParticipated,
      challengesWon: challengesWon,
      winRate: winRate,
      totalRevenueGenerated: totalRevenueGenerated,
      averageDealSize: averageDealSize,
      currentStreak: currentStreak,
      ranking: ranking,
    );
  }

  factory AthleteStatsModel.fromEntity(AthleteStats stats) {
    return AthleteStatsModel(
      challengesParticipated: stats.challengesParticipated,
      challengesWon: stats.challengesWon,
      winRate: stats.winRate,
      totalRevenueGenerated: stats.totalRevenueGenerated,
      averageDealSize: stats.averageDealSize,
      currentStreak: stats.currentStreak,
      ranking: stats.ranking,
    );
  }
}

/// Firestore data model for [Athlete].
///
/// Converts between Firestore documents and the domain [Athlete] entity.
/// Handles Firestore-specific types like [Timestamp].
class AthleteModel {
  final String id;
  final String name;
  final String title;
  final String photoUrl;
  final String teamId;
  final String teamName;
  final String? bio;
  final AthleteStatsModel stats;
  final List<String> specialties;
  final bool isActive;
  final DateTime createdAt;

  const AthleteModel({
    required this.id,
    required this.name,
    required this.title,
    required this.photoUrl,
    required this.teamId,
    required this.teamName,
    this.bio,
    required this.stats,
    required this.specialties,
    required this.isActive,
    required this.createdAt,
  });

  factory AthleteModel.fromJson(Map<String, dynamic> json, {String? docId}) {
    return AthleteModel(
      id: docId ?? json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      title: json['title'] as String? ?? '',
      photoUrl: json['photoUrl'] as String? ?? '',
      teamId: json['teamId'] as String? ?? '',
      teamName: json['teamName'] as String? ?? '',
      bio: json['bio'] as String?,
      stats: json['stats'] != null
          ? AthleteStatsModel.fromJson(json['stats'] as Map<String, dynamic>)
          : const AthleteStatsModel(
              challengesParticipated: 0,
              challengesWon: 0,
              winRate: 0,
              totalRevenueGenerated: 0,
              averageDealSize: 0,
              currentStreak: 0,
              ranking: 0,
            ),
      specialties: (json['specialties'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : json['createdAt'] is String
              ? DateTime.parse(json['createdAt'] as String)
              : DateTime.now(),
    );
  }

  factory AthleteModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AthleteModel.fromJson(data, docId: doc.id);
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'title': title,
      'photoUrl': photoUrl,
      'teamId': teamId,
      'teamName': teamName,
      'bio': bio,
      'stats': stats.toJson(),
      'specialties': specialties,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Athlete toEntity() {
    return Athlete(
      id: id,
      name: name,
      title: title,
      photoUrl: photoUrl,
      teamId: teamId,
      teamName: teamName,
      bio: bio,
      stats: stats.toEntity(),
      specialties: specialties,
      isActive: isActive,
      createdAt: createdAt,
    );
  }

  factory AthleteModel.fromEntity(Athlete athlete) {
    return AthleteModel(
      id: athlete.id,
      name: athlete.name,
      title: athlete.title,
      photoUrl: athlete.photoUrl,
      teamId: athlete.teamId,
      teamName: athlete.teamName,
      bio: athlete.bio,
      stats: AthleteStatsModel.fromEntity(athlete.stats),
      specialties: athlete.specialties,
      isActive: athlete.isActive,
      createdAt: athlete.createdAt,
    );
  }
}
