import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/router/route_names.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/widgets/sb_app_bar.dart';
import 'package:sales_bets/core/widgets/sb_section_header.dart';
import 'package:sales_bets/features/events/presentation/providers/events_provider.dart';
import 'package:sales_bets/features/home/presentation/providers/home_provider.dart';
import 'package:sales_bets/features/home/presentation/widgets/credit_summary_card.dart';
import 'package:sales_bets/features/home/presentation/widgets/featured_event_carousel.dart';
import 'package:sales_bets/features/home/presentation/widgets/live_now_banner.dart';
import 'package:sales_bets/features/home/presentation/widgets/trending_teams_section.dart';
import 'package:sales_bets/features/teams/presentation/providers/teams_provider.dart';

/// The home screen serving as the main Sales Bets dashboard.
///
/// Scrollable layout with:
/// - [SbAppBar] with title, credits display, and notification bell.
/// - [CreditSummaryCard] showing balance prominently.
/// - "Live Now" section with [LiveNowBanner].
/// - "Featured Events" section with [FeaturedEventCarousel].
/// - "Trending Teams" section with [TrendingTeamsSection].
///
/// Wrapped in a [RefreshIndicator] that invalidates all relevant providers.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(homeDashboardProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: SbAppBar(
        title: AppConstants.appName,
        showCredits: true,
        creditBalance: dashboard.balance,
        showNotifications: true,
        onNotificationTap: () => context.pushNamed(RouteNames.notifications),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(featuredEventsProvider);
          ref.invalidate(liveEventsProvider);
          ref.invalidate(eventsProvider);
          ref.invalidate(teamsProvider);
          // Give streams a moment to re-establish.
          await Future.delayed(const Duration(milliseconds: 500));
        },
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // ── Credit summary card ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 20),
              child: CreditSummaryCard(
                balance: dashboard.balance,
                onTap: () => context.pushNamed(RouteNames.wallet),
              ),
            ),

            // ── Live Now ────────────────────────────────────────────────
            SbSectionHeader(
              title: 'Live Now',
              onSeeAll: () => context.pushNamed(RouteNames.events),
            ),
            LiveNowBanner(
              liveEvents: dashboard.liveEvents,
              onEventTap: (event) => context.pushNamed(
                RouteNames.eventDetail,
                pathParameters: {'id': event.id},
              ),
            ),
            const SizedBox(height: 24),

            // ── Featured Events ─────────────────────────────────────────
            SbSectionHeader(
              title: 'Featured Events',
              onSeeAll: () => context.pushNamed(RouteNames.events),
            ),
            FeaturedEventCarousel(
              events: dashboard.featuredEvents,
              onEventTap: (event) => context.pushNamed(
                RouteNames.eventDetail,
                pathParameters: {'id': event.id},
              ),
            ),
            const SizedBox(height: 24),

            // ── Trending Teams ──────────────────────────────────────────
            SbSectionHeader(
              title: 'Trending Teams',
              onSeeAll: () => context.pushNamed(RouteNames.teams),
            ),
            TrendingTeamsSection(
              teams: dashboard.teams,
              onTeamTap: (team) => context.pushNamed(
                RouteNames.teamDetail,
                pathParameters: {'id': team.id},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
