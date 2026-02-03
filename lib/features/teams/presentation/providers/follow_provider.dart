import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';
import 'package:sales_bets/features/teams/data/datasources/team_remote_datasource.dart';
import 'package:sales_bets/features/teams/domain/repositories/team_repository.dart';
import 'package:sales_bets/features/teams/presentation/providers/teams_provider.dart';

/// State for tracking which teams the current user follows.
///
/// The set of followed team IDs is kept in sync with Firestore
/// via a real-time listener on the user's document.
class FollowState {
  final Set<String> followedTeamIds;
  final bool isLoading;
  final String? error;

  const FollowState({
    this.followedTeamIds = const {},
    this.isLoading = false,
    this.error,
  });

  FollowState copyWith({
    Set<String>? followedTeamIds,
    bool? isLoading,
    String? error,
  }) {
    return FollowState(
      followedTeamIds: followedTeamIds ?? this.followedTeamIds,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Returns true if the given team ID is in the followed set.
  bool isFollowing(String teamId) => followedTeamIds.contains(teamId);
}

/// Notifier that manages the follow/unfollow state for the current user.
///
/// On initialization, subscribes to the user's followed teams in Firestore.
/// Provides optimistic UI updates: the local state is updated immediately
/// and rolled back if the remote operation fails.
class FollowNotifier extends Notifier<FollowState> {
  late final TeamRepository _repository;
  late final TeamRemoteDatasource _datasource;
  late final String _userId;
  StreamSubscription<List<String>>? _subscription;

  @override
  FollowState build() {
    _repository = ref.watch(teamRepositoryProvider);
    _datasource = ref.watch(teamRemoteDatasourceProvider);

    // Get userId from auth provider, default to empty if not logged in
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null || userId.isEmpty) {
      // Not logged in - return empty state without subscribing
      return const FollowState();
    }
    _userId = userId;

    _init();
    ref.onDispose(() { _subscription?.cancel(); });
    return const FollowState(isLoading: true);
  }

  void _init() {
    _subscription = _datasource.watchFollowedTeamIds(_userId).listen(
      (teamIds) {
        state = state.copyWith(
          followedTeamIds: teamIds.toSet(),
          isLoading: false,
          error: null,
        );
      },
      onError: (Object error) {
        state = state.copyWith(
          isLoading: false,
          error: error.toString(),
        );
      },
    );
  }

  /// Toggles the follow state for a team.
  ///
  /// If already following, unfollows. Otherwise, follows.
  /// Uses optimistic updates for immediate UI feedback.
  Future<void> toggleFollow(String teamId) async {
    final wasFollowing = state.isFollowing(teamId);
    final updatedIds = Set<String>.from(state.followedTeamIds);

    // Optimistic update.
    if (wasFollowing) {
      updatedIds.remove(teamId);
    } else {
      updatedIds.add(teamId);
    }
    state = state.copyWith(followedTeamIds: updatedIds);

    try {
      if (wasFollowing) {
        await _repository.unfollowTeam(_userId, teamId);
      } else {
        await _repository.followTeam(_userId, teamId);
      }
    } catch (e) {
      // Rollback on failure.
      final rollbackIds = Set<String>.from(state.followedTeamIds);
      if (wasFollowing) {
        rollbackIds.add(teamId);
      } else {
        rollbackIds.remove(teamId);
      }
      state = state.copyWith(
        followedTeamIds: rollbackIds,
        error: 'Failed to ${wasFollowing ? 'unfollow' : 'follow'} team.',
      );
    }
  }

  /// Returns whether the user is currently following the given team.
  bool isFollowing(String teamId) => state.isFollowing(teamId);

}

/// Provides the follow state and actions for the current user.
///
/// Uses [currentUserIdProvider] from auth_provider.dart to get the
/// authenticated user's ID.
final followProvider =
    NotifierProvider<FollowNotifier, FollowState>(FollowNotifier.new);
