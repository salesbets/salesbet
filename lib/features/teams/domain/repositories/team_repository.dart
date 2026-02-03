import 'package:sales_bets/features/teams/domain/entities/athlete.dart';
import 'package:sales_bets/features/teams/domain/entities/team.dart';

/// Abstract repository defining the contract for team-related data operations.
///
/// This interface decouples the domain layer from the data layer,
/// allowing for easy testing and swapping of data sources.
abstract class TeamRepository {
  /// Watches all active teams in real time.
  ///
  /// Returns a stream that emits the current list of teams whenever
  /// any team document changes in Firestore.
  Stream<List<Team>> watchTeams();

  /// Watches a single team by [teamId] in real time.
  ///
  /// Throws if the team does not exist.
  Stream<Team> watchTeam(String teamId);

  /// Watches athletes, optionally filtered by [teamId].
  ///
  /// If [teamId] is null, returns all active athletes.
  /// If [teamId] is provided, returns only athletes belonging to that team.
  Stream<List<Athlete>> watchAthletes({String? teamId});

  /// Watches a single athlete by [athleteId] in real time.
  ///
  /// Throws if the athlete does not exist.
  Stream<Athlete> watchAthlete(String athleteId);

  /// Marks a team as followed by the given user.
  ///
  /// Updates the user's preferences document and increments
  /// the team's follower count atomically.
  Future<void> followTeam(String userId, String teamId);

  /// Removes a follow relationship between a user and team.
  ///
  /// Updates the user's preferences document and decrements
  /// the team's follower count atomically.
  Future<void> unfollowTeam(String userId, String teamId);

  /// Watches the team leaderboard sorted by the given field.
  ///
  /// [sortBy] can be: 'wins', 'revenue', or 'winRate'.
  Stream<List<Team>> watchLeaderboard(String sortBy);
}
