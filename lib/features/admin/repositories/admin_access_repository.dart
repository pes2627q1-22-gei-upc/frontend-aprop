import '../models/admin_moderator.dart';

abstract interface class AdminAccessRepository {
  /// Verifies the current bearer with GET /admin/me. Throws [AdminFailure] on
  /// denial, missing authentication, transport errors or an invalid response.
  /// No cached or demonstration profile may authorize a production session.
  Future<AdminModerator> verifyAccess();
}
