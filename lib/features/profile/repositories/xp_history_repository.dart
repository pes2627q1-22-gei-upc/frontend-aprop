import '../models/xp_history.dart';

abstract interface class XpHistoryRepository {
  /// The signed-in account's history, newest first. Pages start at zero.
  /// [userId] is the current account's Firebase UID or server UUID, never
  /// another person's profile. Returns an empty page only on a successful
  /// empty query; authentication, transport and invalid data errors throw.
  Future<XpHistoryPage> getHistory({
    required String userId,
    int pageNum = 0,
    int pageSize = 20,
  });
}
