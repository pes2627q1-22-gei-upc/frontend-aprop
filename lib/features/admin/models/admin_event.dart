enum AdminReviewStatus { pending, approved, withdrawn }

enum AdminEventState { active, cancelled, withdrawn }

enum AdminAlertFilter { all, flagged, unflagged }

class AdminEventFilter {
  const AdminEventFilter({
    this.status = AdminReviewStatus.pending,
    this.alerts = AdminAlertFilter.all,
    this.query = '',
    this.imageScanned,
  });

  /// Null means all review states.
  final AdminReviewStatus? status;
  final AdminAlertFilter alerts;
  final String query;
  final bool? imageScanned;
}

class AdminPerson {
  const AdminPerson({
    required this.id,
    required this.username,
    required this.name,
    this.email = '',
    this.picture = '',
    this.accountState = '',
  });

  final String id;
  final String username;
  final String name;
  final String email;
  final String picture;
  final String accountState;
  String get displayName => name.trim().isEmpty ? username : name;
}

class AdminEvent {
  const AdminEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.place,
    required this.municipality,
    required this.address,
    required this.startsAt,
    required this.createdAt,
    required this.state,
    required this.reviewStatus,
    required this.creator,
    required this.pendingReports,
    this.endsAt,
    this.reviewedAt,
    this.reviewedBy,
    this.textWarning,
    this.textWarningReason,
    this.textRiskScore,
    this.textCheckedAt,
    this.imageWarning,
    this.imageScanned,
    this.imageWarningLabel,
    this.imageRiskScore,
    this.imageScannedAt,
  });

  final int id;
  final String title;
  final String description;
  final String image;
  final String place;
  final String municipality;
  final String address;
  final DateTime startsAt;
  final DateTime? endsAt;
  final DateTime createdAt;
  final AdminEventState state;
  final AdminReviewStatus reviewStatus;
  final AdminPerson creator;
  final AdminPerson? reviewedBy;
  final DateTime? reviewedAt;
  final int pendingReports;
  // Null means the backend has not deployed the alert fields, not "no alert".
  final bool? textWarning;
  final String? textWarningReason;
  final double? textRiskScore;
  final DateTime? textCheckedAt;

  /// Editing title/description invalidates the date but may retain the old flag.
  bool get hasCurrentTextAnalysis =>
      textWarning != null && textCheckedAt != null;

  final bool? imageWarning;
  final bool? imageScanned;
  final String? imageWarningLabel;
  final double? imageRiskScore;
  final DateTime? imageScannedAt;
  bool get alertsKnown => textWarning != null && imageWarning != null;
  bool get hasAlerts => textWarning == true || imageWarning == true;
  bool get isWithdrawn =>
      state == AdminEventState.withdrawn ||
      reviewStatus == AdminReviewStatus.withdrawn;
  bool isOwn(String moderatorId) =>
      creator.id.toLowerCase() == moderatorId.toLowerCase();
}

class AdminEventReport {
  const AdminEventReport({
    required this.id,
    required this.state,
    required this.reason,
    required this.createdAt,
    required this.exOfficio,
    this.reporter,
    this.resolvedBy,
    this.resolvedAt,
    this.resolution,
  });
  final int id;
  final String state;
  final String reason;
  final DateTime createdAt;
  final bool exOfficio;
  final AdminPerson? reporter;
  final AdminPerson? resolvedBy;
  final DateTime? resolvedAt;
  final String? resolution;
}

class AdminEventDetail {
  AdminEventDetail({
    required this.event,
    required List<AdminEventReport> reports,
  }) : reports = List.unmodifiable(reports);
  final AdminEvent event;
  final List<AdminEventReport> reports;
}

class AdminEventPage {
  AdminEventPage({
    required List<AdminEvent> events,
    required this.nextPage,
    required this.pendingCount,
    required this.total,
  }) : events = List.unmodifiable(events);
  final List<AdminEvent> events;
  final int? nextPage;
  final int pendingCount;

  /// Unknown for client-side "without alerts" filtering.
  final int? total;
}
