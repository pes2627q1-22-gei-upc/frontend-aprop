import '../models/admin_report.dart';
import '../models/admin_event.dart';
import 'admin_json.dart';

AdminReport adminReportFromJson(Object? value) {
  final json = adminObject(value);
  final type = switch (json['type']) {
    'User' => AdminReportType.user,
    'Event' => AdminReportType.event,
    _ => throw const FormatException('Unknown report type'),
  };
  final state = switch (json['state']) {
    'Pending' => AdminReportState.pending,
    'Accepted' => AdminReportState.accepted,
    'Rejected' => AdminReportState.rejected,
    _ => throw const FormatException('Unknown report state'),
  };
  if (json['ex-officio'] is! bool) {
    throw const FormatException('Missing report origin');
  }
  AdminPerson? person(String key) =>
      json[key] == null ? null : adminPerson(json[key]);
  AdminReportedEvent? event;
  AdminPerson? user;
  if (type == AdminReportType.event && json['reported-user'] != null ||
      type == AdminReportType.user && json['reported-event'] != null) {
    throw const FormatException('Unexpected report target');
  }
  if (type == AdminReportType.user && json['reported-user'] != null) {
    final target = adminObject(json['reported-user']);
    final parsed = adminPerson(target);
    final accountState = adminText(target, 'account-state');
    if (!['Active', 'Deactivated'].contains(accountState)) {
      throw const FormatException('Unknown account state');
    }
    user = AdminPerson(
      id: parsed.id,
      username: parsed.username,
      name: parsed.name,
      picture: parsed.picture,
      accountState: accountState,
    );
  }
  if (type == AdminReportType.event && json['reported-event'] != null) {
    final target = adminObject(json['reported-event']);
    event = AdminReportedEvent(
      id: adminPositiveInt(target['id']),
      title: adminText(target, 'title'),
      description: adminText(target, 'description'),
      image: adminText(target, 'images'),
      startsAt: target['start-date'] == null
          ? null
          : adminTimestamp(target['start-date']),
      creator: target['creator'] == null
          ? null
          : adminPerson(target['creator']),
      state: switch (target['state']) {
        'Active' => AdminEventState.active,
        'Cancelled' => AdminEventState.cancelled,
        'Withdrawn' => AdminEventState.withdrawn,
        _ => throw const FormatException('Unknown event state'),
      },
    );
  }
  final resolvedBy = person('resolved-by');
  final resolvedAt = json['date-resolved'] == null
      ? null
      : adminTimestamp(json['date-resolved']);
  final resolution = json['resolution'] == null
      ? null
      : adminText(json, 'resolution');
  if (state == AdminReportState.pending &&
      (resolvedBy != null || resolvedAt != null || resolution != null)) {
    throw const FormatException('Pending report with resolution');
  }
  if (state != AdminReportState.pending &&
      (resolvedAt == null || resolution == null || resolution.trim().isEmpty)) {
    throw const FormatException('Resolved report without resolution');
  }
  return AdminReport(
    id: adminPositiveInt(json['id']),
    type: type,
    state: state,
    reason: adminText(json, 'reason'),
    createdAt: adminTimestamp(json['date-created']),
    exOfficio: json['ex-officio'] as bool,
    reporter: person('reporter'),
    user: user,
    event: event,
    resolvedBy: resolvedBy,
    resolvedAt: resolvedAt,
    resolution: resolution,
  );
}

AdminReportPage adminReportPageFromJson(
  Object? value, {
  required int page,
  required int pageSize,
  required AdminReportFilter filter,
}) {
  final json = adminObject(value);
  final rows = json['reports'];
  final total = adminNonNegativeInt(json['total']);
  if (json['page-num'] != page ||
      json['page-size'] != pageSize ||
      rows is! List<Object?> ||
      rows.length > pageSize ||
      (rows.isEmpty && page * pageSize < total) ||
      (rows.isNotEmpty && page * pageSize + rows.length > total)) {
    throw const FormatException('Invalid report pagination');
  }
  final reports = rows.map(adminReportFromJson).toList();
  if (reports.map((r) => r.id).toSet().length != reports.length ||
      reports.any(
        (r) =>
            filter.type != null && r.type != filter.type ||
            filter.state != null && r.state != filter.state,
      )) {
    throw const FormatException('Unexpected report page');
  }
  return AdminReportPage(
    reports: reports,
    total: total,
    nextPage: (page + 1) * pageSize < total ? page + 1 : null,
  );
}
