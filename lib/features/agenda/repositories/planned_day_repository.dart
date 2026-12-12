/// Local persistence for the calendar day a user plans to attend a
/// long-duration or permanent activity in the Agenda. Users are isolated by
/// [userId].
// TODO(DP-112): The backend enrollment contract does not persist a planned
// visit day yet; store per-user choices locally until synced.
abstract interface class PlannedDayRepository {
  /// Reads the stored planned days (`activityId -> date-only`) for [userId].
  Future<Map<String, DateTime>> loadPlannedDays(String userId);

  /// Stores [day] (date-only) as the planned visit day for [activityId].
  Future<void> savePlannedDay({
    required String userId,
    required String activityId,
    required DateTime day,
  });

  /// Removes any stored planned visit day for [activityId].
  Future<void> clearPlannedDay({
    required String userId,
    required String activityId,
  });
}
