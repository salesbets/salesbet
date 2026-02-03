import 'package:sales_bets/features/streaming/domain/entities/live_stream.dart';

/// Abstract repository defining the contract for stream-related data operations.
///
/// This interface decouples the domain layer from the data layer,
/// allowing for easy testing and swapping of data sources.
abstract class StreamRepository {
  /// Watches all currently live streams in real time.
  ///
  /// Returns a stream that emits the current list of live streams
  /// whenever any stream document with status 'live' changes.
  Stream<List<LiveStream>> watchLiveStreams();

  /// Watches all upcoming streams in real time.
  ///
  /// Returns streams with status 'upcoming', ordered by start time.
  Stream<List<LiveStream>> watchUpcomingStreams();

  /// Watches a single stream by [streamId] in real time.
  ///
  /// Throws if the stream does not exist.
  Stream<LiveStream> watchStream(String streamId);
}
