import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/core/widgets/sb_loading.dart';
import 'package:sales_bets/features/wallet/presentation/providers/transactions_provider.dart';
import 'package:sales_bets/features/wallet/presentation/providers/wallet_provider.dart';
import 'package:sales_bets/features/wallet/presentation/widgets/balance_card.dart';
import 'package:sales_bets/features/wallet/presentation/widgets/credit_animation.dart';
import 'package:sales_bets/features/wallet/presentation/widgets/transaction_tile.dart';

/// The wallet screen displaying the user's credit balance and
/// transaction history.
///
/// Features:
/// - A prominent [BalanceCard] at the top with animated counter and
///   "No-Loss Guarantee" badge.
/// - Filter chips for transaction types.
/// - A scrollable list of [TransactionTile] widgets.
/// - Empty state when no transactions exist.
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(walletBalanceProvider);
    final filteredAsync = ref.watch(filteredTransactionsProvider);
    final activeFilter = ref.watch(transactionFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Wallet',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: CustomScrollView(
        slivers: [
          // Balance card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 24),
              child: balanceAsync.when(
                data: (balance) => CreditChangeTracker(
                  currentBalance: balance,
                  child: BalanceCard(balance: balance),
                ),
                loading: () => BalanceCard(balance: 0),
                error: (_, __) => BalanceCard(balance: 0),
              ),
            ),
          ),

          // Filter chips
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All',
                      isActive: activeFilter == 'all',
                      onTap: () => ref
                          .read(transactionFilterProvider.notifier)
                          .state = 'all',
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Credits',
                      isActive: activeFilter == 'credit',
                      onTap: () => ref
                          .read(transactionFilterProvider.notifier)
                          .state = 'credit',
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Debits',
                      isActive: activeFilter == 'debit',
                      onTap: () => ref
                          .read(transactionFilterProvider.notifier)
                          .state = 'debit',
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Bets Won',
                      isActive: activeFilter == 'bet_won',
                      onTap: () => ref
                          .read(transactionFilterProvider.notifier)
                          .state = 'bet_won',
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Bonuses',
                      isActive: activeFilter == 'signup_bonus',
                      onTap: () => ref
                          .read(transactionFilterProvider.notifier)
                          .state = 'signup_bonus',
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Section header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text(
                'Transaction History',
                style: AppTextStyles.heading4,
              ),
            ),
          ),

          // Transaction list
          filteredAsync.when(
            data: (transactions) {
              if (transactions.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyTransactions(),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final transaction = transactions[index];
                    return Column(
                      children: [
                        TransactionTile(transaction: transaction),
                        if (index < transactions.length - 1)
                          const Divider(
                            color: AppColors.divider,
                            height: 1,
                            indent: 70,
                          ),
                      ],
                    );
                  },
                  childCount: transactions.length,
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: SbLoading(
                message: 'Loading transactions...',
                fullScreen: false,
              ),
            ),
            error: (error, _) => SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load transactions',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom padding
          const SliverToBoxAdapter(
            child: SizedBox(height: 32),
          ),
        ],
      ),
    );
  }
}

/// A filter chip for the transaction history list.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primary.withValues(alpha: 0.15)
              : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? AppColors.primary.withValues(alpha: 0.4)
                : AppColors.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? AppColors.primary : AppColors.textSecondary,
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// Empty state widget shown when no transactions match the current filter.
class _EmptyTransactions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                color: AppColors.textTertiary,
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No transactions yet',
              style: AppTextStyles.heading4.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your transaction history will appear here once you start placing bets.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
