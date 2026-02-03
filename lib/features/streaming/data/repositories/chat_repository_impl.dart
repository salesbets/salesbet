import 'package:sales_bets/features/streaming/data/datasources/chat_remote_datasource.dart';
import 'package:sales_bets/features/streaming/domain/entities/chat_message.dart';
import 'package:sales_bets/features/streaming/domain/repositories/chat_repository.dart';

/// Concrete implementation of [ChatRepository] backed by Firestore.
///
/// Delegates all data operations to [ChatRemoteDatasource] and maps
/// data models to domain entities.
class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDatasource _remoteDatasource;

  ChatRepositoryImpl({required ChatRemoteDatasource remoteDatasource})
      : _remoteDatasource = remoteDatasource;

  @override
  Stream<List<ChatMessage>> watchMessages(
    String streamId, {
    int limit = 100,
  }) {
    return _remoteDatasource
        .watchMessages(streamId, limit: limit)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Future<void> sendMessage(
    String streamId,
    String userId,
    String userName,
    String? userAvatarUrl,
    String text,
  ) {
    return _remoteDatasource.sendMessage(
      streamId,
      userId,
      userName,
      userAvatarUrl,
      text,
    );
  }
}
