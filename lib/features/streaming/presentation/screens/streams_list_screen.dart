import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/router/route_names.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/features/streaming/domain/entities/live_stream.dart';
import 'package:sales_bets/features/streaming/presentation/providers/streams_provider.dart';
import 'package:sales_bets/features/streaming/presentation/widgets/stream_card.dart';

/// Main screen displaying live and upcoming streams.
///
/// Sections:
/// - "Live Now": Horizontal scroll of stream cards with red LIVE badge.
/// - "Upcoming": Vertical list of upcoming stream cards.
/// Each section has its own empty state when no streams are available.
class StreamsListScreen extends ConsumerWidget {
  const StreamsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveAsync = ref.watch(liveStreamsProvider);
    final upcomingAsync = ref.watch(upcomingStreamsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Streams',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(liveStreamsProvider);
          ref.invalidate(upcomingStreamsProvider);
        },
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // ── Live Now Section ─────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.live,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Live Now',
                      style: AppTextStyles.heading3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              liveAsync.when(
                data: (liveStreams) {
                  if (liveStreams.isEmpty) {
                    return _buildEmptySection(
                      icon: Icons.videocam_off_outlined,
                      message: 'No live streams right now',
                      subMessage: 'Check back later for live content',
                    );
                  }
                  return SizedBox(
                    height: 240,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: liveStreams.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final stream = liveStreams[index];
                        return StreamCard(
                          stream: stream,
                          width: 280,
                          onTap: () => _navigateToViewer(context, stream),
                        );
                      },
                    ),
                  );
                },
                loading: () => const SizedBox(
                  height: 240,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                error: (error, _) => _buildErrorSection(
                  onRetry: () => ref.invalidate(liveStreamsProvider),
                ),
              ),

              const SizedBox(height: 28),

              // ── Upcoming Section ─────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 18,
                      color: AppColors.info,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Upcoming',
                      style: AppTextStyles.heading3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              upcomingAsync.when(
                data: (upcomingStreams) {
                  if (upcomingStreams.isEmpty) {
                    return _buildEmptySection(
                      icon: Icons.event_outlined,
                      message: 'No upcoming streams scheduled',
                      subMessage: 'Stay tuned for new streams',
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: upcomingStreams.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final stream = upcomingStreams[index];
                      return _buildUpcomingRow(context, stream);
                    },
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                error: (error, _) => _buildErrorSection(
                  onRetry: () => ref.invalidate(upcomingStreamsProvider),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  /// Navigates to the stream viewer screen.
  void _navigateToViewer(BuildContext context, LiveStream stream) {
    context.pushNamed(
      RouteNames.streamViewer,
      pathParameters: {'streamId': stream.id},
    );
  }

  /// Builds an upcoming stream row with countdown or scheduled time.
  Widget _buildUpcomingRow(BuildContext context, LiveStream stream) {
    return StreamCard(
      stream: stream,
      onTap: () => _navigateToViewer(context, stream),
    );
  }

  /// Builds an empty state section with icon, message, and sub-message.
  Widget _buildEmptySection({
    required IconData icon,
    required String message,
    String? subMessage,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (subMessage != null) ...[
              const SizedBox(height: 4),
              Text(
                subMessage,
                style: AppTextStyles.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Builds an error section with a retry button.
  Widget _buildErrorSection({required VoidCallback onRetry}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 36,
              color: AppColors.error,
            ),
            const SizedBox(height: 8),
            Text(
              'Failed to load streams',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onRetry,
              child: const Text(
                'Retry',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
