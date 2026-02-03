import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/widgets/sb_app_bar.dart';
import 'package:sales_bets/features/auth/presentation/providers/auth_provider.dart';
import 'package:sales_bets/features/betting/presentation/providers/betting_provider.dart';
import 'package:sales_bets/features/betting/presentation/widgets/bet_card.dart';

/// Screen displaying the user's bets organized into Active and History tabs.
///
/// - **Active tab**: Shows pending bets that are awaiting results.
/// - **History tab**: Shows all bets including won, lost, and cancelled.
///
/// Each tab has its own empty state with contextual messaging.
class MyBetsScreen extends ConsumerWidget {
  const MyBetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(currentUserIdProvider);

    // Guard: must be logged in to see bets
    if (userId == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: const SbAppBar(
          title: 'My Bets',
          showCredits: false,
        ),
        body: const Center(
          child: Text(
            'Please log in to view your bets',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const SbAppBar(
          title: 'My Bets',
          showCredits: false,
        ),
        body: Column(
          children: [
            // Tab bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                dividerColor: Colors.transparent,
                labelColor: AppColors.background,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                padding: const EdgeInsets.all(2),
                tabs: const [
                  Tab(text: 'Active'),
                  Tab(text: 'History'),
                ],
              ),
            ),

            // Tab views
            Expanded(
              child: TabBarView(
                children: [
                  _ActiveBetsTab(userId: userId),
                  _BetHistoryTab(userId: userId),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Active bets tab showing only pending bets.
class _ActiveBetsTab extends ConsumerWidget {
  const _ActiveBetsTab({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final betsAsync = ref.watch(activeBetsProvider(userId));

    return betsAsync.when(
      loading: () => const _ShimmerList(),
      error: (error, stack) => _ErrorState(
        onRetry: () => ref.invalidate(activeBetsProvider(userId)),
      ),
      data: (bets) {
        if (bets.isEmpty) {
          return const _EmptyState(
            icon: Icons.receipt_long,
            title: 'No active bets',
            subtitle: 'Place a bet on an event to see it here.\nYour active bets will show up in real-time.',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(activeBetsProvider(userId));
            await Future.delayed(const Duration(milliseconds: 500));
          },
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 100),
            itemCount: bets.length,
            itemBuilder: (context, index) {
              return BetCard(bet: bets[index]);
            },
          ),
        );
      },
    );
  }
}

/// Bet history tab showing all past bets.
class _BetHistoryTab extends ConsumerWidget {
  const _BetHistoryTab({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final betsAsync = ref.watch(betHistoryProvider(userId));

    return betsAsync.when(
      loading: () => const _ShimmerList(),
      error: (error, stack) => _ErrorState(
        onRetry: () => ref.invalidate(betHistoryProvider(userId)),
      ),
      data: (bets) {
        if (bets.isEmpty) {
          return const _EmptyState(
            icon: Icons.history,
            title: 'No bet history',
            subtitle: 'Your completed bets will appear here.\nStart betting to build your track record!',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(betHistoryProvider(userId));
            await Future.delayed(const Duration(milliseconds: 500));
          },
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 100),
            itemCount: bets.length,
            itemBuilder: (context, index) {
              return BetCard(bet: bets[index]);
            },
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: AppColors.textTertiary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: 12),
            const Text(
              'Failed to load bets',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.buttonBorderRadius,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerList extends StatelessWidget {
  const _ShimmerList();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 100),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            height: 110,
            margin: const EdgeInsets.symmetric(
              horizontal: AppConstants.horizontalPadding,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius:
                  BorderRadius.circular(AppConstants.cardBorderRadius),
            ),
          );
        },
      ),
    );
  }
}
