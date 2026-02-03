import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/features/betting/domain/entities/bet.dart';

/// A card widget for displaying a single bet in history or active lists.
///
/// Shows the event title, selected participant, wager amount, status,
/// and payout. Border colour varies by status:
/// - **Pending**: primary teal with a subtle pulse animation
/// - **Won**: gold border
/// - **Lost**: muted grey
/// - **Cancelled**: light grey
class BetCard extends StatelessWidget {
  const BetCard({
    super.key,
    required this.bet,
    this.onTap,
  });

  /// The bet to display.
  final Bet bet;

  /// Optional tap callback for navigation to bet detail.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final config = _cardConfig;

    Widget card = GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppConstants.horizontalPadding,
          vertical: 4,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          border: Border.all(
            color: config.borderColor,
            width: bet.isWon ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: event title + status badge
            Row(
              children: [
                Expanded(
                  child: Text(
                    bet.eventTitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge(config),
              ],
            ),
            const SizedBox(height: 8),

            // Participant
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: config.accentColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    bet.selectedParticipantType == 'team'
                        ? Icons.groups
                        : Icons.person,
                    size: 16,
                    color: config.accentColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    bet.selectedParticipantName,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Footer: amount, potential/actual payout, date
            Row(
              children: [
                // Wager
                _buildInfoChip(
                  icon: Icons.monetization_on,
                  label: '${bet.amount}',
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward,
                  size: 12,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(width: 6),
                // Payout
                _buildInfoChip(
                  icon: Icons.emoji_events,
                  label: bet.isWon
                      ? '+${bet.payout}'
                      : '${bet.potentialPayout}',
                  color: bet.isWon ? AppColors.gold : AppColors.textSecondary,
                ),
                const Spacer(),
                // Date
                Text(
                  DateFormat('MMM d').format(bet.createdAt),
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    // Subtle pulse for pending bets.
    if (bet.isPending) {
      card = card
          .animate(
            onPlay: (controller) => controller.repeat(reverse: true),
          )
          .custom(
            duration: 2000.ms,
            builder: (context, value, child) {
              return Container(
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(AppConstants.cardBorderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.08 * value),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: child,
              );
            },
          );
    }

    return card;
  }

  Widget _buildStatusBadge(_BetCardConfig config) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: config.badgeBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (config.badgeIcon != null) ...[
            Icon(config.badgeIcon, size: 10, color: config.badgeTextColor),
            const SizedBox(width: 3),
          ],
          Text(
            config.statusLabel,
            style: TextStyle(
              color: config.badgeTextColor,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 3),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  _BetCardConfig get _cardConfig {
    switch (bet.status) {
      case 'won':
        return _BetCardConfig(
          borderColor: AppColors.gold,
          accentColor: AppColors.gold,
          badgeBackground: AppColors.gold.withValues(alpha: 0.15),
          badgeTextColor: AppColors.gold,
          badgeIcon: Icons.emoji_events,
          statusLabel: 'WON',
        );
      case 'lost':
        return _BetCardConfig(
          borderColor: AppColors.textTertiary.withValues(alpha: 0.3),
          accentColor: AppColors.textTertiary,
          badgeBackground: AppColors.textTertiary.withValues(alpha: 0.1),
          badgeTextColor: AppColors.textTertiary,
          badgeIcon: null,
          statusLabel: 'LOST',
        );
      case 'cancelled':
        return _BetCardConfig(
          borderColor: AppColors.border,
          accentColor: AppColors.textTertiary,
          badgeBackground: AppColors.surfaceLight,
          badgeTextColor: AppColors.textTertiary,
          badgeIcon: Icons.cancel,
          statusLabel: 'CANCELLED',
        );
      case 'pending':
      default:
        return _BetCardConfig(
          borderColor: AppColors.primary.withValues(alpha: 0.4),
          accentColor: AppColors.primary,
          badgeBackground: AppColors.primary.withValues(alpha: 0.12),
          badgeTextColor: AppColors.primary,
          badgeIcon: Icons.schedule,
          statusLabel: 'PENDING',
        );
    }
  }
}

class _BetCardConfig {
  const _BetCardConfig({
    required this.borderColor,
    required this.accentColor,
    required this.badgeBackground,
    required this.badgeTextColor,
    required this.badgeIcon,
    required this.statusLabel,
  });

  final Color borderColor;
  final Color accentColor;
  final Color badgeBackground;
  final Color badgeTextColor;
  final IconData? badgeIcon;
  final String statusLabel;
}
