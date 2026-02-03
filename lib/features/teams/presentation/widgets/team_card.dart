import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/features/teams/domain/entities/team.dart';
import 'package:sales_bets/features/teams/presentation/widgets/follow_button.dart';

/// A card widget displaying a team's summary information.
///
/// Shows the team logo, name, category chip, win rate, follower count,
/// and a compact follow button. Designed for use in grid layouts.
class TeamCard extends ConsumerWidget {
  const TeamCard({
    super.key,
    required this.team,
    this.onTap,
  });

  /// The team to display.
  final Team team;

  /// Callback when the card is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Team logo
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    width: 2,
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
                        size: 28,
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.surfaceLight,
                      child: const Icon(
                        Icons.groups_rounded,
                        color: AppColors.textTertiary,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Team name
              Text(
                team.name,
                style: AppTextStyles.labelLarge,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),

              // Category chip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: _categoryColor(team.category).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  team.categoryLabel,
                  style: AppTextStyles.label.copyWith(
                    color: _categoryColor(team.category),
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Win rate
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    size: 14,
                    color: AppColors.gold,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    team.formattedWinRate,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Follower count
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.people_outline_rounded,
                    size: 14,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatFollowerCount(team.followerCount),
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Compact follow button
              FollowButton(
                teamId: team.id,
                compact: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Returns a color associated with the team category.
  Color _categoryColor(String category) {
    switch (category) {
      case 'sales':
        return AppColors.primary;
      case 'marketing':
        return AppColors.secondary;
      case 'engineering':
        return AppColors.accent;
      case 'support':
        return AppColors.info;
      case 'product':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  /// Formats the follower count with abbreviations for large numbers.
  String _formatFollowerCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M followers';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K followers';
    }
    return '$count followers';
  }
}
