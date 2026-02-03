import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/features/streaming/presentation/providers/chat_provider.dart';
import 'package:sales_bets/features/streaming/presentation/providers/stream_player_provider.dart';
import 'package:sales_bets/features/streaming/presentation/providers/streams_provider.dart';
import 'package:sales_bets/features/streaming/presentation/widgets/chat_input_bar.dart';
import 'package:sales_bets/features/streaming/presentation/widgets/chat_overlay.dart';
import 'package:sales_bets/features/streaming/presentation/widgets/stream_share_button.dart';
import 'package:sales_bets/features/streaming/presentation/widgets/video_player_widget.dart';
import 'package:sales_bets/features/streaming/presentation/widgets/viewer_count_badge.dart';
import 'package:sales_bets/features/teams/presentation/providers/follow_provider.dart';

/// Fullscreen stream viewer with video player, chat overlay, and controls.
///
/// Layout:
/// - Chewie video player at top (or fullscreen).
/// - Chat overlay (semi-transparent, auto-scrolling) on bottom half.
/// - Chat input bar at bottom.
/// - Toggle chat visibility, share, and back button overlays.
/// - Viewer count and stream title overlays.
class StreamViewerScreen extends ConsumerStatefulWidget {
  const StreamViewerScreen({
    super.key,
    required this.streamId,
  });

  /// The ID of the stream to display.
  final String streamId;

  @override
  ConsumerState<StreamViewerScreen> createState() =>
      _StreamViewerScreenState();
}

class _StreamViewerScreenState extends ConsumerState<StreamViewerScreen> {
  @override
  void initState() {
    super.initState();
    // Set preferred landscape orientation for immersive viewing.
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    // Restore portrait orientation on exit.
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final streamAsync = ref.watch(streamDetailProvider(widget.streamId));
    final playerState = ref.watch(streamPlayerProvider(widget.streamId));
    final chatAsync = ref.watch(chatMessagesProvider(widget.streamId));
    final chatControllerState =
        ref.watch(chatControllerProvider(widget.streamId));

    return Scaffold(
      backgroundColor: Colors.black,
      body: streamAsync.when(
        data: (stream) {
          return Column(
            children: [
              // Video player area with overlays
              Expanded(
                child: Stack(
                  children: [
                    // Video player (fills available space)
                    Positioned.fill(
                      child: VideoPlayerWidget(
                        videoUrl: stream.videoUrl,
                        autoPlay: true,
                        showControls: true,
                      ),
                    ),

                    // Back button (top left)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 8,
                      left: 12,
                      child: GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color:
                                AppColors.background.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),

                    // Stream title overlay (top center)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 14,
                      left: 60,
                      right: 100,
                      child: Text(
                        stream.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          shadows: [
                            Shadow(
                              color: Colors.black54,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Viewer count badge (top right)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 10,
                      right: 56,
                      child:
                          ViewerCountBadge(count: stream.viewerCount),
                    ),

                    // Share button (top right corner)
                    if (stream.isShareable)
                      Positioned(
                        top: MediaQuery.of(context).padding.top + 8,
                        right: 12,
                        child: StreamShareButton(
                          title: stream.title,
                          shareUrl: stream.shareUrl,
                        ),
                      ),

                    // Toggle chat button (right side, middle)
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: GestureDetector(
                        onTap: () => ref
                            .read(streamPlayerProvider(widget.streamId)
                                .notifier)
                            .toggleChat(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: playerState.isChatVisible
                                ? AppColors.primary.withValues(alpha: 0.8)
                                : AppColors.background
                                    .withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            playerState.isChatVisible
                                ? Icons.chat_bubble_rounded
                                : Icons.chat_bubble_outline_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),

                    // Chat overlay (bottom half of video)
                    if (playerState.isChatVisible)
                      Positioned(
                        left: 0,
                        right: 56,
                        bottom: 0,
                        child: chatAsync.when(
                          data: (messages) => ChatOverlay(
                            messages: messages,
                            maxHeight:
                                MediaQuery.of(context).size.height * 0.35,
                          ),
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                      ),
                  ],
                ),
              ),

              // Chat input bar
              if (playerState.isChatVisible)
                ChatInputBar(
                  isSending: chatControllerState.isSending,
                  onSend: (text) {
                    // Use the current user ID. Falls back gracefully if not set.
                    String userId;
                    String userName;
                    String? userAvatarUrl;
                    try {
                      userId = ref.read(currentUserIdProvider);
                      // Attempt to read user profile data from providers.
                      userName = 'User';
                      userAvatarUrl = null;
                    } catch (_) {
                      userId = 'anonymous';
                      userName = 'Anonymous';
                      userAvatarUrl = null;
                    }

                    ref
                        .read(chatControllerProvider(widget.streamId)
                            .notifier)
                        .sendMessage(
                          userId: userId,
                          userName: userName,
                          userAvatarUrl: userAvatarUrl,
                          text: text,
                        );
                  },
                ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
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
                'Failed to load stream',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () =>
                    ref.invalidate(streamDetailProvider(widget.streamId)),
                child: const Text(
                  'Retry',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text(
                  'Go Back',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
