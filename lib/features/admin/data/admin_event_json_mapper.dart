import '../models/admin_event.dart';
import 'admin_json.dart';

export 'admin_json.dart' show adminNonNegativeInt;

AdminEvent adminEventFromJson(Object? value) {
  final json = adminObject(value);
  for (final key in ['text-warning', 'image-warning', 'image-scanned']) {
    if (json.containsKey(key) && json[key] is! bool) {
      throw FormatException('Expected $key flag');
    }
  }
  final textReason = json['text-warning-reason'];
  final textScore = json['text-risk-score'];
  final textCheckedAt = json['text-checked-at'] == null
      ? null
      : adminTimestamp(json['text-checked-at']);
  if ((textReason != null && textReason is! String) ||
      (textScore != null &&
          (textScore is! num ||
              !textScore.isFinite ||
              textScore < 0 ||
              textScore > 1)) ||
      (textCheckedAt != null &&
          (json['text-warning'] is! bool || textScore == null))) {
    throw const FormatException('Invalid text analysis metadata');
  }
  final scanned = json['image-scanned'] as bool?;
  final score = json['image-risk-score'];
  final label = json['image-warning-label'];
  if ((score != null &&
          (score is! num || !score.isFinite || score < 0 || score > 1)) ||
      (label != null && label is! String) ||
      (scanned == true &&
          (score == null ||
              label is! String ||
              label.isEmpty ||
              json['image-scanned-at'] == null ||
              json['image-warning'] is! bool))) {
    throw const FormatException('Invalid image scan metadata');
  }
  return AdminEvent(
    id: adminPositiveInt(json['id']),
    title: adminText(json, 'title'),
    description: adminText(json, 'description'),
    image: adminText(json, 'images'),
    place: adminText(json, 'place'),
    municipality: adminText(json, 'municipality'),
    address: adminText(json, 'address'),
    startsAt: adminTimestamp(json['start-date']),
    endsAt: json['end-date'] == null ? null : adminTimestamp(json['end-date']),
    createdAt: adminTimestamp(json['date-created']),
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
    creator: adminPerson(json['creator'], creator: true),
    pendingReports: adminNonNegativeInt(json['pending-reports']),
    reviewedBy: json['reviewed-by'] == null
        ? null
        : adminPerson(json['reviewed-by']),
    reviewedAt: json['reviewed-at'] == null
        ? null
        : adminTimestamp(json['reviewed-at']),
    textWarning: json['text-warning'] as bool?,
    textWarningReason: textReason as String?,
    textRiskScore: (textScore as num?)?.toDouble(),
    textCheckedAt: textCheckedAt,
    imageWarning: json['image-warning'] as bool?,
    imageScanned: scanned,
    imageWarningLabel: label as String?,
    imageRiskScore: (score as num?)?.toDouble(),
    imageScannedAt: json['image-scanned-at'] == null
        ? null
        : adminTimestamp(json['image-scanned-at']),
  );
}

AdminEventDetail adminEventDetailFromJson(Object? value) {
  final json = adminObject(value);
  final event = adminEventFromJson(json);
  final rows = json['reports'];
  if (rows is! List<Object?>) {
    throw const FormatException('Expected event reports');
  }
  final reports = rows.map((row) {
    final report = adminObject(row);
    if (report['type'] != 'Event' ||
        !['Pending', 'Accepted', 'Rejected'].contains(report['state']) ||
        report['ex-officio'] is! bool) {
      throw const FormatException('Invalid event report');
    }
    final target = report['reported-event'];
    if (target != null && adminObject(target)['id'] != event.id) {
      throw const FormatException('Report belongs to another event');
    }
    return AdminEventReport(
      id: adminPositiveInt(report['id']),
      state: adminText(report, 'state'),
      reason: adminText(report, 'reason'),
      createdAt: adminTimestamp(report['date-created']),
      exOfficio: report['ex-officio'] as bool,
      reporter: report['reporter'] == null
          ? null
          : adminPerson(report['reporter']),
      resolvedBy: report['resolved-by'] == null
          ? null
          : adminPerson(report['resolved-by']),
      resolvedAt: report['date-resolved'] == null
          ? null
          : adminTimestamp(report['date-resolved']),
      resolution: report['resolution'] == null
          ? null
          : adminText(report, 'resolution'),
    );
  }).toList();
  return AdminEventDetail(event: event, reports: reports);
}

AdminEventPage adminEventPageFromJson(
  Object? value, {
  required int page,
  required int pageSize,
}) {
  final json = adminObject(value);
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
