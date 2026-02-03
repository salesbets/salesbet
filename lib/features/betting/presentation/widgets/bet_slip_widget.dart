import 'package:flutter/material.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// Compact bet summary card showing participant, amount, and potential payout.
///
/// Used as a quick overview in confirmation screens and bet lists.
class BetSlipWidget extends StatelessWidget {
  const BetSlipWidget({
    super.key,
    required this.participantName,
    required this.participantType,
    required this.eventTitle,
    required this.amount,
    required this.potentialPayout,
  });

  /// Name of the selected participant.
  final String participantName;

  /// Type of participant: 'team' or 'athlete'.
  final String participantType;

  /// Title of the event.
  final String eventTitle;

  /// The wager amount in credits.
  final int amount;

  /// The potential payout in credits.
  final int potentialPayout;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event title
          Text(
            eventTitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // Participant
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  participantType == 'team' ? Icons.groups : Icons.person,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      participantName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      participantType == 'team' ? 'Team' : 'Athlete',
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 12),

          // Amount and payout
          Row(
            children: [
              _InfoColumn(
                label: 'Wager',
                value: '$amount',
                valueColor: AppColors.textPrimary,
                icon: Icons.monetization_on,
                iconColor: AppColors.primary,
              ),
              const SizedBox(width: 20),
              const Icon(
                Icons.arrow_forward,
                size: 16,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: 20),
              _InfoColumn(
                label: 'Potential Win',
                value: '$potentialPayout',
                valueColor: AppColors.gold,
                icon: Icons.emoji_events,
                iconColor: AppColors.gold,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  const _InfoColumn({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final String value;
  final Color valueColor;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textTertiary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 4),
            Text(
              '$value credits',
              style: TextStyle(
                color: valueColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
