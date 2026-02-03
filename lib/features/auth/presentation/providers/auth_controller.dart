import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sales_bets/features/auth/domain/entities/app_user.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';

/// Manages authentication actions (sign in, sign up, sign out, etc.)
/// and exposes their async state to the UI.
///
/// The UI reads [authControllerProvider] to determine whether an
/// operation is in progress, succeeded, or failed, and renders
/// loading indicators / error messages accordingly.
class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    // No-op – initial state is `AsyncData(null)`.
  }

  /// Signs in with email and password.
  ///
  /// Sets state to loading while the operation is in flight and to
  /// error if it fails. On success, [authStateProvider] automatically
  /// emits the authenticated user so no manual state update is needed.
  Future<void> signInWithEmail(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).signInWithEmail(email, password);
    });
  }

  /// Signs in with Google.
  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).signInWithGoogle();
    });
  }

  /// Creates a new account with email, password, and display name.
  Future<void> signUp(String email, String password, String name) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(authRepositoryProvider)
          .signUpWithEmail(email, password, name);
    });
  }

  /// Signs out of all providers.
  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).signOut();
    });
  }

  /// Sends a password reset email.
  Future<void> resetPassword(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).resetPassword(email);
    });
  }
}

/// Riverpod provider for [AuthController].
///
/// Usage in widgets:
/// ```dart
/// final controller = ref.read(authControllerProvider.notifier);
/// await controller.signInWithEmail(email, password);
/// ```
///
/// To observe loading/error state:
/// ```dart
/// final authState = ref.watch(authControllerProvider);
/// if (authState.isLoading) { /* show spinner */ }
/// ```
final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);

/// Helper extension for extracting a user-friendly error message from
/// the controller state.
extension AuthControllerStateX on AsyncValue<void> {
  /// Returns the error message if the state is an error produced by
  /// [AppAuthException], otherwise a generic fallback.
  String? get errorMessage {
    return whenOrNull(
      error: (error, _) {
        if (error is AppAuthException) return error.message;
        return 'An unexpected error occurred. Please try again.';
      },
    );
  }
}
