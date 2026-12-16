import '../../../core/network/api_client.dart';
import '../models/admin_event.dart';
import '../models/admin_report.dart';
import '../models/admin_moderation_failure.dart';
import '../repositories/admin_reports_repository.dart';
import 'admin_json.dart';
import 'admin_moderation_api.dart';
import 'admin_report_json_mapper.dart';

class HttpAdminReportsRepository implements AdminReportsRepository {
  HttpAdminReportsRepository({
    required ApiClient apiClient,
    required Future<String?> Function() idToken,
  }) : _api = AdminModerationApi(apiClient: apiClient, idToken: idToken);
  final AdminModerationApi _api;
  static const pageSize = 20;
  @override
  Future<AdminReportPage> getReports(
    AdminReportFilter filter, {
    int page = 0,
    bool Function()? isCurrent,
  }) {
    if (page < 0 || page > 2147483647 ~/ pageSize) {
      return Future.error(AdminModerationFailure.invalidInput);
    }
    return _api.request(
      (headers) async => adminReportPageFromJson(
        await _api.client.getJson(
          'admin/reports',
          headers: headers,
          queryParameters: {
            'pageNum': '$page',
            'pageSize': '$pageSize',
            if (filter.state != null)
              'state': switch (filter.state!) {
                AdminReportState.pending => 'Pending',
                AdminReportState.accepted => 'Accepted',
                AdminReportState.rejected => 'Rejected',
              },
            if (filter.type != null)
              'type': filter.type == AdminReportType.user ? 'User' : 'Event',
          },
        ),
        page: page,
        pageSize: pageSize,
        filter: filter,
      ),
      isCurrent: isCurrent,
    );
  }

  @override
  Future<AdminReport> getReport(int id, {bool Function()? isCurrent}) {
    if (id <= 0) return Future.error(AdminModerationFailure.invalidInput);
    return _api.request((headers) async {
      final report = adminReportFromJson(
        await _api.client.getJson('admin/reports/$id', headers: headers),
      );
      if (report.id != id) throw const FormatException('Wrong report');
      return report;
    }, isCurrent: isCurrent);
  }

  @override
  Future<AdminReportResult> resolve(
    AdminReport report, {
    required String moderatorId,
    required AdminReportDecision decision,
    required String resolution,
    bool Function()? isCurrent,
  }) {
    final reason = resolution.trim();
    if (!report.canResolve(moderatorId) ||
        reason.isEmpty ||
        reason.runes.length > 1000) {
      return Future.error(AdminModerationFailure.invalidInput);
    }
    return _api.request((headers) async {
      final response = await _api.client.post(
        'admin/reports/${report.id}/resolve',
        headers: headers,
        body: {'decision': decision.name, 'resolution': reason},
      );
      final json = adminObject(ApiClient.decodeOrThrow(response));
      final resolved = adminReportFromJson(json['report']);
      final expected = decision == AdminReportDecision.accept
          ? AdminReportState.accepted
          : AdminReportState.rejected;
      if (response.statusCode != 200 ||
          resolved.id != report.id ||
          resolved.type != report.type ||
          resolved.targetId != report.targetId ||
          resolved.state != expected ||
          resolved.resolution != reason ||
          resolved.resolvedBy?.id.toLowerCase() != moderatorId.toLowerCase()) {
        throw const FormatException('Unconfirmed report resolution');
      }
      if (decision == AdminReportDecision.reject &&
          (json['deactivation'] != null || json['withdrawal'] != null)) {
        throw const FormatException('Unexpected moderation on rejection');
      }
      if (decision == AdminReportDecision.accept &&
          (report.type == AdminReportType.user
              ? resolved.user?.accountState != 'Deactivated'
              : resolved.event?.state != AdminEventState.withdrawn)) {
        throw const FormatException('Unconfirmed report consequence');
      }
      bool? synced;
      if (json['deactivation'] != null) {
        final effect = adminObject(json['deactivation']);
        final user = adminObject(effect['user']);
        if (report.type != AdminReportType.user ||
            user['id'] != report.targetId ||
            user['account-state'] != 'Deactivated' ||
            effect['report-id'] != report.id ||
            effect['firebase-synced'] is! bool) {
          throw const FormatException('Wrong deactivation');
        }
        adminNonNegativeInt(effect['accepted-reports']);
        adminNonNegativeInt(effect['withdrawn-events']);
        adminNonNegativeInt(effect['notified-users']);
        synced = effect['firebase-synced'] as bool;
      }
      if (json['withdrawal'] != null) {
        final effect = adminObject(json['withdrawal']);
        final event = adminObject(effect['event']);
        if (report.type != AdminReportType.event ||
            event['id'].toString() != report.targetId ||
            event['state'] != 'Withdrawn' ||
            effect['report-id'] != report.id) {
          throw const FormatException('Wrong withdrawal');
        }
        adminNonNegativeInt(effect['accepted-reports']);
        adminNonNegativeInt(effect['notified-users']);
      }
      return AdminReportResult(report: resolved, firebaseSynced: synced);
    }, isCurrent: isCurrent);
  }
}
