import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// A badge/chip that communicates the no-loss guarantee to users.
///
/// Displays a shield icon with "Your credits are safe!" text,
/// reinforcing the core Sales Bets value proposition that users
/// never actually lose credits.
class NoLossIndicator extends StatelessWidget {
  const NoLossIndicator({
    super.key,
    this.compact = false,
    this.showBorder = true,
  });

  /// If true, uses a smaller inline format without background.
  final bool compact;

  /// Whether to show a border around the indicator.
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified_user,
            size: 14,
            color: AppColors.success.withValues(alpha: 0.8),
          ),
          const SizedBox(width: 4),
          Text(
            'Your credits are safe!',
            style: TextStyle(
              color: AppColors.success.withValues(alpha: 0.8),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: showBorder
            ? Border.all(
                color: AppColors.success.withValues(alpha: 0.2),
              )
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shield,
              size: 18,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your credits are safe!',
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'No-loss guarantee on all bets',
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
