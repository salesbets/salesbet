/// Base exception for all Sales Bets domain errors.
///
/// Every feature-specific exception extends this class so they can be
/// caught uniformly in a single `catch (AppException e)` block when
/// desired, while still allowing granular handling per subtype.
class AppException implements Exception {
  const AppException(this.message, {this.code});

  /// Human-readable description of what went wrong.
  final String message;

  /// Optional machine-readable code (e.g. Firebase error code).
  final String? code;

  @override
  String toString() =>
      code != null ? 'AppException($code): $message' : 'AppException: $message';
}

/// Thrown when authentication or authorisation fails.
class AuthException extends AppException {
  const AuthException(super.message, {super.code});

  @override
  String toString() =>
      code != null ? 'AuthException($code): $message' : 'AuthException: $message';
}

/// Thrown when a Firestore read/write operation fails.
class FirestoreException extends AppException {
  const FirestoreException(super.message, {super.code});

  @override
  String toString() =>
      code != null
          ? 'FirestoreException($code): $message'
          : 'FirestoreException: $message';
}

/// Thrown when a betting operation violates business rules.
class BettingException extends AppException {
  const BettingException(super.message, {super.code});

  @override
  String toString() =>
      code != null
          ? 'BettingException($code): $message'
          : 'BettingException: $message';
}

/// Thrown when a wallet/credit operation fails.
class WalletException extends AppException {
  const WalletException(super.message, {super.code});

  @override
  String toString() =>
      code != null
          ? 'WalletException($code): $message'
          : 'WalletException: $message';
}

/// Thrown when a network request fails or the device is offline.
class NetworkException extends AppException {
  const NetworkException(
    super.message, {
    super.code,
    this.statusCode,
  });

  /// HTTP status code, if applicable.
  final int? statusCode;

  @override
  String toString() {
    final parts = <String>['NetworkException'];
    if (code != null) parts.add('($code)');
    if (statusCode != null) parts.add('[HTTP $statusCode]');
    parts.add(': $message');
    return parts.join();
  }
}

/// Thrown when local storage (cache, shared prefs) fails.
class CacheException extends AppException {
  const CacheException(super.message, {super.code});

  @override
  String toString() =>
      code != null
          ? 'CacheException($code): $message'
          : 'CacheException: $message';
}
