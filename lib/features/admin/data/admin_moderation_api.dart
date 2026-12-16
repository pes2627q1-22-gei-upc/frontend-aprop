import '../../../core/network/api_client.dart';
import '../models/admin_failure.dart';
import '../models/admin_moderation_failure.dart';
import '../repositories/admin_events_repository.dart';

/// Shared transport guard for privileged reads and writes.
class AdminModerationApi {
  AdminModerationApi({required ApiClient apiClient, required this._idToken})
    : client = apiClient;
  final ApiClient client;
  final Future<String?> Function() _idToken;
  Future<T> request<T>(
    Future<T> Function(Map<String, String> headers) operation, {
    bool Function()? isCurrent,
  }) async {
    try {
      if (isCurrent?.call() == false) throw const AdminRequestCancelled();
      final token = await _idToken();
      if (isCurrent?.call() == false) throw const AdminRequestCancelled();
      if (token == null || token.trim().isEmpty) {
        throw AdminModerationFailure.sessionExpired;
      }
      final result = await operation({'Authorization': 'Bearer $token'});
      if (isCurrent?.call() == false) throw const AdminRequestCancelled();
      return result;
    } on AdminRequestCancelled {
      rethrow;
    } on AdminModerationFailure {
      rethrow;
    } on AdminFailure catch (failure) {
      throw switch (failure) {
        AdminFailure.sessionExpired || AdminFailure.invalidCredentials =>
          AdminModerationFailure.sessionExpired,
        AdminFailure.forbidden => AdminModerationFailure.forbidden,
        AdminFailure.network => AdminModerationFailure.network,
        _ => AdminModerationFailure.unexpected,
      };
    } on ApiException catch (error) {
      if (isCurrent?.call() == false) throw const AdminRequestCancelled();
      throw switch (error.statusCode) {
        401 => AdminModerationFailure.sessionExpired,
        403 => switch (error.message) {
          'moderators cannot resolve reports against themselves or their events' =>
            AdminModerationFailure.ownReport,
          'moderators cannot review their own events' =>
            AdminModerationFailure.ownEvent,
          'moderators cannot deactivate nor reactivate themselves' =>
            AdminModerationFailure.selfModeration,
          'moderators cannot deactivate other moderators' =>
            AdminModerationFailure.protectedModerator,
          _ => AdminModerationFailure.forbidden,
        },
        404 => AdminModerationFailure.notFound,
        409 => AdminModerationFailure.conflict,
        400 || 422 => AdminModerationFailure.invalidInput,
        405 || 501 || 503 => AdminModerationFailure.unavailable,
        _ =>
          error.isNetworkError || error.isTimeout
              ? AdminModerationFailure.network
              : AdminModerationFailure.unexpected,
      };
    } on FormatException {
      throw AdminModerationFailure.invalidResponse;
    } catch (_) {
      throw AdminModerationFailure.unexpected;
    }
  }
}
