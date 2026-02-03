import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/features/achievements/domain/entities/achievement.dart';
import 'package:sales_bets/features/achievements/presentation/widgets/achievement_progress_ring.dart';

/// A card displaying a single achievement in the grid.
///
/// Visual treatment varies by unlock state and rarity:
/// - **Locked**: Grayscale [ColorFiltered] overlay with a lock icon in the
///   center. The card border uses [AppColors.border].
/// - **Unlocked**: Full colour with a checkmark badge. The card border
///   glows in the rarity colour.
///
/// Rarity border colours:
/// - common   = grey (0xFF6E6E8A)
/// - uncommon = green (0xFF00E676)
/// - rare     = blue (0xFF448AFF)
/// - epic     = purple (0xFF7C4DFF)
/// - legendary = gold (0xFFFFD700)
class AchievementCard extends StatelessWidget {
  const AchievementCard({
    super.key,
    required this.achievement,
    this.onTap,
  });

  /// The achievement to display.
  final Achievement achievement;

  /// Callback when the card is tapped (only for unlocked achievements).
  final VoidCallback? onTap;

  /// Returns the rarity border colour.
  Color get _rarityColor {
    switch (achievement.rarity) {
      case 'common':
        return const Color(0xFF6E6E8A);
      case 'uncommon':
        return const Color(0xFF00E676);
      case 'rare':
        return const Color(0xFF448AFF);
      case 'epic':
        return const Color(0xFF7C4DFF);
      case 'legendary':
        return const Color(0xFFFFD700);
      default:
        return const Color(0xFF6E6E8A);
    }
  }

  /// Returns the Material icon for the achievement based on [iconName].
  IconData get _icon {
    switch (achievement.iconName) {
      case 'emoji_events':
        return Icons.emoji_events_rounded;
      case 'military_tech':
        return Icons.military_tech_rounded;
      case 'star':
        return Icons.star_rounded;
      case 'local_fire_department':
        return Icons.local_fire_department_rounded;
      case 'trending_up':
        return Icons.trending_up_rounded;
      case 'groups':
        return Icons.groups_rounded;
      case 'visibility':
        return Icons.visibility_rounded;
      case 'bolt':
        return Icons.bolt_rounded;
      case 'diamond':
        return Icons.diamond_rounded;
      case 'workspace_premium':
        return Icons.workspace_premium_rounded;
      case 'rocket_launch':
        return Icons.rocket_launch_rounded;
      case 'psychology':
        return Icons.psychology_rounded;
      case 'sports_score':
        return Icons.sports_score_rounded;
      case 'auto_awesome':
        return Icons.auto_awesome_rounded;
      case 'monetization_on':
        return Icons.monetization_on_rounded;
      default:
        return Icons.emoji_events_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUnlocked = achievement.isUnlocked;
    final rarityColor = _rarityColor;

    // Build card content.
    Widget cardContent = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked
              ? rarityColor.withValues(alpha: 0.6)
              : AppColors.border,
          width: isUnlocked ? 1.5 : 1,
        ),
        boxShadow: isUnlocked
            ? [
                BoxShadow(
                  color: rarityColor.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon
          _AchievementIcon(
            icon: _icon,
            rarityColor: rarityColor,
            isUnlocked: isUnlocked,
          ),
          const SizedBox(height: 10),

          // Title
          Text(
            achievement.title,
            style: AppTextStyles.caption.copyWith(
              color: isUnlocked
                  ? AppColors.textPrimary
                  : AppColors.textTertiary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),

          // Description
          Text(
            achievement.description,
            style: TextStyle(
              color: isUnlocked
                  ? AppColors.textSecondary
                  : AppColors.textTertiary.withValues(alpha: 0.7),
              fontSize: 10,
              fontWeight: FontWeight.w400,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // Progress ring
          AchievementProgressRing(
            progress: achievement.progress,
            isUnlocked: isUnlocked,
            radius: 18,
            lineWidth: 3,
            progressColor: rarityColor,
          ),
        ],
      ),
    );

    // Apply grayscale filter for locked achievements.
    if (!isUnlocked) {
      cardContent = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.2126, 0.7152, 0.0722, 0, 0, //
          0.2126, 0.7152, 0.0722, 0, 0, //
          0.2126, 0.7152, 0.0722, 0, 0, //
          0, 0, 0, 1, 0, //
        ]),
        child: cardContent,
      );

      // Overlay the lock icon.
      cardContent = Stack(
        alignment: Alignment.center,
        children: [
          cardContent,
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_rounded,
              color: AppColors.textTertiary,
              size: 16,
            ),
          ),
        ],
      );
    } else {
      // Unlocked: add checkmark badge in top-right corner.
      cardContent = Stack(
        children: [
          cardContent,
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.success.withValues(alpha: 0.3),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 14,
              ),
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: cardContent,
    );
  }
}

/// The achievement icon with conditional styling.
class _AchievementIcon extends StatelessWidget {
  const _AchievementIcon({
    required this.icon,
    required this.rarityColor,
    required this.isUnlocked,
  });

  final IconData icon;
  final Color rarityColor;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: isUnlocked
            ? rarityColor.withValues(alpha: 0.12)
            : AppColors.surfaceLight,
        shape: BoxShape.circle,
        boxShadow: isUnlocked
            ? [
                BoxShadow(
                  color: rarityColor.withValues(alpha: 0.2),
                  blurRadius: 8,
                ),
              ]
            : null,
      ),
      child: Icon(
        icon,
        color: isUnlocked ? rarityColor : AppColors.textTertiary,
        size: 24,
      ),
    );
  }
}
