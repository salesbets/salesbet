import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/streaming/data/datasources/stream_remote_datasource.dart';
import 'package:sales_bets/features/streaming/data/repositories/stream_repository_impl.dart';
import 'package:sales_bets/features/streaming/domain/entities/live_stream.dart';
import 'package:sales_bets/features/streaming/domain/repositories/stream_repository.dart';

/// Provides the Firestore instance used by stream-related providers.
final streamFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

/// Provides the [StreamRemoteDatasource] backed by Firestore.
final streamRemoteDatasourceProvider =
    Provider<StreamRemoteDatasource>((ref) {
  final firestore = ref.watch(streamFirestoreProvider);
  return StreamRemoteDatasource(firestore: firestore);
});

/// Provides the [StreamRepository] implementation.
final streamRepositoryProvider = Provider<StreamRepository>((ref) {
  final datasource = ref.watch(streamRemoteDatasourceProvider);
  return StreamRepositoryImpl(remoteDatasource: datasource);
});

/// Watches all currently live streams in real time.
final liveStreamsProvider = StreamProvider<List<LiveStream>>((ref) {
  final repository = ref.watch(streamRepositoryProvider);
  return repository.watchLiveStreams();
});

/// Watches all upcoming streams in real time.
final upcomingStreamsProvider = StreamProvider<List<LiveStream>>((ref) {
  final repository = ref.watch(streamRepositoryProvider);
  return repository.watchUpcomingStreams();
});

/// Watches a single stream by ID in real time.
///
/// Usage: `ref.watch(streamDetailProvider('stream_id'))`
final streamDetailProvider =
    StreamProvider.family<LiveStream, String>((ref, streamId) {
  final repository = ref.watch(streamRepositoryProvider);
  return repository.watchStream(streamId);
});
