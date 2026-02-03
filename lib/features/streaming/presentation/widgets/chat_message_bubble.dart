import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/features/streaming/domain/entities/chat_message.dart';

/// A single chat message displayed in the stream chat overlay.
///
/// Renders differently based on message type:
/// - **text**: Small avatar + colored username + message text.
/// - **system**: Italic, centered text with muted styling.
/// - **bet_placed**: Gold highlight background with bet notification styling.
/// - **celebration**: Message with party emoji decoration.
class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
  });

  /// The chat message to render.
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) {
      return _buildSystemMessage();
    }
    if (message.isBetPlaced) {
      return _buildBetPlacedMessage();
    }
    if (message.isCelebration) {
      return _buildCelebrationMessage();
    }
    return _buildTextMessage();
  }

  /// Standard text message: avatar + colored username + text.
  Widget _buildTextMessage() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Small avatar
        _buildAvatar(18),
        const SizedBox(width: 6),

        // Username + text
        Expanded(
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${message.userName} ',
                  style: TextStyle(
                    color: _usernameColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: message.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// System message: italic, centered, muted text.
  Widget _buildSystemMessage() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          message.text,
          style: const TextStyle(
            color: AppColors.textTertiary,
            fontSize: 11,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  /// Bet placed message: gold highlight with special styling.
  Widget _buildBetPlacedMessage() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.casino_rounded,
            size: 16,
            color: AppColors.gold,
          ),
          const SizedBox(width: 6),
          _buildAvatar(16),
          const SizedBox(width: 6),
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${message.userName} ',
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: message.text,
                    style: TextStyle(
                      color: AppColors.gold.withValues(alpha: 0.9),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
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

  /// Celebration message: text with party emoji decoration.
  Widget _buildCelebrationMessage() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.1),
            AppColors.accent.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Text(
            '\u{1F389}',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(width: 6),
          _buildAvatar(16),
          const SizedBox(width: 6),
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${message.userName} ',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: message.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Text(
            '\u{1F389}',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  /// Builds a small circular avatar for the message sender.
  Widget _buildAvatar(double size) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: message.userAvatarUrl != null
            ? CachedNetworkImage(
                imageUrl: message.userAvatarUrl!,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Container(
                  color: _usernameColor.withValues(alpha: 0.2),
                  child: Icon(
                    Icons.person_rounded,
                    size: size * 0.6,
                    color: _usernameColor,
                  ),
                ),
              )
            : Container(
                color: _usernameColor.withValues(alpha: 0.2),
                child: Icon(
                  Icons.person_rounded,
                  size: size * 0.6,
                  color: _usernameColor,
                ),
              ),
      ),
    );
  }

  /// Generates a consistent color for the username based on the user ID hash.
  Color get _usernameColor {
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.accent,
      AppColors.info,
      AppColors.success,
      AppColors.warning,
      AppColors.primaryLight,
      AppColors.secondaryLight,
      AppColors.accentLight,
    ];
    final index = message.userId.hashCode.abs() % colors.length;
    return colors[index];
  }
}
