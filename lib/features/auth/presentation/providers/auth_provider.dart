import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sales_bets/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sales_bets/features/auth/domain/entities/app_user.dart';
import 'package:sales_bets/features/auth/domain/repositories/auth_repository.dart';

// ── Repository providers ────────────────────────────────────────────────────

/// Provides the [AuthRemoteDataSource] singleton.
///
/// Override in tests to inject a mock data source.
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource();
});

/// Provides the [AuthRepository] implementation used throughout the app.
///
/// Depends on [authRemoteDataSourceProvider] so it can be overridden
/// in widget / integration tests.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dataSource = ref.watch(authRemoteDataSourceProvider);
  return AuthRepositoryImpl(dataSource);
});

// ── Auth state stream ───────────────────────────────────────────────────────

/// Emits the current [AppUser] (or `null`) whenever auth state changes.
///
/// This is the single source of truth for "is the user logged in?" and
/// is consumed by the router redirect and the [AuthGuard].
final authStateProvider = StreamProvider<AppUser?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges();
});

// ── Derived convenience providers ───────────────────────────────────────────

/// The currently authenticated [AppUser], or `null`.
///
/// Synchronous read derived from [authStateProvider]. Returns `null`
/// while the stream is loading or when the user is signed out.
final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authStateProvider).value;
});

/// The UID of the currently authenticated user, or `null`.
///
/// Useful when you only need the ID (e.g. for Firestore queries)
/// without pulling in the full [AppUser] object.
final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(currentUserProvider)?.uid;
});
