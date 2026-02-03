import 'package:sales_bets/features/events/domain/entities/event.dart';

/// Contract for event data access.
///
/// All methods return Streams for real-time Firestore updates,
/// except [incrementBetCount] which performs a one-shot write.
abstract class EventRepository {
  /// Watches all events, optionally filtered by [category] and/or [status].
  ///
  /// Results are ordered by [startTime] descending (newest first).
  Stream<List<Event>> watchEvents({String? category, String? status});

  /// Watches only events marked as featured.
  ///
  /// Featured events are displayed prominently on the home screen.
  Stream<List<Event>> watchFeaturedEvents();

  /// Watches only events with status 'live'.
  ///
  /// Live events are shown in the real-time section of the app.
  Stream<List<Event>> watchLiveEvents();

  /// Watches a single event by its [eventId].
  ///
  /// Emits updated snapshots whenever the event document changes.
  Stream<Event> watchEvent(String eventId);

  /// Atomically increments the bet count and wagered credits on an event.
  ///
  /// [eventId] - the event to update.
  /// [amount] - the credit amount wagered in this bet.
  Future<void> incrementBetCount(String eventId, int amount);
}
