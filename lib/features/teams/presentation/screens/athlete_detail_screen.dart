import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/core/widgets/sb_error_widget.dart';
import 'package:sales_bets/core/widgets/sb_loading.dart';
import 'package:sales_bets/features/teams/domain/entities/athlete.dart';
import 'package:sales_bets/features/teams/presentation/providers/teams_provider.dart';

/// Full-page detail screen for an individual sales athlete.
///
/// Displays a large profile photo, name, title, team badge, bio, a 3x2
/// stats grid (Challenges Won, Win Rate, Revenue Generated, Avg Deal Size,
/// Current Streak, Ranking), and specialty chips.
///
/// Watches [athleteDetailProvider(athleteId)] for real-time data.
class AthleteDetailScreen extends ConsumerWidget {
  const AthleteDetailScreen({
    super.key,
    required this.athleteId,
  });

  /// The ID of the athlete to display.
  final String athleteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final athleteAsync = ref.watch(athleteDetailProvider(athleteId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: athleteAsync.when(
        data: (athlete) => _AthleteContent(athlete: athlete),
        loading: () => const SbLoading(message: 'Loading athlete...'),
        error: (error, _) => SbErrorWidget(
          message: 'Failed to load athlete details.',
          onRetry: () => ref.invalidate(athleteDetailProvider(athleteId)),
        ),
      ),
    );
  }
}

/// The scrollable content body for the athlete detail screen.
class _AthleteContent extends StatelessWidget {
  const _AthleteContent({required this.athlete});

  final Athlete athlete;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // ── Collapsing header with large photo ────────────────────────
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.textPrimary,
                size: 20,
              ),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                // Athlete photo (200px visible area)
                CachedNetworkImage(
                  imageUrl: athlete.photoUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: AppColors.surfaceLight,
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.textTertiary,
                      size: 80,
                    ),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.surfaceLight,
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.textTertiary,
                      size: 80,
                    ),
                  ),
                ),
                // Gradient overlay for readability
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppColors.background,
                      ],
                      stops: [0.5, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Body content ──────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Name (24px bold) ─────────────────────────────────
                Text(
                  athlete.name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),

                // ── Title + Team badge ───────────────────────────────
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        athlete.title,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.groups_rounded,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            athlete.teamName,
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.primary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Streak badge (if on a hot streak)
                if (athlete.isOnStreak) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${athlete.stats.currentStreak} Win Streak',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // ── Bio ──────────────────────────────────────────────
                if (athlete.bio != null && athlete.bio!.isNotEmpty) ...[
                  const Text('About', style: AppTextStyles.heading4),
                  const SizedBox(height: 8),
                  Text(
                    athlete.bio!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // ── Stats Grid (3x2) ────────────────────────────────
                const Text('Statistics', style: AppTextStyles.heading4),
                const SizedBox(height: 12),
                _StatsGrid(athlete: athlete),
                const SizedBox(height: 24),

                // ── Specialties ──────────────────────────────────────
                if (athlete.specialties.isNotEmpty) ...[
                  const Text('Specialties', style: AppTextStyles.heading4),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: athlete.specialties
                        .map((s) => _SpecialtyChip(label: s))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                ],

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A 3x2 grid of stat cells for the athlete profile.
class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.athlete});

  final Athlete athlete;

  @override
  Widget build(BuildContext context) {
    final stats = athlete.stats;

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.05,
      children: [
        _StatCell(
          value: '${stats.challengesWon}',
          label: 'Challenges Won',
          icon: Icons.emoji_events_rounded,
          color: AppColors.gold,
        ),
        _StatCell(
          value: '${stats.winRate.toStringAsFixed(1)}%',
          label: 'Win Rate',
          icon: Icons.trending_up_rounded,
          color: AppColors.primary,
        ),
        _StatCell(
          value: athlete.formattedTotalRevenue,
          label: 'Revenue Generated',
          icon: Icons.attach_money_rounded,
          color: AppColors.secondary,
        ),
        _StatCell(
          value: athlete.formattedAvgDeal,
          label: 'Avg Deal Size',
          icon: Icons.handshake_rounded,
          color: AppColors.accent,
        ),
        _StatCell(
          value: '${stats.currentStreak}',
          label: 'Current Streak',
          icon: Icons.local_fire_department_rounded,
          color: AppColors.warning,
        ),
        _StatCell(
          value: '#${stats.ranking}',
          label: 'Ranking',
          icon: Icons.military_tech_rounded,
          color: AppColors.info,
        ),
      ],
    );
  }
}

/// A single stat cell with an icon, value, and label.
class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.labelLarge.copyWith(
              color: color,
              fontSize: 15,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// A rounded chip for displaying a specialty.
class _SpecialtyChip extends StatelessWidget {
  const _SpecialtyChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        label,
        style: AppTextStyles.label.copyWith(
          color: AppColors.accentLight,
          fontSize: 12,
        ),
      ),
    );
  }
}
