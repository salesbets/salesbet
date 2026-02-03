import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/auth/domain/entities/app_user.dart';

/// A [Listenable] adapter that bridges Riverpod's auth state stream
/// with GoRouter's `refreshListenable`.
///
/// GoRouter invokes its redirect callback whenever this listenable
/// notifies, which keeps routes in sync with authentication changes.
///
/// Usage:
/// ```dart
/// GoRouter(
///   refreshListenable: AuthGuard(ref),
///   redirect: (context, state) { ... },
/// );
/// ```
class AuthGuard extends ChangeNotifier {
  AuthGuard(this._ref) {
    _ref.listen<AsyncValue<AppUser?>>(
          _authStateProviderKey,
          (previous, next) {
            // Notify GoRouter that the auth state has changed so it
            // re-evaluates redirects.
            notifyListeners();
          },
        );
  }

  final Ref _ref;
  
  /// The provider key is injected as a top-level so that the guard
  /// doesn't hard-depend on the concrete provider definition, which
  /// lives in the auth feature layer. We set it once at app startup.
  static late final StreamProvider<AppUser?>
      _authStateProviderKey;

  /// Call this once at app startup (before creating the router) to
  /// wire the guard to the correct auth state provider.
  static void init(StreamProvider<AppUser?> provider) {
    _authStateProviderKey = provider;
  }

  @override
  void dispose() {
    super.dispose();
  }
}
