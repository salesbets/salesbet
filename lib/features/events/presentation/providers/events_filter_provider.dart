import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Immutable state representing the current event list filters.
class EventsFilterState {
  const EventsFilterState({
    this.category,
    this.status,
  });

  /// The selected category filter, or null for "All".
  ///
  /// Valid values: sales_target, deal_closing, lead_generation,
  /// demo_marathon, revenue_race.
  final String? category;

  /// The selected status filter, or null for "All".
  ///
  /// Valid values: upcoming, live, completed, cancelled.
  final String? status;

  /// Whether any filter is actively applied.
  bool get hasActiveFilter => category != null || status != null;

  EventsFilterState copyWith({
    String? Function()? category,
    String? Function()? status,
  }) {
    return EventsFilterState(
      category: category != null ? category() : this.category,
      status: status != null ? status() : this.status,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EventsFilterState &&
        other.category == category &&
        other.status == status;
  }

  @override
  int get hashCode => Object.hash(category, status);
}

/// Manages the event filter state.
///
/// Used by the events list screen to control which events are displayed.
/// When the filter changes, the [eventsProvider] automatically re-subscribes
/// to the Firestore query with the new filter parameters.
class EventsFilterNotifier extends Notifier<EventsFilterState> {
  @override
  EventsFilterState build() => const EventsFilterState();

  /// Sets the category filter.
  ///
  /// Pass `null` to clear the category filter (show all categories).
  void setCategory(String? category) {
    state = state.copyWith(category: () => category);
  }

  /// Sets the status filter.
  ///
  /// Pass `null` to clear the status filter (show all statuses).
  void setStatus(String? status) {
    state = state.copyWith(status: () => status);
  }

  /// Resets all filters to their default (unfiltered) state.
  void clearFilters() {
    state = const EventsFilterState();
  }
}

/// Provides the [EventsFilterNotifier] and its state.
final eventsFilterProvider =
    NotifierProvider<EventsFilterNotifier, EventsFilterState>(EventsFilterNotifier.new);

/// Available event categories for the filter UI.
///
/// Each entry maps a display label to the Firestore field value.
const eventCategories = <String, String?>{
  'All': null,
  'Sales': 'sales_target',
  'Deals': 'deal_closing',
  'Leads': 'lead_generation',
  'Demos': 'demo_marathon',
  'Revenue': 'revenue_race',
};

/// Available event statuses for the filter UI.
const eventStatuses = <String, String?>{
  'All': null,
  'Upcoming': 'upcoming',
  'Live': 'live',
  'Completed': 'completed',
};
