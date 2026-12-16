import '../models/admin_event.dart';

/// A pending request lost its originating query or verified admin session.
class AdminRequestCancelled implements Exception {
  const AdminRequestCancelled();
}

abstract interface class AdminEventsRepository {
  /// One server page, possibly empty after filtering. Follow nextPage before
  /// concluding that the entire filtered backlog is empty.
  Future<AdminEventPage> getEvents(
    AdminEventFilter filter, {
    int page = 0,
    bool Function()? isCurrent,
  });
  Future<AdminEventDetail> getEvent(int id, {bool Function()? isCurrent});
  Future<AdminEvent> approve(int id, {bool Function()? isCurrent});
  Future<AdminEvent> withdraw(
    int id, {
    required String reason,
    bool Function()? isCurrent,
  });
}
