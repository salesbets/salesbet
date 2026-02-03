import 'package:sales_bets/features/streaming/domain/entities/chat_message.dart';

/// Abstract repository defining the contract for chat operations.
///
/// This interface decouples the domain layer from the data layer
/// for real-time chat within live streams.
abstract class ChatRepository {
  /// Watches chat messages for a specific stream in real time.
  ///
  /// Returns the most recent [limit] messages, ordered by creation time
  /// (newest first in Firestore, reversed for display).
  Stream<List<ChatMessage>> watchMessages(
    String streamId, {
    int limit = 100,
  });

  /// Sends a new chat message to a stream's message subcollection.
  ///
  /// Creates a new document in `streams/{streamId}/messages` with
  /// the provided user information and text.
  Future<void> sendMessage(
    String streamId,
    String userId,
    String userName,
    String? userAvatarUrl,
    String text,
  );
}
