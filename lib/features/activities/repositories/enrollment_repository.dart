import '../models/activity.dart';

/// Shared enrollment data. Implementations must keep users isolated.
abstract interface class EnrollmentRepository {
  /// Emits an immutable snapshot immediately on subscription and after changes.
  /// Errors indicate that the current enrollment state could not be read.
  Stream<Set<String>> watchEnrolledActivityIds(String userId);

  /// Completes only after enrollment is confirmed; throws on failure, with
  /// [ActivityCancelledFailure] or [ActivityWithdrawnFailure] when confirmed
  /// by the server's event detail.
  /// Repeating an enrollment must not create a duplicate.
  Future<void> enroll({required String userId, required String activityId});

  /// Completes only after the enrollment is removed; throws on failure.
  /// Unenrolling from an activity without an enrollment changes nothing.
  Future<void> unenroll({required String userId, required String activityId});
}

/// Optional snapshot of already-fetched enrolled activities so consumers such
/// as Agenda can avoid N+1 `GET /events/{id}` requests when the enrollment
/// endpoint already returned full activity payloads.
abstract interface class EnrolledActivitiesCache {
  Activity? cachedEnrolledActivity(String userId, String activityId);
}

/// The activity was cancelled by its creator: nobody can join it any more
/// (#320).
class ActivityCancelledFailure implements Exception {
  const ActivityCancelledFailure();
}

/// The backend confirms that this community event was withdrawn (#323).
class ActivityWithdrawnFailure implements Exception {
  const ActivityWithdrawnFailure();
}
