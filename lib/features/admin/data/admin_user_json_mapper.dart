import '../models/admin_event.dart';
import '../models/admin_user.dart';
import 'admin_event_json_mapper.dart';
import 'admin_json.dart';

AdminUser adminUserFromJson(Object? value) {
  final json = adminObject(value);
  if (json['is-admin'] is! bool) {
    throw const FormatException('Expected admin flag');
  }
  return AdminUser(
    person: adminPerson(json, creator: true),
    state: switch (json['account-state']) {
      'Active' => AdminAccountState.active,
      'Deactivated' => AdminAccountState.deactivated,
      _ => throw const FormatException('Unknown account state'),
    },
    isAdmin: json['is-admin'] as bool,
    registeredAt: adminTimestamp(json['date-registered']),
    pendingReports: adminNonNegativeInt(json['pending-reports']),
    acceptedReports: adminNonNegativeInt(json['accepted-reports']),
    unofficialEvents: adminNonNegativeInt(json['unofficial-events']),
    deactivatedBy: json['deactivated-by'] == null
        ? null
        : adminPerson(json['deactivated-by']),
    deactivatedAt: json['deactivated-at'] == null
        ? null
        : adminTimestamp(json['deactivated-at']),
    deactivationReason: json['deactivation-reason'] == null
        ? null
        : adminText(json, 'deactivation-reason'),
  );
}

AdminUserPage adminUserPageFromJson(
  Object? value, {
  required int page,
  required int pageSize,
}) {
  final json = adminObject(value);
  final total = adminNonNegativeInt(json['total']);
  final rows = json['users'];
  if (json['page-num'] != page ||
      json['page-size'] != pageSize ||
      rows is! List<Object?> ||
      rows.length > pageSize ||
      (rows.isEmpty && page * pageSize < total) ||
      (rows.isNotEmpty && page * pageSize + rows.length > total)) {
    throw const FormatException('Invalid user pagination');
  }
  final users = rows.map(adminUserFromJson).toList();
  if (users.map((u) => u.id.toLowerCase()).toSet().length != users.length) {
    throw const FormatException('Duplicate users');
  }
  return AdminUserPage(
    users: users,
    total: total,
    nextPage: (page + 1) * pageSize < total ? page + 1 : null,
  );
}

AdminUserDetail adminUserDetailFromJson(Object? value) {
  final json = adminObject(value);
  final user = adminUserFromJson(json);
  final events = json['events'];
  final reports = json['reports'];
  if (events is! List<Object?> || reports is! List<Object?>) {
    throw const FormatException('Expected related events and reports');
  }
  final parsedEvents = events.map(adminEventFromJson).toList();
  if (parsedEvents.any((e) => !e.isOwn(user.id)) ||
      parsedEvents.map((e) => e.id).toSet().length != parsedEvents.length) {
    throw const FormatException('Invalid user events');
  }
  final parsedReports = reports.map((value) {
    final row = adminObject(value);
    final isEvent = row['type'] == 'Event';
    if ((!isEvent && row['type'] != 'User') ||
        !['Pending', 'Accepted', 'Rejected'].contains(row['state']) ||
        row['ex-officio'] is! bool) {
      throw const FormatException('Invalid user report');
    }
    final target = adminObject(
      row[isEvent ? 'reported-event' : 'reported-user'],
    );
    final targetPerson = isEvent
        ? adminPerson(target['creator'])
        : adminPerson(target);
    if (targetPerson.id.toLowerCase() != user.id.toLowerCase()) {
      throw const FormatException('Report belongs to another user');
    }
    return AdminUserReport(
      isEvent: isEvent,
      eventId: isEvent ? adminPositiveInt(target['id']) : null,
      eventTitle: isEvent ? adminText(target, 'title') : null,
      report: AdminEventReport(
        id: adminPositiveInt(row['id']),
        state: adminText(row, 'state'),
        reason: adminText(row, 'reason'),
        createdAt: adminTimestamp(row['date-created']),
        exOfficio: row['ex-officio'] as bool,
        reporter: row['reporter'] == null ? null : adminPerson(row['reporter']),
        resolvedBy: row['resolved-by'] == null
            ? null
            : adminPerson(row['resolved-by']),
        resolvedAt: row['date-resolved'] == null
            ? null
            : adminTimestamp(row['date-resolved']),
        resolution: row['resolution'] == null
            ? null
            : adminText(row, 'resolution'),
      ),
    );
  }).toList();
  if (parsedReports.map((r) => r.report.id).toSet().length !=
      parsedReports.length) {
    throw const FormatException('Duplicate reports');
  }
  return AdminUserDetail(
    user: user,
    events: parsedEvents,
    reports: parsedReports,
  );
}
