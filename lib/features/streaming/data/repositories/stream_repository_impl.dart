import 'package:sales_bets/features/streaming/data/datasources/stream_remote_datasource.dart';
import 'package:sales_bets/features/streaming/domain/entities/live_stream.dart';
import 'package:sales_bets/features/streaming/domain/repositories/stream_repository.dart';

/// Concrete implementation of [StreamRepository] backed by Firestore.
///
/// Delegates all data operations to [StreamRemoteDatasource] and maps
/// data models to domain entities.
class StreamRepositoryImpl implements StreamRepository {
  final StreamRemoteDatasource _remoteDatasource;

  StreamRepositoryImpl({required StreamRemoteDatasource remoteDatasource})
      : _remoteDatasource = remoteDatasource;

  @override
  Stream<List<LiveStream>> watchLiveStreams() {
    return _remoteDatasource
        .watchLiveStreams()
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Stream<List<LiveStream>> watchUpcomingStreams() {
    return _remoteDatasource
        .watchUpcomingStreams()
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Stream<LiveStream> watchStream(String streamId) {
    return _remoteDatasource
        .watchStream(streamId)
        .map((model) => model.toEntity());
  }
}
