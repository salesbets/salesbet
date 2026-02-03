import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/auth/domain/entities/app_user.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';
import 'package:sales_bets/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:sales_bets/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:sales_bets/features/profile/domain/repositories/profile_repository.dart';

// ── Data source ──────────────────────────────────────────────────────────────

/// Provides the [ProfileRemoteDataSource] singleton.
final profileRemoteDataSourceProvider =
    Provider<ProfileRemoteDataSource>((ref) {
  return ProfileRemoteDataSource();
});

// ── Repository ───────────────────────────────────────────────────────────────

/// Provides the [ProfileRepository] implementation.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final dataSource = ref.watch(profileRemoteDataSourceProvider);
  return ProfileRepositoryImpl(dataSource);
});

// ── Profile stream ───────────────────────────────────────────────────────────

/// Emits the current user's profile in real time.
///
/// Delegates to [currentUserProvider] for the initial user and watches
/// the Firestore document for live updates.
final profileProvider = StreamProvider<AppUser?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(null);

  final repository = ref.watch(profileRepositoryProvider);
  return repository.watchProfile(userId).map((user) => user as AppUser?);
});

// ── Profile controller ───────────────────────────────────────────────────────

/// State for [ProfileController].
///
/// Tracks whether an async operation is in progress and any error message.
class ProfileControllerState {
  const ProfileControllerState({
    this.isLoading = false,
    this.errorMessage,
    this.isSuccess = false,
  });

  final bool isLoading;
  final String? errorMessage;
  final bool isSuccess;

  ProfileControllerState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? isSuccess,
  }) {
    return ProfileControllerState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

/// Controller for profile update operations.
///
/// Provides methods for updating the display name, avatar, and preferences.
/// Manages loading and error state for the UI.
class ProfileController extends Notifier<ProfileControllerState> {
  @override
  ProfileControllerState build() {
    _repository = ref.watch(profileRepositoryProvider);
    _userId = ref.watch(currentUserIdProvider);
    return const ProfileControllerState();
  }

  late final ProfileRepository _repository;
  late final String? _userId;

  /// Updates the user's display name.
  Future<void> updateDisplayName(String displayName) async {
    if (_userId == null) return;
    state = state.copyWith(isLoading: true, isSuccess: false);
    try {
      await _repository.updateProfile(_userId, displayName: displayName);
      state = state.copyWith(isLoading: false, isSuccess: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to update name. Please try again.',
      );
    }
  }

  /// Uploads a new avatar and updates the user's photo URL.
  Future<void> updateAvatar(String filePath) async {
    if (_userId == null) return;
    state = state.copyWith(isLoading: true, isSuccess: false);
    try {
      final url = await _repository.uploadAvatar(_userId, filePath);
      await _repository.updateProfile(_userId, photoUrl: url);
      state = state.copyWith(isLoading: false, isSuccess: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to upload avatar. Please try again.',
      );
    }
  }

  /// Updates user preferences (dark mode, notifications).
  Future<void> updatePreferences({
    bool? darkMode,
    bool? notificationsEnabled,
  }) async {
    if (_userId == null) return;
    state = state.copyWith(isLoading: true, isSuccess: false);
    try {
      await _repository.updatePreferences(
        _userId,
        darkMode: darkMode,
        notificationsEnabled: notificationsEnabled,
      );
      state = state.copyWith(isLoading: false, isSuccess: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to update preferences. Please try again.',
      );
    }
  }

  /// Resets the state (clears errors and success flag).
  void reset() {
    state = const ProfileControllerState();
  }
}

/// Provides the [ProfileController] bound to the current user.
final profileControllerProvider =
    NotifierProvider<ProfileController, ProfileControllerState>(ProfileController.new);
