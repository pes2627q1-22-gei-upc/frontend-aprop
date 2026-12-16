import '../models/admin_report.dart';

/// Admin-only operations. Throws AdminModerationFailure on transport/protocol
/// failure, or AdminRequestCancelled if the captured session is no longer current.
abstract interface class AdminReportsRepository {
  Future<AdminReportPage> getReports(
    AdminReportFilter filter, {
    int page = 0,
    bool Function()? isCurrent,
  });
  Future<AdminReport> getReport(int id, {bool Function()? isCurrent});
  Future<AdminReportResult> resolve(
    AdminReport report, {
    required String moderatorId,
    required AdminReportDecision decision,
    required String resolution,
    bool Function()? isCurrent,
  });
}
