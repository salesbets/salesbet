import 'package:sales_bets/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:sales_bets/features/wallet/domain/entities/wallet_transaction.dart';
import 'package:sales_bets/features/wallet/domain/repositories/wallet_repository.dart';

/// Concrete [WalletRepository] implementation.
///
/// Delegates all work to [WalletRemoteDataSource]. Exceptions from the
/// data source propagate upward so callers (providers / controllers)
/// can handle them and show appropriate UI feedback.
class WalletRepositoryImpl implements WalletRepository {
  const WalletRepositoryImpl(this._dataSource);

  final WalletRemoteDataSource _dataSource;

  @override
  Stream<int> watchBalance(String userId) {
    return _dataSource.watchBalance(userId);
  }

  @override
  Stream<List<WalletTransaction>> watchTransactions(String userId) {
    return _dataSource.watchTransactions(userId);
  }

  @override
  Future<void> creditWallet(
    String userId,
    int amount,
    String category,
    String description, {
    String? relatedBetId,
  }) async {
    await _dataSource.creditWallet(
      userId,
      amount,
      category,
      description,
      relatedBetId: relatedBetId,
    );
  }

  @override
  Future<void> debitWallet(
    String userId,
    int amount,
    String category,
    String description, {
    String? relatedBetId,
  }) async {
    await _dataSource.debitWallet(
      userId,
      amount,
      category,
      description,
      relatedBetId: relatedBetId,
    );
  }
}
