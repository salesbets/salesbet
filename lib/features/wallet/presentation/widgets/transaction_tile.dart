import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/features/wallet/domain/entities/wallet_transaction.dart';

/// A list tile displaying a single wallet transaction.
///
/// Credit transactions show a green upward arrow and a positive amount.
/// Debit transactions show an orange downward arrow and a negative amount.
/// The subtitle displays a relative time (e.g., "2 hours ago").
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
  });

  /// The transaction to display.
  final WalletTransaction transaction;

  /// Callback when the tile is tapped.
  final VoidCallback? onTap;

  static final _numberFormat = NumberFormat('#,###');

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    final iconColor = isCredit ? AppColors.success : AppColors.secondary;
    final amountColor = isCredit ? AppColors.success : AppColors.secondary;
    final icon = isCredit ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded;
    final sign = isCredit ? '+' : '-';
    final formattedAmount = _numberFormat.format(transaction.amount);
    final timeAgoText = timeago.format(transaction.createdAt);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Leading icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),

              // Title and subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.description,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      timeAgoText,
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),

              // Trailing amount
              Text(
                '$sign$formattedAmount',
                style: TextStyle(
                  color: amountColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
