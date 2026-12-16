import 'admin_event.dart';

enum AdminAccountState { active, deactivated }

class AdminUserFilter {
  const AdminUserFilter({
    this.query = '',
    this.state,
    this.onlyReported = false,
  });
  final String query;
  final AdminAccountState? state;
  final bool onlyReported;
}

class AdminUser {
  const AdminUser({
    required this.person,
    required this.state,
    required this.isAdmin,
    required this.registeredAt,
    required this.pendingReports,
    required this.acceptedReports,
    required this.unofficialEvents,
    this.deactivatedBy,
    this.deactivatedAt,
    this.deactivationReason,
  });
  final AdminPerson person;
  final AdminAccountState state;
  final bool isAdmin;
  final DateTime registeredAt;
  final int pendingReports;
  final int acceptedReports;
  final int unofficialEvents;
  final AdminPerson? deactivatedBy;
  final DateTime? deactivatedAt;
  final String? deactivationReason;
  String get id => person.id;
  bool isSelf(String moderatorId) =>
      id.toLowerCase() == moderatorId.toLowerCase();
}

class AdminUserReport {
  const AdminUserReport({
    required this.report,
    required this.isEvent,
    this.eventId,
    this.eventTitle,
  });
  final AdminEventReport report;
  final bool isEvent;
  final int? eventId;
  final String? eventTitle;
}

class AdminUserDetail {
  AdminUserDetail({
    required this.user,
    required List<AdminEvent> events,
    required List<AdminUserReport> reports,
  }) : events = List.unmodifiable(events),
       reports = List.unmodifiable(reports);
  final AdminUser user;
  final List<AdminEvent> events;
  final List<AdminUserReport> reports;
}

class AdminUserPage {
  AdminUserPage({
    required List<AdminUser> users,
    required this.total,
    required this.nextPage,
  }) : users = List.unmodifiable(users);
  final List<AdminUser> users;
  final int total;
  final int? nextPage;
}

/// A confirmed API mutation. Firebase sync can fail after the database commit.
class AdminUserActionResult {
  const AdminUserActionResult({
    required this.user,
    required this.affectedEvents,
    required this.firebaseSynced,
  });
  final AdminUser user;
  final int affectedEvents;
  final bool firebaseSynced;
}
