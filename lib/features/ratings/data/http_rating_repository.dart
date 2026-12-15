import '../../../core/network/api_client.dart';
import '../models/already_rated_exception.dart';
import '../models/rating_not_found_exception.dart';
import '../repositories/rating_repository.dart';

/// `POST /events/{id}/ratings` with `{score}`; the user comes from the token.
/// With `includeOrganizer`, also `/events/{id}/creator/ratings` (Issue #374).
// TODO(DP-053): #184 (`feature/event-rating`, PR #59) returns 409 when already
// rated, 403 when not attended and 404 when missing; pending deploy to Render.
class HttpRatingRepository implements RatingRepository {
  HttpRatingRepository({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<void> rate({
    required String userId,
    required String activityId,
    required int score,
    bool includeOrganizer = false,
  }) async {
    if (score < 1 || score > 5) throw RangeError.range(score, 1, 5, 'score');
    var alreadyRated = false;
    try {
      await apiClient.postJson(
        'events/$activityId/ratings',
        body: {'score': score},
      );
    } on ApiException catch (error) {
      if (error.statusCode != 409) rethrow;
      // Keep going: a retry after a failed organizer rating must finish it.
      alreadyRated = true;
    }
    if (includeOrganizer) await _rateOrganizer(activityId, score);
    if (alreadyRated) throw const AlreadyRatedException();
  }

  // TODO(DP-052): `PUT`/`DELETE /events/{id}/ratings/me` (#205) pending deploy.
  @override
  Future<void> updateRating({
    required String userId,
    required String activityId,
    required int score,
    bool includeOrganizer = false,
  }) async {
    if (score < 1 || score > 5) throw RangeError.range(score, 1, 5, 'score');
    try {
      await apiClient.putJson(
        'events/$activityId/ratings/me',
        body: {'score': score},
      );
    } on ApiException catch (error) {
      if (error.statusCode == 404) throw const RatingNotFoundException();
      rethrow;
    }
    if (!includeOrganizer) return;
    try {
      await apiClient.putJson(
        'events/$activityId/creator/ratings/me',
        body: {'score': score},
      );
    } on ApiException catch (error) {
      // Rated before #374: the organizer had no rating yet, so create it.
      if (error.statusCode != 404) rethrow;
      await _rateOrganizer(activityId, score);
    }
  }

  @override
  Future<void> deleteRating({
    required String userId,
    required String activityId,
    bool includeOrganizer = false,
  }) async {
    var gone = false;
    try {
      await apiClient.deleteJson('events/$activityId/ratings/me');
    } on ApiException catch (error) {
      if (error.statusCode != 404) rethrow;
      gone = true;
    }
    if (includeOrganizer) {
      try {
        await apiClient.deleteJson('events/$activityId/creator/ratings/me');
      } on ApiException catch (error) {
        // Never rated (e.g. before #374): nothing to delete.
        if (error.statusCode != 404) rethrow;
      }
    }
    if (gone) throw const RatingNotFoundException();
  }

  /// `POST /events/{id}/creator/ratings`. A 409 means it is already rated,
  /// which is the outcome wanted.
  // TODO(DP-049): drop when rating the event also rates its creator on the
  // server, as before migration 000024 (Issue #374).
  Future<void> _rateOrganizer(String activityId, int score) async {
    try {
      await apiClient.postJson(
        'events/$activityId/creator/ratings',
        body: {'score': score},
      );
    } on ApiException catch (error) {
      if (error.statusCode != 409) rethrow;
    }
  }
}
