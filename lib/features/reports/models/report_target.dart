import '../../activities/models/activity.dart';

enum ReportTargetKind { user, activity }

/// Client-side eligibility; the server repeats ownership and source checks.
class ReportTarget {
  const ReportTarget._(this.kind, this.id, this.name);
  final ReportTargetKind kind;
  final String id;
  final String name;

  static bool isUserId(String value) =>
      RegExp(r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$').hasMatch(value) &&
      value != '00000000-0000-0000-0000-000000000000';

  static ReportTarget? user({
    required String id,
    required String name,
    required Iterable<String> currentUserIds,
  }) {
    final ownIds = _ids(currentUserIds);
    final targetId = id.trim().toLowerCase();
    if (ownIds.isEmpty || !isUserId(targetId) || ownIds.contains(targetId)) {
      return null;
    }
    return ReportTarget._(ReportTargetKind.user, targetId, name);
  }

  static ReportTarget? activity(
    Activity activity, {
    required Iterable<String> currentUserIds,
  }) {
    final ownIds = _ids(currentUserIds);
    final creatorId = activity.creator?.userId?.trim().toLowerCase();
    final id = int.tryParse(activity.id);
    if (ownIds.isEmpty ||
        activity.source != ActivitySource.community ||
        activity.isWithdrawn ||
        id == null ||
        id <= 0 ||
        creatorId == null ||
        creatorId.isEmpty ||
        ownIds.contains(creatorId)) {
      return null;
    }
    return ReportTarget._(ReportTargetKind.activity, '$id', activity.title);
  }

  static Set<String> _ids(Iterable<String> values) => values
      .map((id) => id.trim().toLowerCase())
      .where((id) => id.isNotEmpty)
      .toSet();
}
