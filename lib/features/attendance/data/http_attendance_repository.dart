import '../../../core/network/api_client.dart';
import '../repositories/attendance_repository.dart';

/// Reads the answer from `GET /events/{id}/enrollment` and stores it with
/// `PATCH /events/{id}/enrollment/attendance`; the person comes from the
/// session token.
///
/// `has-attended` is the stored value (#319): true = went, false = did not
/// go, null = not answered. «No» is therefore kept on the server, not only on
/// this device (DP-068).
class HttpAttendanceRepository implements AttendanceRepository {
  HttpAttendanceRepository({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<bool?> getAttendance({
    required String userId,
    required String activityId,
  }) async {
    final decoded = await apiClient.getJson(
      'events/${Uri.encodeComponent(activityId)}/enrollment',
    );
    // A missing field is an older server, not «not answered».
    if (decoded is! Map<String, Object?> ||
        !decoded.containsKey('has-attended') ||
        decoded['has-attended'] is! bool?) {
      throw const FormatException('Expected has-attended');
    }
    // Without a sign-up there is nothing to answer.
    if (decoded['is-enrolled'] == false) return null;
    return decoded['has-attended'] as bool?;
  }

  @override
  Future<void> setAttendance({
    required String userId,
    required String activityId,
    required bool? attended,
  }) async {
    try {
      await apiClient.patchJson(
        'events/${Uri.encodeComponent(activityId)}/enrollment/attendance',
        body: {'attendance': attended},
      );
    } on ApiException catch (error) {
      throw switch (error.statusCode) {
        409 => AttendanceFailure.notStarted,
        404 => AttendanceFailure.notEnrolled,
        _ => error,
      };
    }
  }
}
