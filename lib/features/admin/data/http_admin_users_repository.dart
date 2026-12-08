import '../../../core/network/api_client.dart';
import '../models/admin_moderation_failure.dart';
import '../models/admin_user.dart';
import '../repositories/admin_users_repository.dart';
import 'admin_json.dart';
import 'admin_moderation_api.dart';
import 'admin_user_json_mapper.dart';

class HttpAdminUsersRepository implements AdminUsersRepository {
  HttpAdminUsersRepository({
    required ApiClient apiClient,
    required Future<String?> Function() idToken,
  }) : _api = AdminModerationApi(apiClient: apiClient, idToken: idToken);
  final AdminModerationApi _api;
  static const pageSize = 20;

  @override
  Future<AdminUserPage> getUsers(
    AdminUserFilter filter, {
    int page = 0,
    bool Function()? isCurrent,
  }) {
    if (page < 0 || filter.query.trim().runes.length > 100) {
      return Future.error(AdminModerationFailure.invalidInput);
    }
    return _api.request(
      (headers) async => adminUserPageFromJson(
        await _api.client.getJson(
          'admin/users',
          headers: headers,
          queryParameters: {
            'pageNum': '$page',
            'pageSize': '$pageSize',
            'state': switch (filter.state) {
              null => 'all',
              AdminAccountState.active => 'Active',
              AdminAccountState.deactivated => 'Deactivated',
            },
            if (filter.query.trim().isNotEmpty) 'q': filter.query.trim(),
            if (filter.onlyReported) 'reported': 'true',
          },
        ),
        page: page,
        pageSize: pageSize,
      ),
      isCurrent: isCurrent,
    );
  }

  @override
  Future<AdminUserDetail> getUser(String id, {bool Function()? isCurrent}) =>
      _api.request((headers) async {
        _checkId(id);
        final detail = adminUserDetailFromJson(
          await _api.client.getJson('admin/users/$id', headers: headers),
        );
        _checkResult(id, detail.user);
        return detail;
      }, isCurrent: isCurrent);

  @override
  Future<AdminUserActionResult> deactivate(
    String id, {
    required String reason,
    bool Function()? isCurrent,
  }) => _api.request((headers) async {
    _checkId(id);
    final trimmed = reason.trim();
    if (trimmed.isEmpty || trimmed.runes.length > 1000) {
      throw AdminModerationFailure.invalidInput;
    }
    final json = adminObject(
      await _api.client.postJson(
        'admin/users/$id/deactivate',
        headers: headers,
        body: {'reason': trimmed},
      ),
    );
    adminPositiveInt(json['report-id']);
    adminNonNegativeInt(json['accepted-reports']);
    adminNonNegativeInt(json['notified-users']);
    return _result(id, json, AdminAccountState.deactivated, 'withdrawn-events');
  }, isCurrent: isCurrent);

  @override
  Future<AdminUserActionResult> reactivate(
    String id, {
    bool Function()? isCurrent,
  }) => _api.request((headers) async {
    _checkId(id);
    return _result(
      id,
      adminObject(
        await _api.client.postJson(
          'admin/users/$id/reactivate',
          headers: headers,
        ),
      ),
      AdminAccountState.active,
      'restored-events',
    );
  }, isCurrent: isCurrent);

  AdminUserActionResult _result(
    String id,
    Map<String, Object?> json,
    AdminAccountState expected,
    String countKey,
  ) {
    final user = adminUserFromJson(json['user']);
    _checkResult(id, user);
    if (user.state != expected || json['firebase-synced'] is! bool) {
      throw const FormatException('Unconfirmed user moderation');
    }
    return AdminUserActionResult(
      user: user,
      affectedEvents: adminNonNegativeInt(json[countKey]),
      firebaseSynced: json['firebase-synced'] as bool,
    );
  }

  void _checkResult(String id, AdminUser user) {
    if (user.id.toLowerCase() != id.toLowerCase()) {
      throw const FormatException('Wrong user');
    }
  }

  void _checkId(String id) {
    if (!RegExp(
          r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
        ).hasMatch(id) ||
        id == '00000000-0000-0000-0000-000000000000') {
      throw AdminModerationFailure.invalidInput;
    }
  }
}
