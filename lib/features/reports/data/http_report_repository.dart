import '../../../core/network/api_client.dart';
import '../../profile/data/profile_api.dart';
import '../models/report_target.dart';
import '../repositories/report_repository.dart';

class HttpReportRepository implements ReportRepository {
  HttpReportRepository({required this.apiClient});
  final ApiClient apiClient;

  @override
  Future<void> submit({
    required String accountId,
    required ReportTarget target,
    required String reason,
  }) async {
    final normalized = reason.trim();
    if (!validReportReason(normalized)) {
      throw const ReportFailure(ReportFailureKind.invalidReason);
    }
    try {
      // Resolve the authenticated UUID with the same bearer and session scope.
      // A stale form cannot submit for a different account after sign-in changes.
      final session = await ProfileApi(apiClient)
          .own(accountId, forceRefresh: true);
      final ownIds = {session.profile['id'], session.profile['firebase-uid']};
      if (target.kind == ReportTargetKind.user && ownIds.contains(target.id)) {
        throw const ReportFailure(ReportFailureKind.notAllowed);
      }
      final isUser = target.kind == ReportTargetKind.user;
      final response = await apiClient.post(
        isUser ? 'reports/users' : 'reports/events',
        requestContext: session.requestContext,
        body: {
          isUser ? 'user-id' : 'event-id': isUser
              ? target.id
              : int.parse(target.id),
          'reason': normalized,
        },
      );
      final decoded = ApiClient.decodeOrThrow(response);
      final targetKey = isUser ? 'reported-user' : 'reported-event';
      final expectedId = isUser ? target.id : int.parse(target.id);
      if (response.statusCode != 201 ||
          decoded is! Map<String, Object?> ||
          decoded['id'] is! int ||
          (decoded['id'] as int) <= 0 ||
          decoded['type'] != (isUser ? 'User' : 'Event') ||
          decoded['state'] != 'Pending' ||
          decoded['ex-officio'] != false ||
          decoded['reason'] != normalized ||
          decoded[targetKey] is! Map<String, Object?> ||
          (decoded[targetKey] as Map<String, Object?>)['id'] != expectedId) {
        // The write may have happened. Never silently retry a POST or claim success.
        throw const ReportFailure(ReportFailureKind.uncertain);
      }
    } on ApiException catch (error) {
      final kind = switch (error.statusCode) {
        401 => ReportFailureKind.unauthenticated,
        404 => ReportFailureKind.notFound,
        409 => ReportFailureKind.alreadyPending,
        400 when error.message.startsWith('invalid reason:') =>
          ReportFailureKind.invalidReason,
        400 || 403 || 422 => ReportFailureKind.notAllowed,
        _ => ReportFailureKind.uncertain,
      };
      throw ReportFailure(kind);
    } on FormatException {
      throw const ReportFailure(ReportFailureKind.uncertain);
    }
  }
}
