import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:intl/intl.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/core/widgets/sb_button.dart';
import 'package:sales_bets/features/achievements/domain/entities/achievement.dart';

/// A celebratory dialog shown when a user unlocks an achievement.
///
/// Features:
/// - Confetti animation at the top.
/// - Large achievement icon.
/// - "Achievement Unlocked!" header.
/// - Achievement title and description.
/// - "+{credits} Credits" reward display.
/// - Dismiss button.
class AchievementUnlockDialog extends StatefulWidget {
  const AchievementUnlockDialog({
    super.key,
    required this.achievement,
  });

  /// The achievement that was just unlocked.
  final Achievement achievement;

  /// Shows the dialog with a scale-in animation.
  static Future<void> show(BuildContext context, Achievement achievement) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss achievement dialog',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) {
        return AchievementUnlockDialog(achievement: achievement);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.elasticOut,
          ),
          child: child,
        );
      },
    );
  }

  @override
  State<AchievementUnlockDialog> createState() =>
      _AchievementUnlockDialogState();
}

class _AchievementUnlockDialogState extends State<AchievementUnlockDialog> {
  late final ConfettiController _confettiController;

  static final _numberFormat = NumberFormat('#,###');

  Color get _rarityColor {
    switch (widget.achievement.rarity) {
      case 'common':
        return AppColors.textTertiary;
      case 'uncommon':
        return AppColors.success;
      case 'rare':
        return AppColors.info;
      case 'epic':
        return AppColors.accent;
      case 'legendary':
        return AppColors.gold;
      default:
        return AppColors.textTertiary;
    }
  }

  IconData get _icon {
    switch (widget.achievement.iconName) {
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
      default:
        return Icons.emoji_events_rounded;
    }
  }

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
    // Start confetti after a brief delay for dramatic effect.
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _confettiController.play();
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rarityColor = _rarityColor;
    final reward = widget.achievement.rewardCredits;

    return Center(
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Dialog content
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: rarityColor.withValues(alpha: 0.4),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: rarityColor.withValues(alpha: 0.2),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Achievement icon
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: rarityColor.withValues(alpha: 0.12),
                      boxShadow: [
                        BoxShadow(
                          color: rarityColor.withValues(alpha: 0.3),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: Icon(
                      _icon,
                      color: rarityColor,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // "Achievement Unlocked!" header
                  Text(
                    'Achievement Unlocked!',
                    style: AppTextStyles.heading3.copyWith(
                      color: rarityColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    widget.achievement.title,
                    style: AppTextStyles.heading4,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  // Description
                  Text(
                    widget.achievement.description,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  // Reward
                  if (reward > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            color: AppColors.gold,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '+${_numberFormat.format(reward)} Credits',
                            style: TextStyle(
                              color: AppColors.gold,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Dismiss button
                  SbButton(
                    label: 'Awesome!',
                    fullWidth: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),

          // Confetti
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            numberOfParticles: 20,
            maxBlastForce: 30,
            minBlastForce: 10,
            gravity: 0.2,
            colors: [
              rarityColor,
              AppColors.gold,
              AppColors.primary,
              AppColors.accent,
              Colors.white,
            ],
          ),
        ],
      ),
    );
  }
}
