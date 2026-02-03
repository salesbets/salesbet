import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/features/streaming/domain/entities/chat_message.dart';
import 'package:sales_bets/features/streaming/presentation/widgets/chat_message_bubble.dart';

/// A semi-transparent overlay widget displaying chat messages.
///
/// Positioned at the bottom of the video player, this widget auto-scrolls
/// to the latest message and applies a fade effect at the top for
/// visual continuity with the video content.
class ChatOverlay extends StatefulWidget {
  const ChatOverlay({
    super.key,
    required this.messages,
    this.maxHeight = 280,
  });

  /// The list of chat messages to display (ordered oldest to newest).
  final List<ChatMessage> messages;

  /// Maximum height of the chat overlay area.
  final double maxHeight;

  @override
  State<ChatOverlay> createState() => _ChatOverlayState();
}

class _ChatOverlayState extends State<ChatOverlay> {
  final ScrollController _scrollController = ScrollController();
  bool _isUserScrolling = false;

  @override
  void didUpdateWidget(covariant ChatOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Auto-scroll to bottom when new messages arrive, unless user is scrolling.
    if (widget.messages.length != oldWidget.messages.length &&
        !_isUserScrolling) {
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: widget.maxHeight),
      child: ShaderMask(
        shaderCallback: (Rect bounds) {
          return LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.white.withValues(alpha: 0.5),
              Colors.white,
            ],
            stops: const [0.0, 0.15, 0.3],
          ).createShader(bounds);
        },
        blendMode: BlendMode.dstIn,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollStartNotification) {
              _isUserScrolling = true;
            } else if (notification is ScrollEndNotification) {
              // Resume auto-scroll when user reaches near the bottom.
              final position = _scrollController.position;
              if (position.pixels >=
                  position.maxScrollExtent - 50) {
                _isUserScrolling = false;
              }
            }
            return false;
          },
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: widget.messages.length,
            shrinkWrap: true,
            itemBuilder: (context, index) {
              final message = widget.messages[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: ChatMessageBubble(message: message),
              );
            },
          ),
        ),
      ),
    );
  }
}
