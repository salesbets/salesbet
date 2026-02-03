import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/features/events/domain/entities/event_participant.dart';

/// Displays a list of event participants with avatars, names, odds,
/// and visual progress bars toward their target scores.
///
/// Used on the event detail screen to show all competing teams or athletes
/// and their current standing in the event.
class EventParticipantsList extends StatelessWidget {
  const EventParticipantsList({
    super.key,
    required this.participants,
    this.winnerId,
    this.selectedParticipantId,
    this.onParticipantTap,
    this.showProgress = true,
  });

  /// The list of participants to display.
  final List<EventParticipant> participants;

  /// The ID of the winning participant, if the event is completed.
  final String? winnerId;

  /// The currently selected participant ID (for bet placement).
  final String? selectedParticipantId;

  /// Callback when a participant card is tapped.
  final ValueChanged<EventParticipant>? onParticipantTap;

  /// Whether to display progress bars (hide for upcoming events).
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    if (participants.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        child: const Text(
          'No participants yet',
          style: TextStyle(
            color: AppColors.textTertiary,
            fontSize: 14,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text(
            'Participants',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ...participants.map((participant) {
          return _ParticipantTile(
            participant: participant,
            isWinner: participant.id == winnerId,
            isSelected: participant.id == selectedParticipantId,
            onTap: onParticipantTap != null
                ? () => onParticipantTap!(participant)
                : null,
            showProgress: showProgress,
          );
        }),
      ],
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  const _ParticipantTile({
    required this.participant,
    required this.isWinner,
    required this.isSelected,
    required this.showProgress,
    this.onTap,
  });

  final EventParticipant participant;
  final bool isWinner;
  final bool isSelected;
  final bool showProgress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = isWinner
        ? AppColors.gold
        : isSelected
            ? AppColors.primary
            : AppColors.border;

    final backgroundColor = isSelected
        ? AppColors.primary.withValues(alpha: 0.08)
        : AppColors.surface;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          border: Border.all(color: borderColor, width: isWinner ? 2 : 1),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar
                _buildAvatar(),
                const SizedBox(width: 12),

                // Name and type
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              participant.name,
                              style: TextStyle(
                                color: isWinner
                                    ? AppColors.gold
                                    : AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isWinner) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.emoji_events,
                              color: AppColors.gold,
                              size: 18,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        participant.type == 'team' ? 'Team' : 'Athlete',
                        style: const TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                // Odds
                _buildOdds(),

                // Selection indicator
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: isSelected ? AppColors.primary : AppColors.textTertiary,
                    size: 22,
                  ),
                ],
              ],
            ),

            // Progress bar
            if (showProgress && participant.targetScore > 0) ...[
              const SizedBox(height: 10),
              _buildProgressBar(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isWinner ? AppColors.gold : AppColors.border,
          width: isWinner ? 2 : 1,
        ),
      ),
      child: ClipOval(
        child: participant.imageUrl.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: participant.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: AppColors.surfaceLight,
                  child: const Icon(
                    Icons.person,
                    color: AppColors.textTertiary,
                    size: 24,
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.surfaceLight,
                  child: const Icon(
                    Icons.person,
                    color: AppColors.textTertiary,
                    size: 24,
                  ),
                ),
              )
            : Container(
                color: AppColors.surfaceLight,
                child: const Icon(
                  Icons.person,
                  color: AppColors.textTertiary,
                  size: 24,
                ),
              ),
      ),
    );
  }

  Widget _buildOdds() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        '${participant.odds.toStringAsFixed(1)}x',
        style: const TextStyle(
          color: AppColors.accent,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    final percent = participant.progressPercent;
    final scoreText =
        '${participant.currentScore.toStringAsFixed(0)} / ${participant.targetScore.toStringAsFixed(0)}';

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              scoreText,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${(percent * 100).toStringAsFixed(0)}%',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearPercentIndicator(
          padding: EdgeInsets.zero,
          lineHeight: 6,
          percent: percent,
          backgroundColor: AppColors.surfaceLight,
          linearGradient: AppColors.primaryGradient,
          barRadius: const Radius.circular(3),
          animation: true,
          animationDuration: 600,
        ),
      ],
    );
  }
}
