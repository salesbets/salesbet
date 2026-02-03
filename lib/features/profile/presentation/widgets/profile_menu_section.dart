import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// Data class representing a single item in the profile menu.
class ProfileMenuItem {
  const ProfileMenuItem({
    required this.icon,
    required this.title,
    this.onTap,
    this.trailing,
    this.isDestructive = false,
  });

  /// Leading icon for the menu row.
  final IconData icon;

  /// Title text displayed to the right of the icon.
  final String title;

  /// Callback when the row is tapped.
  final VoidCallback? onTap;

  /// Optional custom trailing widget (e.g. a toggle switch).
  /// When provided the default chevron is hidden.
  final Widget? trailing;

  /// When `true`, the icon and title are tinted red to signal a
  /// destructive action (e.g. sign out).
  final bool isDestructive;
}

/// A grouped column of [ProfileMenuItem]s rendered inside a rounded card
/// with thin dividers between each row.
///
/// ```dart
/// ProfileMenuSection(
///   items: [
///     ProfileMenuItem(icon: Icons.wallet, title: 'Wallet', onTap: () {}),
///     ProfileMenuItem(icon: Icons.logout, title: 'Sign Out', isDestructive: true),
///   ],
/// )
/// ```
class ProfileMenuSection extends StatelessWidget {
  const ProfileMenuSection({
    super.key,
    required this.items,
  });

  /// The list of menu items to display.
  final List<ProfileMenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < items.length; i++) ...[
              _MenuTile(item: items[i]),
              if (i < items.length - 1)
                const Divider(
                  color: AppColors.divider,
                  height: 1,
                  indent: 56,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A single tappable row in the profile menu.
class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.item});

  final ProfileMenuItem item;

  @override
  Widget build(BuildContext context) {
    final iconColor = item.isDestructive
        ? AppColors.error
        : AppColors.textSecondary;
    final titleColor = item.isDestructive
        ? AppColors.error
        : AppColors.textPrimary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        splashColor: AppColors.primary.withValues(alpha: 0.06),
        highlightColor: AppColors.primary.withValues(alpha: 0.03),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          child: Row(
            children: [
              // ── Leading icon (22px) ────────────────────────────────
              Icon(
                item.icon,
                color: iconColor,
                size: 22,
              ),
              const SizedBox(width: 14),

              // ── Title (16px) ───────────────────────────────────────
              Expanded(
                child: Text(
                  item.title,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // ── Trailing widget or chevron ─────────────────────────
              if (item.trailing != null)
                item.trailing!
              else if (!item.isDestructive)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textTertiary,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
