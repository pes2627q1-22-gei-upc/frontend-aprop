/// Rating of attended activities, from 1 to 5 stars (R9, R10).
///
/// With [includeOrganizer], the same score also rates the creator of a
/// community activity: the team decided that the organizer's rating is the
/// activity's one, but the API stores them apart (Issue #374).
abstract interface class RatingRepository {
  /// Completes only after the rating is stored; throws on failure.
  /// Throws `AlreadyRatedException` if [userId] already rated [activityId].
  /// Eligibility (attended, event over; R8/R10) is enforced by the server.
  Future<void> rate({
    required String userId,
    required String activityId,
    required int score,
    bool includeOrganizer = false,
  });

  /// Changes the user's own rating. Throws `RatingNotFoundException` if
  /// [userId] has not rated [activityId].
  Future<void> updateRating({
    required String userId,
    required String activityId,
    required int score,
    bool includeOrganizer = false,
  });

  /// Deletes the user's own rating. Throws `RatingNotFoundException` if
  /// [userId] has not rated [activityId].
  Future<void> deleteRating({
    required String userId,
    required String activityId,
    bool includeOrganizer = false,
  });
}
