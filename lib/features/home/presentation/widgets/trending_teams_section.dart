import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/features/teams/domain/entities/team.dart';

/// A horizontal scroll of compact team cards for the home screen.
///
/// Shows trending / top-performing teams with their rank badge, logo,
/// name, and win rate. Height is 120px. Falls back to an empty-state
/// message when the list is empty.
class TrendingTeamsSection extends StatelessWidget {
  const TrendingTeamsSection({
    super.key,
    required this.teams,
    this.onTeamTap,
  });

  /// The teams to display. Typically the top-ranked subset.
  final List<Team> teams;

  /// Called when a team card is tapped.
  final void Function(Team team)? onTeamTap;

  @override
  Widget build(BuildContext context) {
    if (teams.isEmpty) {
      return _EmptyTeams();
    }

    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: teams.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final team = teams[index];
          return _CompactTeamCard(
            team: team,
            rank: index + 1,
            onTap: () => onTeamTap?.call(team),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  Private widgets
// ═══════════════════════════════════════════════════════════════════════════

/// A compact card for a single team, showing rank badge, logo, name,
/// and win rate.
class _CompactTeamCard extends StatelessWidget {
  const _CompactTeamCard({
    required this.team,
    required this.rank,
    required this.onTap,
  });

  final Team team;
  final int rank;
  final VoidCallback onTap;

  Color get _rankColor {
    switch (rank) {
      case 1:
        return AppColors.gold;
      case 2:
        return AppColors.silver;
      case 3:
        return AppColors.bronze;
      default:
        return AppColors.textTertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 110,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── Team logo with rank badge overlay ────────────────────
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: team.logoUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: AppColors.surfaceLight,
                        child: const Icon(
                          Icons.groups_rounded,
                          color: AppColors.textTertiary,
                          size: 20,
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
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
                // Rank badge
                Positioned(
                  top: -4,
                  right: -6,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _rankColor.withValues(alpha: 0.15),
                      border: Border.all(
                        color: _rankColor.withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '#$rank',
                        style: TextStyle(
                          color: _rankColor,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // ── Team name ───────────────────────────────────────────
            Text(
              team.name,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // ── Win rate ────────────────────────────────────────────
            Text(
              team.formattedWinRate,
              style: const TextStyle(
                color: AppColors.success,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty state when no trending teams are available.
class _EmptyTeams extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.groups_outlined,
              color: AppColors.textTertiary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'No trending teams yet',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
