import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/router/route_names.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/features/events/domain/entities/event.dart';
import 'package:sales_bets/features/events/presentation/widgets/event_countdown.dart';
import 'package:sales_bets/features/events/presentation/widgets/event_status_chip.dart';

/// A card widget summarising a single event in the events list.
///
/// Shows a thumbnail image, title, category and status chips,
/// participant count, countdown timer, and a "Bet Now" quick action.
/// Tapping the card navigates to the event detail screen.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
  });

  /// The event to display.
  final Event event;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.pushNamed(
        RouteNames.eventDetail,
        pathParameters: {'eventId': event.id},
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppConstants.horizontalPadding,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image header
            _buildImageHeader(),

            // Content
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    event.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // Chips row
                  Row(
                    children: [
                      _buildCategoryChip(),
                      const SizedBox(width: 8),
                      EventStatusChip(status: event.status, compact: true),
                      const Spacer(),
                      // Participant count
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.people_outline,
                            size: 14,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${event.participants.length}',
                            style: const TextStyle(
                              color: AppColors.textTertiary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Bottom row: countdown / result + bet now
                  Row(
                    children: [
                      Expanded(child: _buildTimingInfo()),
                      if (event.isBettable) _buildBetNowButton(context),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageHeader() {
    return SizedBox(
      height: 140,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image
          if (event.imageUrl != null && event.imageUrl!.isNotEmpty)
            CachedNetworkImage(
              imageUrl: event.imageUrl!,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: AppColors.surfaceLight,
                child: const Center(
                  child: Icon(
                    Icons.event,
                    color: AppColors.textTertiary,
                    size: 32,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: AppColors.surfaceLight,
                child: const Center(
                  child: Icon(
                    Icons.event,
                    color: AppColors.textTertiary,
                    size: 32,
                  ),
                ),
              ),
            )
          else
            Container(
              decoration: const BoxDecoration(
                gradient: AppColors.cardGradient,
              ),
              child: const Center(
                child: Icon(
                  Icons.event,
                  color: AppColors.textTertiary,
                  size: 40,
                ),
              ),
            ),

          // Gradient overlay
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 60,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.surface.withValues(alpha: 0.9),
                  ],
                ),
              ),
            ),
          ),

          // Bets placed badge
          if (event.totalBetsPlaced > 0)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      size: 12,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${event.totalBetsPlaced} bets',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        event.categoryLabel,
        style: const TextStyle(
          color: AppColors.secondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTimingInfo() {
    if (event.isUpcoming) {
      return EventCountdown(
        targetTime: event.startTime,
        compact: true,
        prefix: 'Starts in ',
      );
    }

    if (event.isLive) {
      return EventCountdown(
        targetTime: event.endTime,
        compact: true,
        prefix: 'Ends in ',
        completedText: 'Ending soon',
      );
    }

    if (event.isCompleted && event.winner != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.emoji_events,
            size: 14,
            color: AppColors.gold,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              event.winner!.name,
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildBetNowButton(BuildContext context) {
    return GestureDetector(
      onTap: () => context.pushNamed(
        RouteNames.placeBet,
        pathParameters: {'eventId': event.id},
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
        ),
        child: const Text(
          'Bet Now',
          style: TextStyle(
            color: AppColors.background,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
