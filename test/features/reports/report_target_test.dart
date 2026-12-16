import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/reports/models/report_target.dart';
import 'package:aprop/features/reports/repositories/report_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'report_test_data.dart';

void main() {
  test(
    'User targets reject self, aliases, missing identity and invalid IDs',
    () {
      for (final id in [
        '',
        'demo-user',
        reporterId,
        reporterId.toUpperCase(),
        '00000000-0000-0000-0000-000000000000',
      ]) {
        expect(
          ReportTarget.user(id: id, name: 'User', currentUserIds: [reporterId]),
          isNull,
        );
      }
      expect(
        ReportTarget.user(id: reportedId, name: 'User', currentUserIds: []),
        isNull,
      );
      expect(userTarget().id, reportedId);
    },
  );
  test('Only other people’s unofficial, non-withdrawn events are eligible', () {
    for (final source in [
      ActivitySource.culturalAgenda,
      ActivitySource.external,
    ]) {
      expect(
        ReportTarget.activity(
          reportActivity(source: source),
          currentUserIds: [reporterId],
        ),
        isNull,
      );
    }
    for (final event in [
      reportActivity(creatorId: reporterId),
      reportActivity(creatorId: null),
      reportActivity(state: ActivityState.withdrawn),
      reportActivity(id: 'demo'),
      reportActivity(id: '0'),
    ]) {
      expect(
        ReportTarget.activity(event, currentUserIds: [reporterId]),
        isNull,
      );
    }
    expect(
      ReportTarget.activity(
        reportActivity(state: ActivityState.cancelled),
        currentUserIds: [reporterId],
      ),
      isNotNull,
    );
    expect(eventTarget().kind, ReportTargetKind.activity);
  });
  test(
    'Reason boundary uses Unicode code points and trims surrounding space',
    () {
      expect(validReportReason('  '), isFalse);
      expect(validReportReason('  ${'😀' * 1000}  '), isTrue);
      expect(validReportReason('😀' * 1001), isFalse);
      expect(validReportReason('e\u0301' * 501), isFalse);
    },
  );
}
