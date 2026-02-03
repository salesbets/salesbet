import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/router/route_names.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/features/teams/domain/entities/team.dart';
import 'package:sales_bets/features/teams/presentation/providers/leaderboard_provider.dart';
import 'package:sales_bets/features/teams/presentation/widgets/leaderboard_row.dart';

/// Leaderboard screen with sortable rankings and a podium display for top 3.
///
/// Users can sort teams by Wins, Revenue, or Win Rate using a dropdown.
/// The top 3 teams are displayed in a podium layout with gold, silver, and
/// bronze medals. The remaining teams are shown in a numbered list.
class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedSort = ref.watch(leaderboardSortProvider);
    final leaderboardAsync = ref.watch(activeLeaderboardProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
        ),
        title: const Text(
          'Leaderboard',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          // Sort dropdown
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PopupMenuButton<LeaderboardSortBy>(
              onSelected: (sort) {
                ref.read(leaderboardSortProvider.notifier).state = sort;
              },
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.border),
              ),
              offset: const Offset(0, 40),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.sort_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      selectedSort.label,
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_drop_down_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
              itemBuilder: (context) => LeaderboardSortBy.values.map((sort) {
                final isSelected = sort == selectedSort;
                return PopupMenuItem<LeaderboardSortBy>(
                  value: sort,
                  child: Row(
                    children: [
                      if (isSelected)
                        const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: AppColors.primary,
                        )
                      else
                        const SizedBox(width: 16),
                      const SizedBox(width: 8),
                      Text(
                        sort.label,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      body: leaderboardAsync.when(
        data: (teams) {
          if (teams.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.leaderboard_outlined,
                    size: 64,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No teams ranked yet',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Podium for top 3
              if (teams.length >= 3) ...[
                _buildPodium(context, teams),
                const SizedBox(height: 24),
                const Divider(color: AppColors.divider, height: 1),
                const SizedBox(height: 16),
              ],

              // Remaining teams
              ...List.generate(
                teams.length,
                (index) {
                  // Skip top 3 if podium is shown
                  if (teams.length >= 3 && index < 3) return const SizedBox.shrink();

                  final team = teams[index];
                  return LeaderboardRow(
                    rank: index + 1,
                    team: team,
                    statValue: _getStatValue(team, selectedSort),
                    statLabel: selectedSort.label,
                    onTap: () => context.pushNamed(
                      RouteNames.teamDetail,
                      pathParameters: {'teamId': team.id},
                    ),
                  );
                },
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.error,
              ),
              const SizedBox(height: 12),
              Text(
                'Failed to load leaderboard',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => ref.invalidate(activeLeaderboardProvider),
                child: const Text(
                  'Retry',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the podium layout for top 3 teams.
  /// Gold center (tallest), Silver left, Bronze right.
  Widget _buildPodium(BuildContext context, List<Team> teams) {
    final first = teams[0];
    final second = teams[1];
    final third = teams[2];

    return SizedBox(
      height: 240,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd place (Silver) - left
          Expanded(
            child: _podiumColumn(
              context: context,
              team: second,
              rank: 2,
              color: AppColors.silver,
              podiumHeight: 100,
            ),
          ),
          const SizedBox(width: 8),

          // 1st place (Gold) - center
          Expanded(
            child: _podiumColumn(
              context: context,
              team: first,
              rank: 1,
              color: AppColors.gold,
              podiumHeight: 130,
            ),
          ),
          const SizedBox(width: 8),

          // 3rd place (Bronze) - right
          Expanded(
            child: _podiumColumn(
              context: context,
              team: third,
              rank: 3,
              color: AppColors.bronze,
              podiumHeight: 75,
            ),
          ),
        ],
      ),
    );
  }

  Widget _podiumColumn({
    required BuildContext context,
    required Team team,
    required int rank,
    required Color color,
    required double podiumHeight,
  }) {
    return GestureDetector(
      onTap: () => context.pushNamed(
        RouteNames.teamDetail,
        pathParameters: {'teamId': team.id},
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar
          Container(
            width: rank == 1 ? 64 : 52,
            height: rank == 1 ? 64 : 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 3),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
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
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.surfaceLight,
                  child: const Icon(
                    Icons.groups_rounded,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Team name
          Text(
            team.name,
            style: AppTextStyles.label.copyWith(
              color: AppColors.textPrimary,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // Podium block
          Container(
            height: podiumHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color,
                  color.withValues(alpha: 0.6),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.emoji_events_rounded,
                  size: rank == 1 ? 32 : 24,
                  color: Colors.white,
                ),
                const SizedBox(height: 4),
                Text(
                  '$rank',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: rank == 1 ? 28 : 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Returns the formatted stat value for the given sort type.
  String _getStatValue(Team team, LeaderboardSortBy sortBy) {
    switch (sortBy) {
      case LeaderboardSortBy.wins:
        return '${team.stats.totalChallengesWon}';
      case LeaderboardSortBy.revenue:
        return _formatRevenue(team.stats.revenueGenerated);
      case LeaderboardSortBy.winRate:
        return '${team.stats.winRate.toStringAsFixed(1)}%';
    }
  }

  String _formatRevenue(double revenue) {
    if (revenue >= 1000000) {
      return '\$${(revenue / 1000000).toStringAsFixed(1)}M';
    } else if (revenue >= 1000) {
      return '\$${(revenue / 1000).toStringAsFixed(1)}K';
    }
    return '\$${revenue.toStringAsFixed(0)}';
  }
}
