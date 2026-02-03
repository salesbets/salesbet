import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/core/constants/firestore_paths.dart';
import 'package:sales_bets/features/wallet/data/models/transaction_model.dart';
import 'package:sales_bets/features/wallet/domain/entities/wallet_transaction.dart';

/// Low-level data source that communicates directly with Cloud Firestore
/// for all wallet and credit transaction operations.
///
/// Balance mutations use Firestore transactions to guarantee atomicity:
/// - Two concurrent bets cannot overdraw the balance.
/// - The transaction document is created in the same atomic operation
///   as the balance update.
class WalletRemoteDataSource {
  WalletRemoteDataSource({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // ── Watch balance ──────────────────────────────────────────────────────

  /// Emits the current balance whenever the wallet document changes.
  ///
  /// If the wallet document does not exist, emits 0.
  Stream<int> watchBalance(String userId) {
    return _firestore
        .collection(FirestorePaths.wallets)
        .doc(userId)
        .snapshots()
        .map((snap) {
      if (!snap.exists) return 0;
      return (snap.data()?['balance'] as num?)?.toInt() ?? 0;
    });
  }

  // ── Watch transactions ─────────────────────────────────────────────────

  /// Emits the full transaction history ordered by creation time descending.
  Stream<List<WalletTransaction>> watchTransactions(String userId) {
    return _firestore
        .collection(FirestorePaths.walletTransactions(userId))
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TransactionModel.fromFirestore(doc))
          .toList();
    });
  }

  // ── Credit wallet ──────────────────────────────────────────────────────

  /// Atomically increments the wallet balance and creates a credit
  /// transaction in a single Firestore transaction.
  Future<void> creditWallet(
    String userId,
    int amount,
    String category,
    String description, {
    String? relatedBetId,
  }) async {
    final walletRef =
        _firestore.collection(FirestorePaths.wallets).doc(userId);
    final txnRef = walletRef
        .collection(FirestorePaths.transactions)
        .doc();

    await _firestore.runTransaction((transaction) async {
      final walletSnap = await transaction.get(walletRef);

      int currentBalance = 0;
      if (walletSnap.exists) {
        currentBalance =
            (walletSnap.data()?['balance'] as num?)?.toInt() ?? 0;
      }

      final newBalance = currentBalance + amount;

      // Update or create the wallet document.
      if (walletSnap.exists) {
        transaction.update(walletRef, {
          'balance': newBalance,
          'lifetimeEarnings': FieldValue.increment(amount),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        transaction.set(walletRef, {
          'uid': userId,
          'balance': newBalance,
          'lifetimeEarnings': amount,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      // Create the transaction record.
      transaction.set(txnRef, {
        'id': txnRef.id,
        'type': 'credit',
        'amount': amount,
        'category': category,
        'description': description,
        'relatedBetId': relatedBetId,
        'balanceAfter': newBalance,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // ── Debit wallet ───────────────────────────────────────────────────────

  /// Atomically decrements the wallet balance and creates a debit
  /// transaction. Throws [InsufficientCreditsException] if the user
  /// does not have enough credits.
  Future<void> debitWallet(
    String userId,
    int amount,
    String category,
    String description, {
    String? relatedBetId,
  }) async {
    final walletRef =
        _firestore.collection(FirestorePaths.wallets).doc(userId);
    final txnRef = walletRef
        .collection(FirestorePaths.transactions)
        .doc();

    await _firestore.runTransaction((transaction) async {
      final walletSnap = await transaction.get(walletRef);

      if (!walletSnap.exists) {
        throw InsufficientCreditsException(
          'Wallet does not exist for user $userId.',
        );
      }

      final currentBalance =
          (walletSnap.data()?['balance'] as num?)?.toInt() ?? 0;

      if (currentBalance < amount) {
        throw InsufficientCreditsException(
          'Insufficient credits. Balance: $currentBalance, required: $amount.',
        );
      }

      final newBalance = currentBalance - amount;

      transaction.update(walletRef, {
        'balance': newBalance,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      transaction.set(txnRef, {
        'id': txnRef.id,
        'type': 'debit',
        'amount': amount,
        'category': category,
        'description': description,
        'relatedBetId': relatedBetId,
        'balanceAfter': newBalance,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}

/// Thrown when a debit operation fails because the wallet does not
/// contain enough credits.
class InsufficientCreditsException implements Exception {
  const InsufficientCreditsException(this.message);

  final String message;

  @override
  String toString() => 'InsufficientCreditsException: $message';
}
