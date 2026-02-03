import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/core/constants/firestore_paths.dart';
import 'package:sales_bets/features/streaming/data/models/stream_model.dart';

/// Remote data source for stream data from Cloud Firestore.
///
/// Encapsulates all Firestore queries related to live streams,
/// providing a clean API for the repository layer.
class StreamRemoteDatasource {
  final FirebaseFirestore _firestore;

  StreamRemoteDatasource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  /// Returns a reference to the streams collection.
  CollectionReference<Map<String, dynamic>> get _streamsRef =>
      _firestore.collection(FirestorePaths.streams);

  /// Watches all streams with status 'live', ordered by viewer count descending.
  Stream<List<LiveStreamModel>> watchLiveStreams() {
    return _streamsRef
        .where('status', isEqualTo: 'live')
        .orderBy('viewerCount', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LiveStreamModel.fromFirestore(doc))
            .toList());
  }

  /// Watches all streams with status 'upcoming', ordered by start time ascending.
  Stream<List<LiveStreamModel>> watchUpcomingStreams() {
    return _streamsRef
        .where('status', isEqualTo: 'upcoming')
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LiveStreamModel.fromFirestore(doc))
            .toList());
  }

  /// Watches a single stream document by ID.
  Stream<LiveStreamModel> watchStream(String streamId) {
    return _streamsRef.doc(streamId).snapshots().map((doc) {
      if (!doc.exists) {
        throw Exception('Stream not found: $streamId');
      }
      return LiveStreamModel.fromFirestore(doc);
    });
  }
}
