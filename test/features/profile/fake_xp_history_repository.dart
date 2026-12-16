import 'package:aprop/features/profile/models/xp_history.dart';
import 'package:aprop/features/profile/repositories/xp_history_repository.dart';

typedef HistoryRequest = ({String userId, int pageNum, int pageSize});

class FakeXpHistoryRepository implements XpHistoryRepository {
  final requests = <HistoryRequest>[];
  Future<XpHistoryPage> Function(HistoryRequest)? onGet;
  XpHistoryPage result = historyPage();

  @override
  Future<XpHistoryPage> getHistory({
    required String userId,
    int pageNum = 0,
    int pageSize = 20,
  }) async {
    final request = (userId: userId, pageNum: pageNum, pageSize: pageSize);
    requests.add(request);
    return onGet == null ? result : onGet!(request);
  }
}

XpHistoryEntry historyEntry({
  XpAction action = XpAction.attendance,
  int points = 20,
  DateTime? date,
}) => XpHistoryEntry(
  action: action,
  points: points,
  earnedAt: date ?? DateTime.utc(2026, 12, 5),
);

XpHistoryPage historyPage({
  List<XpHistoryEntry> items = const [],
  int? total,
  int pageNum = 0,
  int pageSize = 20,
}) => XpHistoryPage(
  items: items,
  total: total ?? items.length,
  pageNum: pageNum,
  pageSize: pageSize,
);
