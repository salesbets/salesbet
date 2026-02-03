import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/core/constants/firestore_paths.dart';
import 'package:sales_bets/features/events/data/models/event_model.dart';
import 'package:sales_bets/features/events/domain/entities/event.dart';

/// Remote data source for event operations backed by Cloud Firestore.
///
/// All read operations return real-time streams via [snapshots()].
/// Write operations use Firestore atomic increments to avoid race conditions.
class EventRemoteDatasource {
  EventRemoteDatasource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  /// Reference to the top-level events collection.
  CollectionReference<Map<String, dynamic>> get _eventsRef =>
      _firestore.collection(FirestorePaths.events);

  /// Watches all events with optional [category] and [status] filters.
  ///
  /// Builds a Firestore query dynamically based on which filters are
  /// provided. Results are ordered by startTime descending.
  Stream<List<Event>> watchEvents({String? category, String? status}) {
    Query<Map<String, dynamic>> query = _eventsRef;

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }

    if (status != null && status.isNotEmpty) {
      query = query.where('status', isEqualTo: status);
    }

    query = query.orderBy('startTime', descending: true);

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map(EventModel.fromFirestore).toList();
    });
  }

  /// Watches events where `isFeatured` is true.
  ///
  /// Featured events appear in the hero carousel on the home screen.
  Stream<List<Event>> watchFeaturedEvents() {
    return _eventsRef
        .where('isFeatured', isEqualTo: true)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map(EventModel.fromFirestore).toList();
    });
  }

  /// Watches events with status 'live'.
  ///
  /// Live events are actively in progress and accepting bets.
  Stream<List<Event>> watchLiveEvents() {
    return _eventsRef
        .where('status', isEqualTo: 'live')
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map(EventModel.fromFirestore).toList();
    });
  }

  /// Watches a single event document by [eventId].
  ///
  /// Throws [StateError] if the document does not exist.
  Stream<Event> watchEvent(String eventId) {
    return _eventsRef.doc(eventId).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        throw StateError('Event $eventId not found');
      }
      return EventModel.fromFirestore(snapshot);
    });
  }

  /// Atomically increments the bet counter and wagered total for an event.
  ///
  /// Uses [FieldValue.increment] to avoid read-then-write race conditions
  /// when multiple users place bets concurrently.
  Future<void> incrementBetCount(String eventId, int amount) {
    return _eventsRef.doc(eventId).update({
      'totalBetsPlaced': FieldValue.increment(1),
      'totalCreditsWagered': FieldValue.increment(amount),
    });
  }
}
