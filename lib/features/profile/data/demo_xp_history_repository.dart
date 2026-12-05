import '../models/xp_history.dart';
import '../repositories/xp_history_repository.dart';

/// Explicit fixtures per account; does not award XP or invent profile history.
class DemoXpHistoryRepository implements XpHistoryRepository {
  DemoXpHistoryRepository({
    Map<String, List<XpHistoryEntry>> entries = const {},
  }) : _entries = {
         for (final entry in entries.entries)
           entry.key: List<XpHistoryEntry>.unmodifiable(
             [...entry.value]..sort((a, b) => b.earnedAt.compareTo(a.earnedAt)),
           ),
       };

  final Map<String, List<XpHistoryEntry>> _entries;

  @override
  Future<XpHistoryPage> getHistory({
    required String userId,
    int pageNum = 0,
    int pageSize = 20,
  }) async {
    if (userId.isEmpty || pageNum < 0 || pageSize < 1 || pageSize > 100) {
      throw ArgumentError('Invalid account or XP history pagination');
    }
    final entries = _entries[userId] ?? const <XpHistoryEntry>[];
    return XpHistoryPage(
      items: entries.skip(pageNum * pageSize).take(pageSize).toList(),
      total: entries.length,
      pageNum: pageNum,
      pageSize: pageSize,
    );
  }
}
