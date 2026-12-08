import 'admin_event.dart';

enum AdminReportType { user, event }

enum AdminReportState { pending, accepted, rejected }

enum AdminReportDecision { accept, reject }

class AdminReportFilter {
  const AdminReportFilter({this.state = AdminReportState.pending, this.type});
  final AdminReportState? state;
  final AdminReportType? type;
}

/// The reported event snapshot is different from the full moderation detail.
class AdminReportedEvent {
  const AdminReportedEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.state,
    this.startsAt,
    this.creator,
  });
  final int id;
  final String title;
  final String description;
  final String image;
  final AdminEventState state;
  final DateTime? startsAt;
  final AdminPerson? creator;
}

class AdminReport {
  const AdminReport({
    required this.id,
    required this.type,
    required this.state,
    required this.reason,
    required this.createdAt,
    required this.exOfficio,
    this.reporter,
    this.user,
    this.event,
    this.resolvedBy,
    this.resolvedAt,
    this.resolution,
  });
  final int id;
  final AdminReportType type;
  final AdminReportState state;
  final String reason;
  final DateTime createdAt;
  final bool exOfficio;
  final AdminPerson? reporter;
  final AdminPerson? user;
  final AdminReportedEvent? event;
  final AdminPerson? resolvedBy;
  final DateTime? resolvedAt;
  final String? resolution;
  String? get targetId =>
      type == AdminReportType.user ? user?.id : event?.id.toString();
  String? get targetName =>
      type == AdminReportType.user ? user?.displayName : event?.title;
  bool canResolve(String moderatorId) {
    final owner = type == AdminReportType.user ? user?.id : event?.creator?.id;
    return state == AdminReportState.pending &&
        owner != null &&
        moderatorId.trim().isNotEmpty &&
        owner.toLowerCase() != moderatorId.toLowerCase();
  }
}

class AdminReportPage {
  AdminReportPage({
    required Iterable<AdminReport> reports,
    required this.total,
    required this.nextPage,
  }) : reports = List.unmodifiable(reports);
  final List<AdminReport> reports;
  final int total;
  final int? nextPage;
}

class AdminReportResult {
  const AdminReportResult({required this.report, this.firebaseSynced});
  final AdminReport report;

  /// Null means no account sync was needed; false is a confirmed partial result.
  final bool? firebaseSynced;
}
