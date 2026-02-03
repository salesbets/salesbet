import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/events/data/datasources/event_remote_datasource.dart';
import 'package:sales_bets/features/events/data/repositories/event_repository_impl.dart';
import 'package:sales_bets/features/events/domain/entities/event.dart';
import 'package:sales_bets/features/events/domain/repositories/event_repository.dart';
import 'package:sales_bets/features/events/presentation/providers/events_filter_provider.dart';

/// Provides the Firestore instance used across the events feature.
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

/// Provides the [EventRemoteDatasource] backed by Firestore.
final eventRemoteDatasourceProvider = Provider<EventRemoteDatasource>((ref) {
  return EventRemoteDatasource(
    firestore: ref.watch(firestoreProvider),
  );
});

/// Provides the [EventRepository] implementation.
///
/// All event-related providers should depend on this rather than
/// accessing the datasource directly.
final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepositoryImpl(
    remoteDatasource: ref.watch(eventRemoteDatasourceProvider),
  );
});

/// Watches all events, filtered by the current [EventsFilterState].
///
/// Automatically re-subscribes whenever the filter changes.
final eventsProvider = StreamProvider<List<Event>>((ref) {
  final repo = ref.watch(eventRepositoryProvider);
  final filter = ref.watch(eventsFilterProvider);

  return repo.watchEvents(
    category: filter.category,
    status: filter.status,
  );
});

/// Watches only featured events for the home screen carousel.
final featuredEventsProvider = StreamProvider<List<Event>>((ref) {
  final repo = ref.watch(eventRepositoryProvider);
  return repo.watchFeaturedEvents();
});

/// Watches only live events for the real-time section.
final liveEventsProvider = StreamProvider<List<Event>>((ref) {
  final repo = ref.watch(eventRepositoryProvider);
  return repo.watchLiveEvents();
});

/// Watches a single event by ID for the detail screen.
///
/// Usage: `ref.watch(eventDetailProvider('some-event-id'))`
final eventDetailProvider =
    StreamProvider.family<Event, String>((ref, eventId) {
  final repo = ref.watch(eventRepositoryProvider);
  return repo.watchEvent(eventId);
});
