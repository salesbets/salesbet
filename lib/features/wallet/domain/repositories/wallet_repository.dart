import 'package:sales_bets/features/wallet/domain/entities/wallet_transaction.dart';

/// Contract for wallet and credit operations.
///
/// Implementations handle atomic balance updates in Firestore using
/// transactions to prevent race conditions when credits are added
/// or deducted concurrently.
abstract class WalletRepository {
  /// Watches the current credit balance for a user.
  ///
  /// Emits the latest balance every time the wallet document changes.
  Stream<int> watchBalance(String userId);

  /// Watches the transaction history for a user.
  ///
  /// Returns transactions ordered by [createdAt] descending (newest first).
  Stream<List<WalletTransaction>> watchTransactions(String userId);

  /// Adds credits to the user's wallet.
  ///
  /// Creates a 'credit' transaction and atomically increments the
  /// wallet balance using a Firestore transaction.
  ///
  /// [userId] - the user whose wallet to credit.
  /// [amount] - the positive number of credits to add.
  /// [category] - the reason for the credit (e.g., 'bet_won').
  /// [description] - human-readable description.
  /// [relatedBetId] - optional ID of the associated bet.
  Future<void> creditWallet(
    String userId,
    int amount,
    String category,
    String description, {
    String? relatedBetId,
  });

  /// Removes credits from the user's wallet.
  ///
  /// Creates a 'debit' transaction and atomically decrements the
  /// wallet balance using a Firestore transaction. Throws if the
  /// balance would go negative.
  ///
  /// [userId] - the user whose wallet to debit.
  /// [amount] - the positive number of credits to remove.
  /// [category] - the reason for the debit (e.g., 'bet_placed').
  /// [description] - human-readable description.
  /// [relatedBetId] - optional ID of the associated bet.
  Future<void> debitWallet(
    String userId,
    int amount,
    String category,
    String description, {
    String? relatedBetId,
  });
}
