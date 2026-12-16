import '../models/admin_user.dart';

/// Privileged operations; throws AdminModerationFailure on transport/protocol
/// errors and AdminRequestCancelled if the originating session becomes stale.
abstract interface class AdminUsersRepository {
  Future<AdminUserPage> getUsers(
    AdminUserFilter filter, {
    int page = 0,
    bool Function()? isCurrent,
  });
  Future<AdminUserDetail> getUser(String id, {bool Function()? isCurrent});
  Future<AdminUserActionResult> deactivate(
    String id, {
    required String reason,
    bool Function()? isCurrent,
  });
  Future<AdminUserActionResult> reactivate(
    String id, {
    bool Function()? isCurrent,
  });
}
