import 'package:firebase_auth/firebase_auth.dart';
import 'package:sales_bets/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sales_bets/features/auth/domain/entities/app_user.dart';
import 'package:sales_bets/features/auth/domain/repositories/auth_repository.dart';

/// Concrete [AuthRepository] implementation.
///
/// Delegates all work to [AuthRemoteDataSource] and wraps Firebase
/// exceptions into a uniform [AppAuthException] so that presentation
/// layer code can display user-friendly messages without leaking
/// Firebase details.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource);

  final AuthRemoteDataSource _dataSource;

  @override
  Stream<AppUser?> authStateChanges() => _dataSource.authStateChanges();

  @override
  Future<AppUser> signInWithEmail(String email, String password) async {
    try {
      return await _dataSource.signInWithEmail(email, password);
    } on AppFirebaseAuthException catch (e) {
      throw AppAuthException.fromFirebaseCode(e.code);
    } on FirebaseException catch (e) {
      throw AppAuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AppAuthException(
        code: 'unknown',
        message: 'An unexpected error occurred. Please try again.',
      );
    }
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    try {
      return await _dataSource.signInWithGoogle();
    } on AppFirebaseAuthException catch (e) {
      throw AppAuthException.fromFirebaseCode(e.code);
    } on FirebaseException catch (e) {
      throw AppAuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AppAuthException(
        code: 'unknown',
        message: 'An unexpected error occurred. Please try again.',
      );
    }
  }

  @override
  Future<AppUser> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      return await _dataSource.signUpWithEmail(email, password, displayName);
    } on AppFirebaseAuthException catch (e) {
      throw AppAuthException.fromFirebaseCode(e.code);
    } on FirebaseException catch (e) {
      throw AppAuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AppAuthException(
        code: 'unknown',
        message: 'An unexpected error occurred. Please try again.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _dataSource.signOut();
    } catch (e) {
      throw AppAuthException(
        code: 'sign-out-failed',
        message: 'Failed to sign out. Please try again.',
      );
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _dataSource.resetPassword(email);
    } on AppFirebaseAuthException catch (e) {
      throw AppAuthException.fromFirebaseCode(e.code);
    } on FirebaseException catch (e) {
      throw AppAuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AppAuthException(
        code: 'unknown',
        message: 'An unexpected error occurred. Please try again.',
      );
    }
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    try {
      return await _dataSource.getCurrentUser();
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<AppUser?> watchUser(String uid) => _dataSource.watchUser(uid);
}

/// Application-level authentication exception with user-friendly messages.
///
/// Translates Firebase error codes into readable strings that can be
/// displayed directly in the UI.
class AppAuthException implements Exception {
  const AppAuthException({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;

  /// Maps well-known Firebase Auth error codes to user-friendly messages.
  factory AppAuthException.fromFirebaseCode(String code) {
    final message = switch (code) {
      'user-not-found' => 'No account found with this email address.',
      'wrong-password' => 'Incorrect password. Please try again.',
      'invalid-credential' =>
        'Invalid credentials. Please check your email and password.',
      'email-already-in-use' =>
        'An account already exists with this email address.',
      'weak-password' =>
        'Password is too weak. Please use at least 8 characters.',
      'invalid-email' => 'Please enter a valid email address.',
      'user-disabled' =>
        'This account has been disabled. Contact support for help.',
      'too-many-requests' =>
        'Too many attempts. Please wait a moment and try again.',
      'operation-not-allowed' =>
        'This sign-in method is not enabled. Contact support.',
      'network-request-failed' =>
        'Network error. Please check your connection and try again.',
      'google-sign-in-cancelled' => 'Google sign-in was cancelled.',
      'account-exists-with-different-credential' =>
        'An account already exists with the same email but a different sign-in method.',
      'requires-recent-login' =>
        'Please sign in again to complete this action.',
      'user-doc-not-found' =>
        'User profile not found. Please contact support.',
      _ => 'An unexpected error occurred. Please try again.',
    };

    return AppAuthException(code: code, message: message);
  }

  @override
  String toString() => 'AppAuthException(code: $code, message: $message)';
}
