import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/core/widgets/sb_loading.dart';
import 'package:sales_bets/features/achievements/presentation/providers/achievements_provider.dart';
import 'package:sales_bets/features/achievements/presentation/widgets/achievement_card.dart';
import 'package:sales_bets/features/achievements/presentation/widgets/achievement_unlock_dialog.dart';

/// Screen displaying all achievements in a filterable two-column grid.
///
/// Features:
/// - "X/Y Unlocked" header showing progress.
/// - Filter chips: All, Betting, Social, Milestone.
/// - Responsive 2-column grid of [AchievementCard] widgets.
/// - Tapping an unlocked achievement shows the unlock dialog.
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredAsync = ref.watch(filteredAchievementsProvider);
    final activeFilter = ref.watch(achievementFilterProvider);
    final unlockedCount = ref.watch(unlockedCountProvider);
    final totalCount = ref.watch(totalAchievementsCountProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Achievements',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: Column(
        children: [
          // ── Unlock count header ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        color: AppColors.gold,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$unlockedCount/$totalCount Unlocked',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Filter chips ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All',
                    isActive: activeFilter == 'all',
                    onTap: () => ref
                        .read(achievementFilterProvider.notifier)
                        .state = 'all',
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Betting',
                    isActive: activeFilter == 'betting',
                    onTap: () => ref
                        .read(achievementFilterProvider.notifier)
                        .state = 'betting',
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Social',
                    isActive: activeFilter == 'social',
                    onTap: () => ref
                        .read(achievementFilterProvider.notifier)
                        .state = 'social',
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Milestone',
                    isActive: activeFilter == 'milestone',
                    onTap: () => ref
                        .read(achievementFilterProvider.notifier)
                        .state = 'milestone',
                  ),
                ],
              ),
            ),
          ),

          // ── Achievement grid (2 columns) ────────────────────────────────
          Expanded(
            child: filteredAsync.when(
              data: (achievements) {
                if (achievements.isEmpty) {
                  return _EmptyAchievements();
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.82,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: achievements.length,
                  itemBuilder: (context, index) {
                    final achievement = achievements[index];
                    return AchievementCard(
                      achievement: achievement,
                      onTap: achievement.isUnlocked
                          ? () => AchievementUnlockDialog.show(
                                context,
                                achievement,
                              )
                          : null,
                    );
                  },
                );
              },
              loading: () => const SbLoading(
                message: 'Loading achievements...',
                fullScreen: false,
              ),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load achievements',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Private widgets ──────────────────────────────────────────────────────────

/// A filter chip for the achievements screen.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primary.withValues(alpha: 0.15)
              : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? AppColors.primary.withValues(alpha: 0.4)
                : AppColors.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? AppColors.primary : AppColors.textSecondary,
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// Empty state for the achievements grid.
class _EmptyAchievements extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.surfaceLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emoji_events_outlined,
                color: AppColors.textTertiary,
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No achievements in this category',
              style: AppTextStyles.heading4.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different filter to see more achievements.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
