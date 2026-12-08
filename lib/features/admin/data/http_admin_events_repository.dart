import '../../../core/network/api_client.dart';
import '../models/admin_event.dart';
import '../models/admin_moderation_failure.dart';
import '../repositories/admin_events_repository.dart';
import 'admin_event_json_mapper.dart';
import 'admin_moderation_api.dart';

class HttpAdminEventsRepository implements AdminEventsRepository {
  HttpAdminEventsRepository({
    required ApiClient apiClient,
    required Future<String?> Function() idToken,
  }) : _api = AdminModerationApi(apiClient: apiClient, idToken: idToken);

  final AdminModerationApi _api;
  static const pageSize = 20;

  @override
  Future<AdminEventPage> getEvents(
    AdminEventFilter filter, {
    int page = 0,
    bool Function()? isCurrent,
  }) {
    if (page < 0 || filter.query.trim().runes.length > 100) {
      return Future.error(AdminModerationFailure.invalidInput);
    }
    return _api.request((headers) async {
      final raw = await _api.client.getJson(
        'admin/events/unofficial',
        headers: headers,
        queryParameters: {
          'pageNum': '$page',
          'pageSize': '$pageSize',
          if (filter.imageScanned != null)
            'image-scanned': '${filter.imageScanned}',
          'status': switch (filter.status) {
            null => 'all',
            AdminReviewStatus.pending => 'Pending',
            AdminReviewStatus.approved => 'Approved',
            AdminReviewStatus.withdrawn => 'Withdrawn',
          },
          if (filter.query.trim().isNotEmpty) 'q': filter.query.trim(),
          if (filter.alerts == AdminAlertFilter.flagged) 'flagged': 'true',
        },
      );
      final result = adminEventPageFromJson(
        raw,
        page: page,
        pageSize: pageSize,
      );
      if (filter.imageScanned != null &&
          result.events.any(
            (event) => event.imageScanned != filter.imageScanned,
          )) {
        throw AdminModerationFailure.alertsUnavailable;
      }
      if (filter.alerts == AdminAlertFilter.all) return result;
      if (result.events.any((event) => !event.alertsKnown)) {
        throw AdminModerationFailure.alertsUnavailable;
      }
      if (filter.alerts == AdminAlertFilter.flagged) {
        if (result.events.any((event) => !event.hasAlerts)) {
          throw AdminModerationFailure.invalidResponse;
        }
        return result;
      }
      // TODO(DP-100): flagged=false means ALL in backend #330. Filter each
      // server page, preserving its cursor; never claim an unfiltered total.
      return AdminEventPage(
        events: result.events.where((event) => !event.hasAlerts).toList(),
        nextPage: result.nextPage,
        pendingCount: result.pendingCount,
        total: null,
      );
    }, isCurrent: isCurrent);
  }

  @override
  Future<AdminEventDetail> getEvent(int id, {bool Function()? isCurrent}) =>
      _api.request((headers) async {
        _checkId(id);
        final detail = adminEventDetailFromJson(
          await _api.client.getJson('admin/events/$id', headers: headers),
        );
        if (detail.event.id != id) throw const FormatException('Wrong event');
        return detail;
      }, isCurrent: isCurrent);

  @override
  Future<AdminEvent> approve(int id, {bool Function()? isCurrent}) =>
      _api.request((headers) async {
        _checkId(id);
        final event = adminEventFromJson(
          await _api.client.postJson(
            'admin/events/$id/approve',
            headers: headers,
          ),
        );
        if (event.id != id ||
            event.reviewStatus != AdminReviewStatus.approved ||
            event.isWithdrawn) {
          throw const FormatException('Approval not confirmed');
        }
        return event;
      }, isCurrent: isCurrent);

  @override
  Future<AdminEvent> withdraw(
    int id, {
    required String reason,
    bool Function()? isCurrent,
  }) => _api.request((headers) async {
    _checkId(id);
    final trimmed = reason.trim();
    if (trimmed.isEmpty || trimmed.runes.length > 1000) {
      throw AdminModerationFailure.invalidInput;
    }
    final json = await _api.client.postJson(
      'admin/events/$id/withdraw',
      headers: headers,
      body: {'reason': trimmed},
    );
    if (json is! Map<String, Object?> ||
        adminNonNegativeInt(json['report-id']) == 0) {
      throw const FormatException('Expected withdrawal');
    }
    adminNonNegativeInt(json['accepted-reports']);
    adminNonNegativeInt(json['notified-users']);
    final event = adminEventFromJson(json['event']);
    if (event.id != id ||
        event.state != AdminEventState.withdrawn ||
        event.reviewStatus != AdminReviewStatus.withdrawn) {
      throw const FormatException('Withdrawal not confirmed');
    }
    return event;
  }, isCurrent: isCurrent);

  void _checkId(int id) {
    if (id <= 0) throw AdminModerationFailure.invalidInput;
  }
}
