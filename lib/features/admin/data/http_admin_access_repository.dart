import '../../../core/network/api_client.dart';
import '../models/admin_failure.dart';
import '../models/admin_moderator.dart';
import '../repositories/admin_access_repository.dart';

class HttpAdminAccessRepository implements AdminAccessRepository {
  HttpAdminAccessRepository({required this._apiClient, required this._idToken});

  final ApiClient _apiClient;
  final Future<String?> Function() _idToken;
  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  @override
  Future<AdminModerator> verifyAccess() async {
    try {
      final token = await _idToken();
      if (token == null || token.trim().isEmpty) {
        throw AdminFailure.sessionExpired;
      }
      // TODO(DP-097): real contract in backend #333, not yet in develop.
      final json = await _apiClient.getJson(
        'admin/me',
        headers: {'Authorization': 'Bearer $token'},
      );
      if (json is! Map<String, Object?> ||
          json['is-admin'] is! bool ||
          json['account-state'] is! String) {
        throw AdminFailure.invalidResponse;
      }
      if (json['is-admin'] != true || json['account-state'] != 'Active') {
        throw AdminFailure.forbidden;
      }
      final id = json['id'];
      final username = json['username'];
      final name = json['name'];
      final email = json['email'];
      if (id is! String ||
          !_uuid.hasMatch(id) ||
          id == '00000000-0000-0000-0000-000000000000' ||
          username is! String ||
          username.trim().isEmpty ||
          name is! String ||
          email is! String) {
        throw AdminFailure.invalidResponse;
      }
      return AdminModerator(
        id: id,
        username: username,
        name: name,
        email: email,
      );
    } on ApiException catch (error) {
      throw switch (error.statusCode) {
        401 => AdminFailure.sessionExpired,
        403 => AdminFailure.forbidden,
        404 || 405 || 501 || 503 => AdminFailure.unavailable,
        _ =>
          error.isNetworkError || error.isTimeout
              ? AdminFailure.network
              : AdminFailure.unexpected,
      };
    } on FormatException {
      throw AdminFailure.invalidResponse;
    }
  }
}
