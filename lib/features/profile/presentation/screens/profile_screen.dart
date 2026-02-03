import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/router/route_names.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/core/theme/theme_provider.dart';
import 'package:sales_bets/core/widgets/sb_loading.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_controller.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';
import 'package:sales_bets/features/profile/domain/entities/user_profile.dart';
import 'package:sales_bets/features/profile/presentation/widgets/profile_header.dart';
import 'package:sales_bets/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:sales_bets/features/profile/presentation/widgets/stats_grid.dart';
import 'package:sales_bets/features/wallet/presentation/providers/wallet_provider.dart';

/// The main profile screen displaying user information, stats, and a navigation
/// menu.
///
/// Watches:
/// - [currentUserProvider] for real-time user data (name, stats, etc.).
/// - [walletBalanceProvider] for the current credit balance.
///
/// Includes:
/// - [ProfileHeader] at top with avatar, name, email, member-since date.
/// - [StatsGrid] (2x2): Total Bets, Wins, Win Rate, Credits.
/// - [ProfileMenuSection] with Wallet, My Bets, Achievements, Dark Mode toggle,
///   Notifications, About, and Sign Out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final balanceAsync = ref.watch(walletBalanceProvider);
    final themeNotifier = ref.read(themeProvider.notifier);
    final isDark = ref.watch(themeProvider) != ThemeMode.light;

    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: SbLoading(message: 'Loading profile...'),
      );
    }

    final credits = balanceAsync.value ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Profile Header ─────────────────────────────────────────
            ProfileHeader(
              imageUrl: user.photoUrl,
              name: user.displayName,
              email: user.email,
              memberSince: user.memberSinceFormatted,
              onEditTap: () => context.pushNamed(RouteNames.editProfile),
            ),

            // ── Stats Grid (2x2) ──────────────────────────────────────
            StatsGrid(
              totalBets: user.stats.totalBetsPlaced,
              totalWins: user.stats.totalBetsWon,
              winRate: user.winRateFormatted,
              credits: credits,
            ),
            const SizedBox(height: 24),

            // ── Primary Menu Section ───────────────────────────────────
            ProfileMenuSection(
              items: [
                ProfileMenuItem(
                  icon: Icons.account_balance_wallet,
                  title: 'Wallet',
                  onTap: () => context.pushNamed(RouteNames.wallet),
                ),
                ProfileMenuItem(
                  icon: Icons.receipt_long,
                  title: 'My Bets',
                  onTap: () => context.pushNamed(RouteNames.myBets),
                ),
                ProfileMenuItem(
                  icon: Icons.emoji_events,
                  title: 'Achievements',
                  onTap: () => context.pushNamed(RouteNames.achievements),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Settings Menu Section ──────────────────────────────────
            ProfileMenuSection(
              items: [
                ProfileMenuItem(
                  icon: Icons.dark_mode,
                  title: 'Dark Mode',
                  trailing: Switch.adaptive(
                    value: isDark,
                    onChanged: (_) => themeNotifier.toggleTheme(),
                    activeColor: AppColors.primary,
                    activeTrackColor:
                        AppColors.primary.withValues(alpha: 0.3),
                    inactiveThumbColor: AppColors.textTertiary,
                    inactiveTrackColor:
                        AppColors.surfaceLight.withValues(alpha: 0.5),
                  ),
                  onTap: () => themeNotifier.toggleTheme(),
                ),
                ProfileMenuItem(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  onTap: () => context.pushNamed(RouteNames.notifications),
                ),
                ProfileMenuItem(
                  icon: Icons.info_outline,
                  title: 'About',
                  onTap: () => _showAboutDialog(context),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Sign Out Section ───────────────────────────────────────
            ProfileMenuSection(
              items: [
                ProfileMenuItem(
                  icon: Icons.logout,
                  title: 'Sign Out',
                  isDestructive: true,
                  onTap: () => _handleSignOut(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ── Private helpers ──────────────────────────────────────────────────

  /// Presents a confirmation dialog and signs the user out via
  /// [AuthController.signOut].
  Future<void> _handleSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Text(
          'Sign Out',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }

  /// Shows an informational dialog with the app name, tagline, version,
  /// and support email.
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Text(
          AppConstants.appName,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppConstants.appTagline,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Version ${AppConstants.appVersion}',
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              AppConstants.supportEmail,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Close',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
