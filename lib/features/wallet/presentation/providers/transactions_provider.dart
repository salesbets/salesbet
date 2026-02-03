import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/wallet/domain/entities/wallet_transaction.dart';
import 'package:sales_bets/features/wallet/presentation/providers/wallet_provider.dart';

/// The active filter for the transaction history list.
///
/// 'all' shows every transaction; other values match the [WalletTransaction.type]
/// field ('credit' or 'debit') or the [WalletTransaction.category] field.
class TransactionFilterNotifier extends Notifier<String> {
  @override
  String build() => "all";

  void setFilter(String filter) {
    state = filter;
  }
}

final transactionFilterProvider = NotifierProvider<TransactionFilterNotifier, String>(TransactionFilterNotifier.new);

/// The sort order for displayed transactions.
///
/// 'newest' shows most recent first; 'oldest' reverses the order.
class TransactionSortNotifier extends Notifier<String> {
  @override
  String build() => "newest";

  void setSort(String sort) {
    state = sort;
  }
}

final transactionSortProvider = NotifierProvider<TransactionSortNotifier, String>(TransactionSortNotifier.new);

/// Filtered and sorted transaction list derived from the raw history.
///
/// Applies the current filter and sort providers to produce the final
/// list displayed in the wallet screen.
final filteredTransactionsProvider =
    Provider<AsyncValue<List<WalletTransaction>>>((ref) {
  final transactionsAsync = ref.watch(transactionHistoryProvider);
  final filter = ref.watch(transactionFilterProvider);
  final sort = ref.watch(transactionSortProvider);

  return transactionsAsync.whenData((transactions) {
    // Apply filter.
    List<WalletTransaction> filtered;
    switch (filter) {
      case 'credit':
        filtered = transactions.where((t) => t.isCredit).toList();
        break;
      case 'debit':
        filtered = transactions.where((t) => t.isDebit).toList();
        break;
      case 'bet_placed':
      case 'bet_won':
      case 'signup_bonus':
      case 'achievement_bonus':
      case 'referral_bonus':
        filtered = transactions.where((t) => t.category == filter).toList();
        break;
      default:
        filtered = List.of(transactions);
    }

    // Apply sort.
    if (sort == 'oldest') {
      filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }
    // 'newest' is the default order from Firestore, no sort needed.

    return filtered;
  });
});

/// Total credits earned (sum of all credit transactions).
final totalCreditsEarnedProvider = Provider<int>((ref) {
  final transactionsAsync = ref.watch(transactionHistoryProvider);
  return transactionsAsync.whenOrNull(
        data: (transactions) {
          return transactions
              .where((t) => t.isCredit)
              .fold<int>(0, (sum, t) => sum + t.amount);
        },
      ) ??
      0;
});

/// Total credits spent (sum of all debit transactions).
final totalCreditsSpentProvider = Provider<int>((ref) {
  final transactionsAsync = ref.watch(transactionHistoryProvider);
  return transactionsAsync.whenOrNull(
        data: (transactions) {
          return transactions
              .where((t) => t.isDebit)
              .fold<int>(0, (sum, t) => sum + t.amount);
        },
      ) ??
      0;
});
