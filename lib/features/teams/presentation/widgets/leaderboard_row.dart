import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/features/teams/domain/entities/team.dart';

/// A single row in the leaderboard list.
///
/// Displays the rank number (with gold/silver/bronze highlights for top 3),
/// team logo, team name, and the key stat value based on the current sort.
class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({
    super.key,
    required this.rank,
    required this.team,
    required this.statValue,
    required this.statLabel,
    this.onTap,
  });

  /// The rank position (1-indexed).
  final int rank;

  /// The team to display.
  final Team team;

  /// The formatted stat value to show (e.g. "12", "85.2%", "\$1.2M").
  final String statValue;

  /// Label for the stat (e.g. "Wins", "Revenue", "Win Rate").
  final String statLabel;

  /// Callback when the row is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isTopThree = rank <= 3;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isTopThree
              ? _rankColor.withValues(alpha: 0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isTopThree
                ? _rankColor.withValues(alpha: 0.3)
                : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Rank badge
            SizedBox(
              width: 36,
              child: isTopThree
                  ? _buildMedalBadge()
                  : Text(
                      '$rank',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
            ),
            const SizedBox(width: 12),

            // Team logo
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isTopThree
                      ? _rankColor.withValues(alpha: 0.4)
                      : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: team.logoUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: AppColors.surfaceLight,
                    child: const Icon(
                      Icons.groups_rounded,
                      color: AppColors.textTertiary,
                      size: 20,
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppColors.surfaceLight,
                    child: const Icon(
                      Icons.groups_rounded,
                      color: AppColors.textTertiary,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Team name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    team.name,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: isTopThree ? _rankColor : AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    team.categoryLabel,
                    style: AppTextStyles.caption.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Stat value
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  statValue,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: isTopThree ? _rankColor : AppColors.primary,
                    fontSize: 16,
                  ),
                ),
                Text(
                  statLabel,
                  style: AppTextStyles.caption.copyWith(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Returns the color for the current rank position.
  Color get _rankColor {
    switch (rank) {
      case 1:
        return AppColors.gold;
      case 2:
        return AppColors.silver;
      case 3:
        return AppColors.bronze;
      default:
        return AppColors.textSecondary;
    }
  }

  /// Builds a medal badge for top 3 positions.
  Widget _buildMedalBadge() {
    final IconData icon;
    switch (rank) {
      case 1:
        icon = Icons.emoji_events_rounded;
        break;
      case 2:
        icon = Icons.emoji_events_rounded;
        break;
      case 3:
        icon = Icons.emoji_events_rounded;
        break;
      default:
        icon = Icons.circle;
    }

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            _rankColor,
            _rankColor.withValues(alpha: 0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        icon,
        size: 18,
        color: Colors.white,
      ),
    );
  }
}
