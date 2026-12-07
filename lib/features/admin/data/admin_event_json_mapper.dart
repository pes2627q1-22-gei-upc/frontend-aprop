import '../../../core/network/utc_timestamp.dart';
import '../models/admin_event.dart';

Map<String, Object?> _object(Object? value) {
  if (value is! Map<String, Object?>) {
    throw const FormatException('Expected moderation object');
  }
  return value;
}

String _text(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String) throw FormatException('Expected $key');
  return value;
}

int adminNonNegativeInt(Object? value) {
  if (value is! int || value < 0) {
    throw const FormatException('Expected non-negative integer');
  }
  return value;
}

int _id(Object? value) {
  final id = adminNonNegativeInt(value);
  if (id == 0) throw const FormatException('Expected positive ID');
  return id;
}

DateTime _date(Object? value) {
  // Go encodes nanoseconds; Dart preserves microseconds.
  if (value is String) {
    value = value.replaceFirstMapped(
      RegExp(r'(\.\d{6})\d{1,3}(Z|[+-]\d\d:\d\d)$'),
      (match) => '${match[1]}${match[2]}',
    );
  }
  return utcTimestamp(value);
}

AdminPerson _person(Object? value, {bool creator = false}) {
  final json = _object(value);
  final id = _text(json, 'id');
  if (!RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
      ).hasMatch(id) ||
      id == '00000000-0000-0000-0000-000000000000') {
    throw const FormatException('Expected user UUID');
  }
  return AdminPerson(
    id: id,
    username: _text(json, 'username'),
    name: _text(json, 'name'),
    picture: _text(json, 'profile-picture'),
    email: creator ? _text(json, 'email') : '',
    accountState: creator ? _text(json, 'account-state') : '',
  );
}

AdminEvent adminEventFromJson(Object? value) {
  final json = _object(value);
  for (final key in ['text-warning', 'image-warning']) {
    if (json.containsKey(key) && json[key] is! bool) {
      throw FormatException('Expected $key flag');
    }
  }
  return AdminEvent(
    id: _id(json['id']),
    title: _text(json, 'title'),
    description: _text(json, 'description'),
    image: _text(json, 'images'),
    place: _text(json, 'place'),
    municipality: _text(json, 'municipality'),
    address: _text(json, 'address'),
    startsAt: _date(json['start-date']),
    endsAt: json['end-date'] == null ? null : _date(json['end-date']),
    createdAt: _date(json['date-created']),
    state: switch (json['state']) {
      'Active' => AdminEventState.active,
      'Cancelled' => AdminEventState.cancelled,
      'Withdrawn' => AdminEventState.withdrawn,
      _ => throw const FormatException('Unknown event state'),
    },
    reviewStatus: switch (json['review-status']) {
      'Pending' => AdminReviewStatus.pending,
      'Approved' => AdminReviewStatus.approved,
      'Withdrawn' => AdminReviewStatus.withdrawn,
      _ => throw const FormatException('Unknown review state'),
    },
    creator: _person(json['creator'], creator: true),
    pendingReports: adminNonNegativeInt(json['pending-reports']),
    reviewedBy: json['reviewed-by'] == null
        ? null
        : _person(json['reviewed-by']),
    reviewedAt: json['reviewed-at'] == null ? null : _date(json['reviewed-at']),
    textWarning: json['text-warning'] as bool?,
    imageWarning: json['image-warning'] as bool?,
  );
}

AdminEventDetail adminEventDetailFromJson(Object? value) {
  final json = _object(value);
  final event = adminEventFromJson(json);
  final rows = json['reports'];
  if (rows is! List<Object?>) {
    throw const FormatException('Expected event reports');
  }
  final reports = rows.map((row) {
    final report = _object(row);
    if (report['type'] != 'Event' ||
        !['Pending', 'Accepted', 'Rejected'].contains(report['state']) ||
        report['ex-officio'] is! bool) {
      throw const FormatException('Invalid event report');
    }
    final target = report['reported-event'];
    if (target != null && _object(target)['id'] != event.id) {
      throw const FormatException('Report belongs to another event');
    }
    return AdminEventReport(
      id: _id(report['id']),
      state: _text(report, 'state'),
      reason: _text(report, 'reason'),
      createdAt: _date(report['date-created']),
      exOfficio: report['ex-officio'] as bool,
      reporter: report['reporter'] == null ? null : _person(report['reporter']),
      resolvedBy: report['resolved-by'] == null
          ? null
          : _person(report['resolved-by']),
      resolvedAt: report['date-resolved'] == null
          ? null
          : _date(report['date-resolved']),
      resolution: report['resolution'] == null
          ? null
          : _text(report, 'resolution'),
    );
  }).toList();
  return AdminEventDetail(event: event, reports: reports);
}

AdminEventPage adminEventPageFromJson(
  Object? value, {
  required int page,
  required int pageSize,
}) {
  final json = _object(value);
  final total = adminNonNegativeInt(json['total']);
  final pending = adminNonNegativeInt(json['pending-count']);
  final rows = json['events'];
  if (json['page-num'] != page ||
      json['page-size'] != pageSize ||
      rows is! List<Object?> ||
      rows.length > pageSize ||
      (rows.isEmpty && page * pageSize < total) ||
      (rows.isNotEmpty && page * pageSize + rows.length > total)) {
    throw const FormatException('Invalid backlog pagination');
  }
  final events = rows.map(adminEventFromJson).toList();
  if (events.map((event) => event.id).toSet().length != events.length) {
    throw const FormatException('Duplicate events in page');
  }
  return AdminEventPage(
    events: events,
    total: total,
    pendingCount: pending,
    nextPage: (page + 1) * pageSize < total ? page + 1 : null,
  );
}
