import '../models/report_target.dart';

/// No report is cached locally or simulated. A completed future confirms creation.
abstract interface class ReportRepository {
  Future<void> submit({
    required String accountId,
    required ReportTarget target,
    required String reason,
  });
}

enum ReportFailureKind {
  alreadyPending,
  notFound,
  notAllowed,
  invalidReason,
  unauthenticated,
  uncertain,
}

class ReportFailure implements Exception {
  const ReportFailure(this.kind);
  final ReportFailureKind kind;
}

/// Matches the backend's Unicode code-point limit, rather than UTF-16 units.
const reportReasonLimit = 1000;
bool validReportReason(String value) =>
    value.trim().isNotEmpty && value.trim().runes.length <= reportReasonLimit;
