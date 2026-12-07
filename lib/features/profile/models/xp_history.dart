enum XpAction { interestTest, attendance, rating, eventCreation, other }

/// A gain returned by the account's history. The API does not expose its ID
/// or the activity that generated it. Different gains can have identical data.
class XpHistoryEntry {
  const XpHistoryEntry({
    required this.action,
    required this.points,
    required this.earnedAt,
  }) : assert(points > 0);

  final XpAction action;
  final int points;

  /// The server stores calendar days, encoded as midnight UTC.
  final DateTime earnedAt;
}

class XpHistoryPage {
  XpHistoryPage({
    required List<XpHistoryEntry> items,
    required this.total,
    required this.pageNum,
    required this.pageSize,
  }) : items = List.unmodifiable(items);

  final List<XpHistoryEntry> items;
  final int total;
  final int pageNum;
  final int pageSize;
}
