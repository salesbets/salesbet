import 'package:sales_bets/features/events/data/datasources/event_remote_datasource.dart';
import 'package:sales_bets/features/events/domain/entities/event.dart';
import 'package:sales_bets/features/events/domain/repositories/event_repository.dart';

/// Concrete implementation of [EventRepository].
///
/// Delegates all operations to the [EventRemoteDatasource], acting as
/// a thin pass-through layer. This separation allows swapping the
/// data source (e.g., adding a local cache layer) without changing
/// domain or presentation code.
class EventRepositoryImpl implements EventRepository {
  EventRepositoryImpl({required EventRemoteDatasource remoteDatasource})
      : _remoteDatasource = remoteDatasource;

  final EventRemoteDatasource _remoteDatasource;

  @override
  Stream<List<Event>> watchEvents({String? category, String? status}) {
    return _remoteDatasource.watchEvents(
      category: category,
      status: status,
    );
  }

  @override
  Stream<List<Event>> watchFeaturedEvents() {
    return _remoteDatasource.watchFeaturedEvents();
  }

  @override
  Stream<List<Event>> watchLiveEvents() {
    return _remoteDatasource.watchLiveEvents();
  }

  @override
  Stream<Event> watchEvent(String eventId) {
    return _remoteDatasource.watchEvent(eventId);
  }

  @override
  Future<void> incrementBetCount(String eventId, int amount) {
    return _remoteDatasource.incrementBetCount(eventId, amount);
  }
}
