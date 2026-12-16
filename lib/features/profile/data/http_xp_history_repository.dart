import '../../../core/network/api_client.dart';
import '../models/xp_history.dart';
import '../repositories/xp_history_repository.dart';
import 'profile_api.dart';
import 'xp_history_json_mapper.dart';

class HttpXpHistoryRepository implements XpHistoryRepository {
  HttpXpHistoryRepository({required this.apiClient})
    : _profiles = ProfileApi(apiClient);

  final ApiClient apiClient;
  final ProfileApi _profiles;

  @override
  Future<XpHistoryPage> getHistory({
    required String userId,
    int pageNum = 0,
    int pageSize = 20,
  }) async {
    if (pageNum < 0 ||
        pageSize < 1 ||
        pageSize > 100 ||
        pageNum > 2147483647 ~/ pageSize) {
      throw ArgumentError('Invalid XP history pagination');
    }
    final session = await _profiles.own(userId);
    final decoded = await apiClient.getJson(
      'users/me/xp-history',
      requestContext: session.requestContext,
      queryParameters: {'pageNum': '$pageNum', 'pageSize': '$pageSize'},
    );
    return xpHistoryPageFromJson(decoded, pageNum: pageNum, pageSize: pageSize);
  }
}
