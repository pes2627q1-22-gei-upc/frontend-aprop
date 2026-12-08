import 'package:aprop/features/admin/data/admin_report_json_mapper.dart';
import 'package:aprop/features/admin/models/admin_report.dart';
import 'package:aprop/features/admin/repositories/admin_reports_repository.dart';

import 'admin_event_fakes.dart';
import 'admin_user_fakes.dart';
import 'admin_fakes.dart';

Map<String, Object?> reportJson({
  int id = 8,
  String type = 'Event',
  String state = 'Pending',
  String owner = creatorId,
  bool deletedReporter = false,
  bool deletedTarget = false,
  String resolution = 'Motiu de resolució',
}) => {
  'id': id,
  'type': type,
  'state': state,
  'reason': 'Motiu de la denúncia.',
  'date-created': '2026-12-07T10:00:00Z',
  'ex-officio': false,
  'reporter': deletedReporter
      ? null
      : adminPersonJson(id: 'bbbbbbbb-bbbb-4ccc-8ddd-eeeeeeeeeeee'),
  'reported-user': type != 'User' || deletedTarget
      ? null
      : {
          ...adminPersonJson(id: owner),
          'account-state': state == 'Accepted' ? 'Deactivated' : 'Active',
        },
  'reported-event': type != 'Event' || deletedTarget
      ? null
      : {
          'id': 42,
          'title': 'Teatre al parc',
          'description': 'Una proposta cultural.',
          'images': '',
          'start-date': '2026-12-20T19:00:00Z',
          'state': state == 'Accepted' ? 'Withdrawn' : 'Active',
          'creator': adminPersonJson(id: owner),
        },
  'resolved-by': state == 'Pending' ? null : adminPersonJson(id: moderator.id),
  'date-resolved': state == 'Pending' ? null : '2026-12-08T10:00:00Z',
  'resolution': state == 'Pending' ? null : resolution,
};
AdminReport reportFixture({
  int id = 8,
  String type = 'Event',
  String state = 'Pending',
  String owner = creatorId,
}) => adminReportFromJson(
  reportJson(id: id, type: type, state: state, owner: owner),
);
Map<String, Object?> reportPageJson({
  List<Object?>? reports,
  int? total,
  int page = 0,
}) => {
  'reports': reports ?? [reportJson()],
  'total': total ?? reports?.length ?? 1,
  'page-num': page,
  'page-size': 20,
};
Map<String, Object?> resolutionJson({
  String type = 'Event',
  String decision = 'accept',
  bool effects = true,
  bool synced = true,
  String resolution = 'Motiu de resolució',
}) => {
  'report': reportJson(
    type: type,
    state: decision == 'accept' ? 'Accepted' : 'Rejected',
    resolution: resolution,
  ),
  if (effects && decision == 'accept' && type == 'User')
    'deactivation': {
      'user': adminUserJson(state: 'Deactivated'),
      'report-id': 8,
      'accepted-reports': 2,
      'withdrawn-events': 3,
      'notified-users': 4,
      'firebase-synced': synced,
    },
  if (effects && decision == 'accept' && type == 'Event')
    'withdrawal': {
      'event': adminEventJson(state: 'Withdrawn', status: 'Withdrawn'),
      'report-id': 8,
      'accepted-reports': 2,
      'notified-users': 4,
    },
};

class FakeAdminReportsRepository implements AdminReportsRepository {
  final filters = <AdminReportFilter>[];
  final pages = <int>[];
  int reads = 0;
  final decisions = <AdminReportDecision>[];
  final reasons = <String>[];
  Future<AdminReportPage> Function(AdminReportFilter, int)? onPage;
  Future<AdminReport> Function(int)? onRead;
  Future<AdminReportResult> Function(AdminReport, AdminReportDecision, String)?
  onResolve;
  AdminReport report = reportFixture();
  @override
  Future<AdminReportPage> getReports(
    AdminReportFilter filter, {
    int page = 0,
    bool Function()? isCurrent,
  }) async {
    filters.add(filter);
    pages.add(page);
    return onPage?.call(filter, page) ??
        AdminReportPage(reports: [report], total: 1, nextPage: null);
  }

  @override
  Future<AdminReport> getReport(int id, {bool Function()? isCurrent}) async {
    reads++;
    return onRead?.call(id) ?? report;
  }

  @override
  Future<AdminReportResult> resolve(
    AdminReport original, {
    required String moderatorId,
    required AdminReportDecision decision,
    required String resolution,
    bool Function()? isCurrent,
  }) async {
    decisions.add(decision);
    reasons.add(resolution);
    if (onResolve != null) return onResolve!(original, decision, resolution);
    report = adminReportFromJson(
      reportJson(
        id: original.id,
        type: original.type == AdminReportType.user ? 'User' : 'Event',
        state: decision == AdminReportDecision.accept ? 'Accepted' : 'Rejected',
        resolution: resolution,
      ),
    );
    return AdminReportResult(report: report);
  }
}
