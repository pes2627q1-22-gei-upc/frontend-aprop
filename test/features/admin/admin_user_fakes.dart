import 'package:aprop/features/admin/data/admin_user_json_mapper.dart';
import 'package:aprop/features/admin/models/admin_user.dart';
import 'package:aprop/features/admin/repositories/admin_users_repository.dart';

import 'admin_event_fakes.dart';

Map<String, Object?> adminUserJson({
  String id = creatorId,
  String state = 'Active',
  bool isAdmin = false,
}) => {
  ...adminPersonJson(id: id),
  'email': 'laia@example.test',
  'account-state': state,
  'is-admin': isAdmin,
  'date-registered': '2026-10-01T10:00:00Z',
  'pending-reports': 1,
  'accepted-reports': 0,
  'unofficial-events': 1,
  'deactivated-by': null,
  'deactivated-at': state == 'Deactivated' ? '2026-12-07T10:00:00Z' : null,
  'deactivation-reason': state == 'Deactivated' ? 'Motiu de moderació' : null,
};
Map<String, Object?> adminUserDetailJson({String state = 'Active'}) => {
  ...adminUserJson(state: state),
  'events': [
    adminEventJson(
      state: state == 'Active' ? 'Active' : 'Withdrawn',
      status: state == 'Active' ? 'Pending' : 'Withdrawn',
    ),
  ],
  'reports': [
    {
      ...adminReportJson(),
      'reporter': {
        ...adminPersonJson(id: '99999999-1111-4222-8333-888888888888'),
        'username': 'denunciant',
        'name': 'Compte de prova',
      },
      'type': 'User',
      'reported-user': {...adminPersonJson(), 'account-state': state},
      'reported-event': null,
    },
  ],
};
AdminUser userFixture({
  String id = creatorId,
  String state = 'Active',
  bool isAdmin = false,
}) => adminUserFromJson(adminUserJson(id: id, state: state, isAdmin: isAdmin));
AdminUserDetail userDetailFixture({AdminUser? user}) {
  final detail = adminUserDetailFromJson(adminUserDetailJson());
  return AdminUserDetail(
    user: user ?? detail.user,
    events: detail.events,
    reports: detail.reports,
  );
}

class FakeAdminUsersRepository implements AdminUsersRepository {
  final filters = <AdminUserFilter>[];
  final pages = <int>[];
  int detailCalls = 0;
  int deactivateCalls = 0;
  int reactivateCalls = 0;
  String? submittedReason;
  AdminUser current = userFixture();
  Future<AdminUserPage> Function(AdminUserFilter, int)? listResponse;
  Future<AdminUserDetail> Function(String)? detailResponse;
  Future<AdminUserActionResult> Function()? actionResponse;
  @override
  Future<AdminUserPage> getUsers(
    AdminUserFilter filter, {
    int page = 0,
    bool Function()? isCurrent,
  }) async {
    filters.add(filter);
    pages.add(page);
    return listResponse?.call(filter, page) ??
        AdminUserPage(
          users: filter.state == null || filter.state == current.state
              ? [current]
              : [],
          total: 1,
          nextPage: null,
        );
  }

  @override
  Future<AdminUserDetail> getUser(
    String id, {
    bool Function()? isCurrent,
  }) async {
    detailCalls++;
    return detailResponse?.call(id) ?? userDetailFixture(user: current);
  }

  @override
  Future<AdminUserActionResult> deactivate(
    String id, {
    required String reason,
    bool Function()? isCurrent,
  }) async {
    deactivateCalls++;
    submittedReason = reason;
    if (actionResponse != null) return actionResponse!();
    current = userFixture(id: id, state: 'Deactivated');
    return AdminUserActionResult(
      user: current,
      affectedEvents: 1,
      firebaseSynced: true,
    );
  }

  @override
  Future<AdminUserActionResult> reactivate(
    String id, {
    bool Function()? isCurrent,
  }) async {
    reactivateCalls++;
    if (actionResponse != null) return actionResponse!();
    current = userFixture(id: id);
    return AdminUserActionResult(
      user: current,
      affectedEvents: 1,
      firebaseSynced: true,
    );
  }
}

Map<String, Object?> mutationJson({
  bool deactivate = true,
  bool synced = true,
}) => {
  'user': adminUserJson(state: deactivate ? 'Deactivated' : 'Active'),
  'firebase-synced': synced,
  if (deactivate) ...{
    'report-id': 9,
    'accepted-reports': 1,
    'withdrawn-events': 2,
    'notified-users': 3,
  } else
    'restored-events': 2,
};
