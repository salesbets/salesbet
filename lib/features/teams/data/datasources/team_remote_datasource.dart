import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/core/constants/firestore_paths.dart';
import 'package:sales_bets/features/teams/data/models/athlete_model.dart';
import 'package:sales_bets/features/teams/data/models/team_model.dart';

/// Remote data source for team and athlete data from Cloud Firestore.
///
/// Encapsulates all Firestore queries related to teams and athletes,
/// providing a clean API for the repository layer.
class TeamRemoteDatasource {
  final FirebaseFirestore _firestore;

  TeamRemoteDatasource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  /// Returns a reference to the teams collection.
  CollectionReference<Map<String, dynamic>> get _teamsRef =>
      _firestore.collection(FirestorePaths.teams);

  /// Returns a reference to the athletes collection.
  CollectionReference<Map<String, dynamic>> get _athletesRef =>
      _firestore.collection(FirestorePaths.athletes);

  /// Returns a reference to the users collection.
  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection(FirestorePaths.users);

  /// Watches all active teams, ordered by name.
  Stream<List<TeamModel>> watchTeams() {
    return _teamsRef
        .where('isActive', isEqualTo: true)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TeamModel.fromFirestore(doc))
            .toList());
  }

  /// Watches a single team document by ID.
  Stream<TeamModel> watchTeam(String teamId) {
    return _teamsRef.doc(teamId).snapshots().map((doc) {
      if (!doc.exists) {
        throw Exception('Team not found: $teamId');
      }
      return TeamModel.fromFirestore(doc);
    });
  }

  /// Watches athletes, optionally filtered by team ID.
  Stream<List<AthleteModel>> watchAthletes({String? teamId}) {
    Query<Map<String, dynamic>> query =
        _athletesRef.where('isActive', isEqualTo: true);

    if (teamId != null) {
      query = query.where('teamId', isEqualTo: teamId);
    }

    return query.orderBy('name').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => AthleteModel.fromFirestore(doc)).toList());
  }

  /// Watches a single athlete document by ID.
  Stream<AthleteModel> watchAthlete(String athleteId) {
    return _athletesRef.doc(athleteId).snapshots().map((doc) {
      if (!doc.exists) {
        throw Exception('Athlete not found: $athleteId');
      }
      return AthleteModel.fromFirestore(doc);
    });
  }

  /// Adds a team to the user's followed teams and increments follower count.
  ///
  /// Uses a batched write to ensure atomicity.
  Future<void> followTeam(String userId, String teamId) async {
    final batch = _firestore.batch();

    // Add team ID to user's followedTeams array.
    batch.update(_usersRef.doc(userId), {
      'followedTeams': FieldValue.arrayUnion([teamId]),
    });

    // Increment the team's follower count.
    batch.update(_teamsRef.doc(teamId), {
      'followerCount': FieldValue.increment(1),
    });

    await batch.commit();
  }

  /// Removes a team from the user's followed teams and decrements follower count.
  ///
  /// Uses a batched write to ensure atomicity.
  Future<void> unfollowTeam(String userId, String teamId) async {
    final batch = _firestore.batch();

    // Remove team ID from user's followedTeams array.
    batch.update(_usersRef.doc(userId), {
      'followedTeams': FieldValue.arrayRemove([teamId]),
    });

    // Decrement the team's follower count.
    batch.update(_teamsRef.doc(teamId), {
      'followerCount': FieldValue.increment(-1),
    });

    await batch.commit();
  }

  /// Watches teams sorted by the given leaderboard criteria.
  ///
  /// Maps the logical sort key to the Firestore field path.
  Stream<List<TeamModel>> watchLeaderboard(String sortBy) {
    String orderField;
    switch (sortBy) {
      case 'wins':
        orderField = 'stats.totalChallengesWon';
        break;
      case 'revenue':
        orderField = 'stats.revenueGenerated';
        break;
      case 'winRate':
        orderField = 'stats.winRate';
        break;
      default:
        orderField = 'stats.totalChallengesWon';
    }

    return _teamsRef
        .where('isActive', isEqualTo: true)
        .orderBy(orderField, descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TeamModel.fromFirestore(doc))
            .toList());
  }

  /// Fetches the list of team IDs that a user is following.
  Future<List<String>> getFollowedTeamIds(String userId) async {
    final doc = await _usersRef.doc(userId).get();
    if (!doc.exists) return [];
    final data = doc.data();
    if (data == null) return [];
    final followedTeams = data['followedTeams'] as List<dynamic>?;
    return followedTeams?.map((e) => e as String).toList() ?? [];
  }

  /// Watches the list of team IDs that a user is following.
  Stream<List<String>> watchFollowedTeamIds(String userId) {
    return _usersRef.doc(userId).snapshots().map((doc) {
      if (!doc.exists) return <String>[];
      final data = doc.data();
      if (data == null) return <String>[];
      final followedTeams = data['followedTeams'] as List<dynamic>?;
      return followedTeams?.map((e) => e as String).toList() ?? [];
    });
  }
}
