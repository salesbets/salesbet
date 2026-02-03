import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_message.freezed.dart';
part 'chat_message.g.dart';

/// Core domain entity representing a chat message in a live stream.
///
/// Messages can be regular text, system announcements, bet notifications,
/// or celebration messages, each with distinct visual styling.
@freezed
abstract class ChatMessage with _$ChatMessage {
  const ChatMessage._();

  const factory ChatMessage({
    /// Unique identifier for this message.
    required String id,

    /// ID of the user who sent this message.
    required String userId,

    /// Display name of the sender.
    required String userName,

    /// URL to the sender's avatar image.
    String? userAvatarUrl,

    /// The message text content.
    required String text,

    /// Message type determining visual style:
    /// 'text' (default), 'system', 'bet_placed', 'celebration'.
    @Default('text') String type,

    /// When this message was sent.
    required DateTime createdAt,
  }) = _ChatMessage;

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);

  /// Whether this is a regular text message.
  bool get isText => type == 'text';

  /// Whether this is a system announcement.
  bool get isSystem => type == 'system';

  /// Whether this is a bet placed notification.
  bool get isBetPlaced => type == 'bet_placed';

  /// Whether this is a celebration message.
  bool get isCelebration => type == 'celebration';
}
