import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/teams/data/datasources/team_remote_datasource.dart';
import 'package:sales_bets/features/teams/data/repositories/team_repository_impl.dart';
import 'package:sales_bets/features/teams/domain/entities/athlete.dart';
import 'package:sales_bets/features/teams/domain/entities/team.dart';
import 'package:sales_bets/features/teams/domain/repositories/team_repository.dart';

/// Provides the Firestore instance used by team-related providers.
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

/// Provides the [TeamRemoteDatasource] backed by Firestore.
final teamRemoteDatasourceProvider = Provider<TeamRemoteDatasource>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return TeamRemoteDatasource(firestore: firestore);
});

/// Provides the [TeamRepository] implementation.
final teamRepositoryProvider = Provider<TeamRepository>((ref) {
  final datasource = ref.watch(teamRemoteDatasourceProvider);
  return TeamRepositoryImpl(remoteDatasource: datasource);
});

/// Watches all active teams in real time.
final teamsProvider = StreamProvider<List<Team>>((ref) {
  final repository = ref.watch(teamRepositoryProvider);
  return repository.watchTeams();
});

/// Watches a single team by ID in real time.
///
/// Usage: `ref.watch(teamDetailProvider('team_id'))`
final teamDetailProvider =
    StreamProvider.family<Team, String>((ref, teamId) {
  final repository = ref.watch(teamRepositoryProvider);
  return repository.watchTeam(teamId);
});

/// Watches athletes, optionally filtered by team ID.
///
/// Pass `null` to watch all athletes, or a team ID to filter.
/// Usage: `ref.watch(athletesProvider(null))` or `ref.watch(athletesProvider('team_id'))`
final athletesProvider =
    StreamProvider.family<List<Athlete>, String?>((ref, teamId) {
  final repository = ref.watch(teamRepositoryProvider);
  return repository.watchAthletes(teamId: teamId);
});

/// Watches a single athlete by ID in real time.
///
/// Usage: `ref.watch(athleteDetailProvider('athlete_id'))`
final athleteDetailProvider =
    StreamProvider.family<Athlete, String>((ref, athleteId) {
  final repository = ref.watch(teamRepositoryProvider);
  return repository.watchAthlete(athleteId);
});
