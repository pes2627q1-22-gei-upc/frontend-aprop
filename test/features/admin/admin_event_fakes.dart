import 'package:aprop/features/admin/data/admin_event_json_mapper.dart';
import 'package:aprop/features/admin/models/admin_event.dart';
import 'package:aprop/features/admin/repositories/admin_events_repository.dart';

const creatorId = 'aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee';

Map<String, Object?> adminPersonJson({String id = creatorId}) => {
  'id': id,
  'username': 'laia',
  'name': 'Laia de prova',
  'profile-picture': '',
};

Map<String, Object?> adminEventJson({
  int id = 42,
  String status = 'Pending',
  String state = 'Active',
  String creator = creatorId,
  bool flagged = false,
}) => {
  'id': id,
  'title': 'Teatre al parc $id',
  'description': 'Una activitat cultural.',
  'images': '',
  'place': 'Plaça de prova',
  'municipality': 'Girona',
  'address': 'Adreça de prova',
  'start-date': '2026-12-20T19:00:00Z',
  'end-date': '2026-12-20T21:00:00Z',
  'date-created': '2026-12-06T09:00:00Z',
  'state': state,
  'review-status': status,
  'reviewed-by': null,
  'reviewed-at': null,
  'creator': {
    ...adminPersonJson(id: creator),
    'email': 'laia@example.test',
    'account-state': 'Active',
  },
  'pending-reports': 1,
  'text-warning': flagged,
  'image-warning': false,
};

Map<String, Object?> adminReportJson() => {
  'id': 8,
  'type': 'Event',
  'state': 'Pending',
  'reason': 'Motiu de prova.',
  'date-created': '2026-12-06T10:00:00Z',
  'ex-officio': false,
  'reporter': adminPersonJson(),
  'reported-event': {'id': 42},
  'resolved-by': null,
  'date-resolved': null,
  'resolution': null,
};

Map<String, Object?> adminDetailJson({
  Map<String, Object?>? event,
  List<Object?>? reports,
}) => {
  ...(event ?? adminEventJson()),
  'reports': reports ?? [adminReportJson()],
};

AdminEvent eventFixture({
  int id = 42,
  String status = 'Pending',
  String state = 'Active',
  String creator = creatorId,
}) => adminEventFromJson(
  adminEventJson(id: id, status: status, state: state, creator: creator),
);

AdminEventDetail detailFixture({AdminEvent? event}) => AdminEventDetail(
  event: event ?? eventFixture(),
  reports: adminEventDetailFromJson(adminDetailJson()).reports,
);

class FakeAdminEventsRepository implements AdminEventsRepository {
  final pages = <int>[];
  final filters = <AdminEventFilter>[];
  int detailCalls = 0;
  int approveCalls = 0;
  int withdrawCalls = 0;
  String? submittedReason;
  AdminEvent current = eventFixture();
  Future<AdminEventPage> Function(AdminEventFilter, int)? listResponse;
  Future<AdminEventDetail> Function(int)? detailResponse;
  Future<AdminEvent> Function(int)? approveResponse;
  Future<AdminEvent> Function(int, String)? withdrawResponse;

  @override
  Future<AdminEventPage> getEvents(
    AdminEventFilter filter, {
    int page = 0,
    bool Function()? isCurrent,
  }) async {
    pages.add(page);
    filters.add(filter);
    return listResponse?.call(filter, page) ??
        AdminEventPage(
          events: filter.status == null || filter.status == current.reviewStatus
              ? [current]
              : [],
          nextPage: null,
          pendingCount: current.reviewStatus == AdminReviewStatus.pending
              ? 1
              : 0,
          total: 1,
        );
  }

  @override
  Future<AdminEventDetail> getEvent(
    int id, {
    bool Function()? isCurrent,
  }) async {
    detailCalls++;
    return detailResponse?.call(id) ?? detailFixture(event: current);
  }

  @override
  Future<AdminEvent> approve(int id, {bool Function()? isCurrent}) async {
    approveCalls++;
    if (approveResponse != null) return approveResponse!(id);
    current = eventFixture(id: id, status: 'Approved');
    return current;
  }

  @override
  Future<AdminEvent> withdraw(
    int id, {
    required String reason,
    bool Function()? isCurrent,
  }) async {
    withdrawCalls++;
    submittedReason = reason;
    if (withdrawResponse != null) return withdrawResponse!(id, reason);
    current = eventFixture(id: id, status: 'Withdrawn', state: 'Withdrawn');
    return current;
  }
}
