import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';
import 'package:sales_bets/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:sales_bets/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:sales_bets/features/wallet/domain/entities/wallet_transaction.dart';
import 'package:sales_bets/features/wallet/domain/repositories/wallet_repository.dart';

// ── Data source ──────────────────────────────────────────────────────────────

/// Provides the [WalletRemoteDataSource] singleton.
final walletRemoteDataSourceProvider =
    Provider<WalletRemoteDataSource>((ref) {
  return WalletRemoteDataSource();
});

// ── Repository ───────────────────────────────────────────────────────────────

/// Provides the [WalletRepository] implementation.
final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  final dataSource = ref.watch(walletRemoteDataSourceProvider);
  return WalletRepositoryImpl(dataSource);
});

// ── Balance stream ───────────────────────────────────────────────────────────

/// Emits the current credit balance for the authenticated user.
///
/// Returns 0 while loading or when no user is authenticated.
final walletBalanceProvider = StreamProvider<int>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(0);

  final repository = ref.watch(walletRepositoryProvider);
  return repository.watchBalance(userId);
});

// ── Transaction history stream ───────────────────────────────────────────────

/// Emits the full transaction history for the authenticated user.
///
/// Ordered by creation time descending (newest first).
final transactionHistoryProvider =
    StreamProvider<List<WalletTransaction>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value([]);

  final repository = ref.watch(walletRepositoryProvider);
  return repository.watchTransactions(userId);
});
