import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/features/teams/presentation/providers/follow_provider.dart';

/// A toggle button for following/unfollowing a team.
///
/// Displays "Follow" (outlined) when not following and "Following" (filled primary)
/// when the user is already following the team. Uses [FollowProvider] for state.
class FollowButton extends ConsumerWidget {
  const FollowButton({
    super.key,
    required this.teamId,
    this.compact = false,
  });

  /// The ID of the team to follow/unfollow.
  final String teamId;

  /// Whether to render a compact version (smaller text, tighter padding).
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followState = ref.watch(followProvider);
    final isFollowing = followState.isFollowing(teamId);

    final height = compact ? 30.0 : 40.0;
    final fontSize = compact ? 12.0 : 14.0;
    final horizontalPadding = compact ? 14.0 : 20.0;

    return SizedBox(
      height: height,
      child: Material(
        color: isFollowing ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(height / 2),
        child: InkWell(
          onTap: () {
            ref.read(followProvider.notifier).toggleFollow(teamId);
          },
          borderRadius: BorderRadius.circular(height / 2),
          splashColor: isFollowing
              ? Colors.white.withValues(alpha: 0.2)
              : AppColors.primary.withValues(alpha: 0.1),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(height / 2),
              border: isFollowing
                  ? null
                  : Border.all(color: AppColors.primary, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isFollowing) ...[
                  Icon(
                    Icons.check_rounded,
                    size: fontSize + 2,
                    color: AppColors.background,
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  isFollowing ? 'Following' : 'Follow',
                  style: TextStyle(
                    color: isFollowing
                        ? AppColors.background
                        : AppColors.primary,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
