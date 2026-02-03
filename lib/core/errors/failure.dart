/// Sealed failure hierarchy for functional error handling.
///
/// Use [Failure] subclasses as the Left side of an `Either<Failure, T>`
/// or as the error type in a `Result` wrapper. Each subclass carries a
/// human-readable [message] that can be shown directly in the UI.
sealed class Failure {
  const Failure(this.message);

  /// User-facing description of what went wrong.
  final String message;

  @override
  String toString() => '$runtimeType: $message';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure && runtimeType == other.runtimeType && message == other.message;

  @override
  int get hashCode => Object.hash(runtimeType, message);
}

/// Authentication or authorisation failure.
class AuthFailure extends Failure {
  const AuthFailure(super.message);

  /// Convenience factories for common auth error codes.
  factory AuthFailure.fromCode(String code) {
    switch (code) {
      case 'user-not-found':
        return const AuthFailure('No account found with this email.');
      case 'wrong-password':
        return const AuthFailure('Incorrect password. Please try again.');
      case 'email-already-in-use':
        return const AuthFailure('An account already exists with this email.');
      case 'weak-password':
        return const AuthFailure('Password is too weak. Please choose a stronger one.');
      case 'invalid-email':
        return const AuthFailure('The email address is not valid.');
      case 'user-disabled':
        return const AuthFailure('This account has been disabled.');
      case 'too-many-requests':
        return const AuthFailure('Too many attempts. Please try again later.');
      case 'operation-not-allowed':
        return const AuthFailure('This sign-in method is not enabled.');
      case 'requires-recent-login':
        return const AuthFailure('Please sign in again to continue.');
      default:
        return AuthFailure('Authentication failed ($code).');
    }
  }
}

/// Server / Firestore / Cloud Function failure.
class ServerFailure extends Failure {
  const ServerFailure(super.message);

  factory ServerFailure.fromCode(String code) {
    switch (code) {
      case 'permission-denied':
        return const ServerFailure('You do not have permission for this action.');
      case 'not-found':
        return const ServerFailure('The requested resource was not found.');
      case 'already-exists':
        return const ServerFailure('This resource already exists.');
      case 'resource-exhausted':
        return const ServerFailure('Quota exceeded. Please try again later.');
      case 'unavailable':
        return const ServerFailure('Service is temporarily unavailable.');
      case 'deadline-exceeded':
        return const ServerFailure('Request timed out. Please try again.');
      default:
        return ServerFailure('Server error ($code).');
    }
  }
}

/// Network connectivity failure.
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection. Please check your network settings.',
  ]);
}

/// Local cache / storage failure.
class CacheFailure extends Failure {
  const CacheFailure([
    super.message = 'Failed to access local storage.',
  ]);
}

/// Betting-domain business rule failure.
class BettingFailure extends Failure {
  const BettingFailure(super.message);

  static const BettingFailure insufficientCredits =
      BettingFailure('Not enough credits to place this bet.');

  static const BettingFailure eventClosed =
      BettingFailure('This event is no longer accepting bets.');

  static const BettingFailure maxBetExceeded =
      BettingFailure('Bet amount exceeds the maximum allowed.');

  static const BettingFailure duplicateBet =
      BettingFailure('You have already placed a bet on this event.');

  static const BettingFailure invalidAmount =
      BettingFailure('The bet amount is invalid.');
}

/// Wallet / credits failure.
class WalletFailure extends Failure {
  const WalletFailure(super.message);

  static const WalletFailure notFound =
      WalletFailure('Wallet not found. Please contact support.');

  static const WalletFailure transactionFailed =
      WalletFailure('Transaction could not be completed.');
}
