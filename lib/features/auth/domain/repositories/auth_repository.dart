import 'package:sales_bets/features/auth/domain/entities/app_user.dart';

/// Contract for authentication operations.
///
/// Implementations handle communication with Firebase Auth and Firestore.
/// All methods throw an [AppAuthException] on failure so that callers
/// can present user-friendly error messages.
abstract class AuthRepository {
  /// Emits the currently authenticated [AppUser] (or `null` when signed out).
  ///
  /// Combines Firebase Auth state with Firestore user-document snapshots
  /// so downstream listeners always receive the most up-to-date profile.
  Stream<AppUser?> authStateChanges();

  /// Authenticates with an email / password credential.
  Future<AppUser> signInWithEmail(String email, String password);

  /// Authenticates via Google Sign-In and creates a Firestore profile
  /// if this is the user's first login.
  Future<AppUser> signInWithGoogle();

  /// Creates a new account with email / password and provisions the
  /// Firestore user document, wallet, and initial credit transaction.
  Future<AppUser> signUpWithEmail(
    String email,
    String password,
    String displayName,
  );

  /// Signs out of all providers (Firebase + Google).
  Future<void> signOut();

  /// Sends a password-reset email via Firebase Auth.
  Future<void> resetPassword(String email);

  /// Returns the currently authenticated [AppUser], or `null` if not
  /// signed in. Fetches the latest Firestore profile.
  Future<AppUser?> getCurrentUser();

  /// Realtime stream of a specific user document, useful for watching
  /// profile changes made from other devices / the backend.
  Stream<AppUser?> watchUser(String uid);
}
