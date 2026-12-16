import 'dart:async';

import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/reports/models/report_target.dart';
import 'package:aprop/features/reports/repositories/report_repository.dart';

const reporterId = '11111111-1111-4111-8111-111111111111';
const reportedId = '22222222-2222-4222-8222-222222222222';
ReportTarget userTarget() => ReportTarget.user(
  id: reportedId,
  name: 'Laia Soler',
  currentUserIds: [reporterId],
)!;
Activity reportActivity({
  ActivitySource source = ActivitySource.community,
  ActivityState state = ActivityState.active,
  String? creatorId = reportedId,
  String id = '12',
}) => Activity(
  id: id,
  title: 'Teatre sota les estrelles',
  category: 'Teatre',
  municipality: 'Tarragona',
  startsAt: DateTime(2026, 12, 20, 20),
  imageAsset: '',
  source: source,
  state: state,
  creator: ActivityCreator(
    name: 'Laia Soler',
    isFriend: false,
    userId: creatorId,
  ),
);
ReportTarget eventTarget() =>
    ReportTarget.activity(reportActivity(), currentUserIds: [reporterId])!;

class FakeReportRepository implements ReportRepository {
  final submissions =
      <({String accountId, ReportTarget target, String reason})>[];
  Object? error;
  Completer<void>? pending;
  @override
  Future<void> submit({
    required String accountId,
    required ReportTarget target,
    required String reason,
  }) async {
    submissions.add((accountId: accountId, target: target, reason: reason));
    if (pending case final task?) await task.future;
    if (error case final failure?) throw failure;
  }
}
