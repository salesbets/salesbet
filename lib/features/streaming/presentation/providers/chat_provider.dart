import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/features/streaming/data/datasources/chat_remote_datasource.dart';
import 'package:sales_bets/features/streaming/data/repositories/chat_repository_impl.dart';
import 'package:sales_bets/features/streaming/domain/entities/chat_message.dart';
import 'package:sales_bets/features/streaming/domain/repositories/chat_repository.dart';

/// Provides the [ChatRemoteDatasource] backed by Firestore.
final chatRemoteDatasourceProvider = Provider<ChatRemoteDatasource>((ref) {
  return ChatRemoteDatasource(firestore: FirebaseFirestore.instance);
});

/// Provides the [ChatRepository] implementation.
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final datasource = ref.watch(chatRemoteDatasourceProvider);
  return ChatRepositoryImpl(remoteDatasource: datasource);
});

/// Watches chat messages for a specific stream in real time.
///
/// Usage: `ref.watch(chatMessagesProvider('stream_id'))`
final chatMessagesProvider =
    StreamProvider.family<List<ChatMessage>, String>((ref, streamId) {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.watchMessages(
    streamId,
    limit: AppConstants.chatMessageLimit,
  );
});

/// State for the chat controller tracking send status and errors.
class ChatControllerState {
  final bool isSending;
  final String? error;

  const ChatControllerState({
    this.isSending = false,
    this.error,
  });

  ChatControllerState copyWith({
    bool? isSending,
    String? error,
  }) {
    return ChatControllerState(
      isSending: isSending ?? this.isSending,
      error: error,
    );
  }
}

/// Notifier for managing chat message sending within a stream.
///
/// Provides an async [sendMessage] method that handles loading state,
/// success, and error scenarios.
class ChatController extends Notifier<ChatControllerState> {
  ChatController(this._streamId);

  final String _streamId;
  late final ChatRepository _repository;

  @override
  ChatControllerState build() {
    _repository = ref.watch(chatRepositoryProvider);
    return const ChatControllerState();
  }

  /// Sends a text message to the stream's chat.
  ///
  /// Validates message length against [AppConstants.maxChatMessageLength].
  /// Sets [isSending] to true during the operation and handles errors.
  Future<void> sendMessage({
    required String userId,
    required String userName,
    String? userAvatarUrl,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    if (trimmed.length > AppConstants.maxChatMessageLength) return;

    state = state.copyWith(isSending: true, error: null);

    try {
      await _repository.sendMessage(
        _streamId,
        userId,
        userName,
        userAvatarUrl,
        trimmed,
      );
      state = state.copyWith(isSending: false);
    } catch (e) {
      state = state.copyWith(
        isSending: false,
        error: 'Failed to send message. Please try again.',
      );
    }
  }
}

/// Provides a [ChatController] scoped to a specific stream.
///
/// Usage: `ref.watch(chatControllerProvider('stream_id'))`
final chatControllerProvider = NotifierProvider.family<ChatController,
    ChatControllerState, String>((streamId) => ChatController(streamId));
