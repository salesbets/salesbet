import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/widgets/sb_avatar.dart';

/// A profile header widget displaying the user's avatar, name, email,
/// and membership date.
///
/// Renders an [SbAvatar] (size 80) at the top, followed by the display
/// name (20px bold white), email (14px textSecondary), and a
/// "Member since ..." subtitle (12px textTertiary). An edit icon button
/// is shown in the top-right of the avatar.
///
/// ```dart
/// ProfileHeader(
///   imageUrl: user.photoUrl,
///   name: user.displayName,
///   email: user.email,
///   memberSince: user.memberSinceFormatted,
///   onEditTap: () => navigateToEdit(),
/// )
/// ```
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    this.imageUrl,
    required this.name,
    required this.email,
    required this.memberSince,
    this.onEditTap,
  });

  /// URL of the user's profile photo (nullable for initials fallback).
  final String? imageUrl;

  /// Full display name.
  final String name;

  /// Email address.
  final String email;

  /// Pre-formatted member-since string (e.g. "Member since Jan 2024").
  final String memberSince;

  /// Callback when the edit icon button is tapped.
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        children: [
          // ── Avatar with edit overlay ────────────────────────────────
          Stack(
            children: [
              SbAvatar(
                imageUrl: imageUrl,
                name: name,
                size: 80,
                borderColor: AppColors.primary.withValues(alpha: 0.3),
                borderWidth: 2,
              ),
              if (onEditTap != null)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: onEditTap,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.background,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        size: 14,
                        color: AppColors.background,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Display name (20px bold white) ─────────────────────────
          Text(
            name,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),

          // ── Email (14px textSecondary) ──────────────────────────────
          Text(
            email,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),

          // ── Member since (12px textTertiary) ───────────────────────
          Text(
            memberSince,
            style: const TextStyle(
              color: AppColors.textTertiary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
