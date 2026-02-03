import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/core/widgets/sb_button.dart';
import 'package:sales_bets/core/widgets/sb_card.dart';
import 'package:sales_bets/features/events/domain/entities/event.dart';

/// A compact card showing an event with its first two participants
/// side by side, each with odds and a small "Bet" button.
///
/// Used in the "Quick Bets" section of the home screen for rapid
/// bet placement. Built on top of [SbCard] for consistent styling.
class QuickBetCard extends StatelessWidget {
  const QuickBetCard({
    super.key,
    required this.event,
    this.onBetTap,
  });

  /// The event to display.
  final Event event;

  /// Called when a participant's "Bet" button is tapped.
  /// Receives the event and the tapped participant's ID.
  final void Function(Event event, String participantId)? onBetTap;

  @override
  Widget build(BuildContext context) {
    final participants = event.participants.take(2).toList();
    if (participants.isEmpty) return const SizedBox.shrink();

    return SbCard(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Event title + category chip ────────────────────────────
          Row(
            children: [
              Expanded(
                child: Text(
                  event.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  event.categoryLabel,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ── Participants row ───────────────────────────────────────
          Row(
            children: [
              // Participant 1
              Expanded(
                child: _ParticipantBetOption(
                  name: participants[0].name,
                  odds: participants[0].odds,
                  alignment: CrossAxisAlignment.start,
                  onBet: () => onBetTap?.call(event, participants[0].id),
                ),
              ),

              // VS divider
              if (participants.length > 1) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surfaceLight,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: Text(
                        'VS',
                        style: TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),

                // Participant 2
                Expanded(
                  child: _ParticipantBetOption(
                    name: participants[1].name,
                    odds: participants[1].odds,
                    alignment: CrossAxisAlignment.end,
                    onBet: () => onBetTap?.call(event, participants[1].id),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// A single participant column: name, odds, and a small "Bet" button.
class _ParticipantBetOption extends StatelessWidget {
  const _ParticipantBetOption({
    required this.name,
    required this.odds,
    required this.onBet,
    this.alignment = CrossAxisAlignment.start,
  });

  final String name;
  final double odds;
  final VoidCallback onBet;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final textAlign =
        alignment == CrossAxisAlignment.end ? TextAlign.right : TextAlign.left;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        // Name
        Text(
          name,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
        ),
        const SizedBox(height: 4),

        // Odds
        Text(
          '${odds.toStringAsFixed(1)}x',
          style: AppTextStyles.odds.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 8),

        // Bet button
        SbButton(
          label: 'Bet',
          size: SbButtonSize.small,
          onPressed: onBet,
        ),
      ],
    );
  }
}
