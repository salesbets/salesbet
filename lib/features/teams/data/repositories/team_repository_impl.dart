import 'package:sales_bets/features/teams/data/datasources/team_remote_datasource.dart';
import 'package:sales_bets/features/teams/domain/entities/athlete.dart';
import 'package:sales_bets/features/teams/domain/entities/team.dart';
import 'package:sales_bets/features/teams/domain/repositories/team_repository.dart';

/// Concrete implementation of [TeamRepository] backed by Firestore.
///
/// Delegates all data operations to [TeamRemoteDatasource] and maps
/// data models to domain entities.
class TeamRepositoryImpl implements TeamRepository {
  final TeamRemoteDatasource _remoteDatasource;

  TeamRepositoryImpl({required TeamRemoteDatasource remoteDatasource})
      : _remoteDatasource = remoteDatasource;

  @override
  Stream<List<Team>> watchTeams() {
    return _remoteDatasource
        .watchTeams()
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Stream<Team> watchTeam(String teamId) {
    return _remoteDatasource
        .watchTeam(teamId)
        .map((model) => model.toEntity());
  }

  @override
  Stream<List<Athlete>> watchAthletes({String? teamId}) {
    return _remoteDatasource
        .watchAthletes(teamId: teamId)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Stream<Athlete> watchAthlete(String athleteId) {
    return _remoteDatasource
        .watchAthlete(athleteId)
        .map((model) => model.toEntity());
  }

  @override
  Future<void> followTeam(String userId, String teamId) {
    return _remoteDatasource.followTeam(userId, teamId);
  }

  @override
  Future<void> unfollowTeam(String userId, String teamId) {
    return _remoteDatasource.unfollowTeam(userId, teamId);
  }

  @override
  Stream<List<Team>> watchLeaderboard(String sortBy) {
    return _remoteDatasource
        .watchLeaderboard(sortBy)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }
}
