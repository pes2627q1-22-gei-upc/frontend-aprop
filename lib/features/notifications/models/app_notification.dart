import '../../activities/models/activity.dart';
import '../../profile/models/user_profile.dart' show ProfileLevel;
import '../../profile/models/received_friend_request.dart';
export '../../profile/models/received_friend_request.dart'
    show FriendRequestStatus;

enum NotificationCategory { social, reminders, recommendations }

/// Structured action reported by the backend (`action` JSON field, #355).
enum NotificationAction {
  reminder,
  ratingReminder,
  recommendation,
  eventCancelled,
  friendRequest,
  friendAccepted,
  friendRejected,
  friendRemoved,
  friendSignup,
  friendUnenroll,
  eventPublished;

  static NotificationAction? fromWire(Object? value) {
    if (value is! String) return null;
    return switch (value.trim().toLowerCase()) {
      'reminder' => reminder,
      'rating-reminder' => ratingReminder,
      'recommendation' => recommendation,
      'event-cancelled' => eventCancelled,
      'friend-request' => friendRequest,
      'friend-accepted' => friendAccepted,
      'friend-rejected' => friendRejected,
      'friend-removed' => friendRemoved,
      'friend-signup' => friendSignup,
      'friend-unenroll' => friendUnenroll,
      'event-published' => eventPublished,
      _ => null,
    };
  }
}

/// Client inbox projection, not a declaration of backend/UML enum values.
enum NotificationType {
  activityPublished,
  friendRequest,
  friendRequestAccepted,
  friendEnrolled,
  reminder,
  recommendation,
  socialUpdate,

  /// An activity the person joined was cancelled by its creator (#47).
  activityCancelled,

  /// The person went to an activity and has not rated it yet (#62).
  ratingReminder,

  /// The person reached a new experience level (#66).
  levelUp,
  other;

  NotificationCategory? get category => switch (this) {
    // TODO(DP-071): no filter of the mockup is for cancellations; they are
    // about the person's plans, like the reminders.
    reminder ||
    activityCancelled ||
    ratingReminder => NotificationCategory.reminders,
    recommendation => NotificationCategory.recommendations,
    // DP-091: no filter of the mockup is about levels; only in «Tots».
    other || levelUp => null,
    _ => NotificationCategory.social,
  };
}

class NotificationPerson {
  const NotificationPerson({
    required this.id,
    required this.name,
    this.avatarAsset,
  });

  final String id;
  final String name;
  final String? avatarAsset;
}

/// Immutable received notice. Reading and responding are separate states.
class AppNotification {
  const AppNotification._({
    required this.id,
    required this.type,
    required this.receivedAt,
    required this.isRead,
    this.activity,
    this.person,
    this.requestId,
    this.requestStatus,
    this.relatedActivityId,
    this.activityUnavailable = false,
    this.text,
    this.level,
    this.typeName,
    this.action,
    this.friendUsername,
    this.friendName,
    this.eventTitle,
  });

  factory AppNotification.activity({
    required String id,
    required NotificationType type,
    required DateTime receivedAt,
    required Activity activity,
    NotificationPerson? person,
    bool isRead = false,
    String? typeName,
    NotificationAction? action,
    String? friendUsername,
    String? friendName,
    String? eventTitle,
    String? text,
  }) {
    if (type == NotificationType.friendRequest ||
        type == NotificationType.friendRequestAccepted ||
        type == NotificationType.socialUpdate ||
        type == NotificationType.other) {
      throw ArgumentError('Friendship notices use their named constructors.');
    }
    final needsPerson =
        type == NotificationType.friendEnrolled ||
        type == NotificationType.activityPublished;
    if (needsPerson != (person != null)) {
      throw ArgumentError('Only social activity notices require an actor.');
    }
    return AppNotification._(
      id: id,
      type: type,
      receivedAt: receivedAt,
      activity: activity,
      person: person,
      isRead: isRead,
      typeName: _trimOrNull(typeName),
      action: action,
      friendUsername: _trimOrNull(friendUsername),
      friendName: _trimOrNull(friendName),
      eventTitle: _trimOrNull(eventTitle),
      text: _trimOrNull(text),
    );
  }

  factory AppNotification.friendRequest({
    required String id,
    required DateTime receivedAt,
    required NotificationPerson person,
    required String requestId,
    FriendRequestStatus status = FriendRequestStatus.pending,
    bool isRead = false,
    String? typeName,
    NotificationAction? action,
    String? friendUsername,
    String? friendName,
    String? text,
  }) => AppNotification._(
    id: id,
    type: NotificationType.friendRequest,
    receivedAt: receivedAt,
    person: person,
    requestId: requestId,
    requestStatus: status,
    isRead: isRead,
    typeName: _trimOrNull(typeName),
    action: action,
    friendUsername: _trimOrNull(friendUsername),
    friendName: _trimOrNull(friendName),
    text: _trimOrNull(text),
  );

  factory AppNotification.friendRequestAccepted({
    required String id,
    required DateTime receivedAt,
    required NotificationPerson person,
    bool isRead = false,
    String? typeName,
    NotificationAction? action,
    String? friendUsername,
    String? friendName,
    String? text,
  }) => AppNotification._(
    id: id,
    type: NotificationType.friendRequestAccepted,
    receivedAt: receivedAt,
    person: person,
    isRead: isRead,
    typeName: _trimOrNull(typeName),
    action: action,
    friendUsername: _trimOrNull(friendUsername),
    friendName: _trimOrNull(friendName),
    text: _trimOrNull(text),
  );

  /// The person reached [level]; opening it shows their own profile.
  factory AppNotification.levelUp({
    required String id,
    required DateTime receivedAt,
    required ProfileLevel level,
    bool isRead = false,
  }) => AppNotification._(
    id: id,
    type: NotificationType.levelUp,
    receivedAt: receivedAt,
    isRead: isRead,
    level: level,
  );

  /// A received backend notice. A broad social category does not imply a
  /// friendship action; missing context must not delete the received notice.
  factory AppNotification.received({
    required String id,
    required NotificationType type,
    required DateTime receivedAt,
    required bool isRead,
    Activity? activity,
    String? activityId,
    NotificationPerson? person,
    bool activityUnavailable = false,
    String? text,
    String? typeName,
    NotificationAction? action,
    String? friendUsername,
    String? friendName,
    String? eventTitle,
  }) {
    if (!{
      NotificationType.reminder,
      NotificationType.recommendation,
      NotificationType.socialUpdate,
      NotificationType.activityCancelled,
      NotificationType.ratingReminder,
      // DP-091: a level notice whose level the app cannot read.
      NotificationType.levelUp,
      NotificationType.other,
    }.contains(type)) {
      throw ArgumentError(
        'A backend category does not identify a social action.',
      );
    }
    if (activityUnavailable && (activityId == null || activity != null)) {
      throw ArgumentError(
        'An unavailable activity needs its original reference.',
      );
    }
    if ((type == NotificationType.reminder ||
            type == NotificationType.recommendation ||
            type == NotificationType.activityCancelled ||
            type == NotificationType.ratingReminder) &&
        person != null) {
      throw ArgumentError(
        'Reminders and recommendations do not have an actor.',
      );
    }
    if (activity != null && activityId != null && activity.id != activityId) {
      throw ArgumentError(
        'Activity context must match its received reference.',
      );
    }
    return AppNotification._(
      id: id,
      type: type,
      receivedAt: receivedAt,
      isRead: isRead,
      activity: activity,
      relatedActivityId: activityId,
      activityUnavailable: activityUnavailable,
      person: person,
      text: _trimOrNull(text),
      typeName: _trimOrNull(typeName),
      action: action,
      friendUsername: _trimOrNull(friendUsername),
      friendName: _trimOrNull(friendName),
      eventTitle: _trimOrNull(eventTitle),
    );
  }

  static String? _trimOrNull(String? value) => switch (value?.trim()) {
    final trimmed? when trimmed.isNotEmpty => trimmed,
    _ => null,
  };

  final String id;
  final NotificationType type;
  final DateTime receivedAt;
  final bool isRead;
  final Activity? activity;
  final String? relatedActivityId;
  final bool activityUnavailable;

  /// New level of a [NotificationType.levelUp] notice.
  final ProfileLevel? level;

  String? get activityId => activity?.id ?? relatedActivityId;
  bool get canOpenActivity => activityId != null && !activityUnavailable;

  /// Publisher, requesting person, accepting person or enrolled friend.
  /// This is display context, not the UML's optional `amic` relationship.
  final NotificationPerson? person;
  final String? requestId;
  final FriendRequestStatus? requestStatus;

  /// Legacy free text written by the backend (in Catalan). Used only as a
  /// fallback when neither [action] nor structured context is available (#355).
  final String? text;

  /// Optional structured fields returned by the backend (#355).
  final String? typeName;
  final NotificationAction? action;
  final String? friendUsername;
  final String? friendName;
  final String? eventTitle;

  NotificationCategory? get category => type.category;

  AppNotification markRead() => _copy(isRead: true);

  AppNotification resolveRequest(
    FriendRequestStatus status, {
    bool markRead = true,
  }) {
    if (type != NotificationType.friendRequest ||
        status == FriendRequestStatus.pending) {
      throw ArgumentError('Only a received request can be resolved.');
    }
    return _copy(isRead: markRead ? true : isRead, requestStatus: status);
  }

  AppNotification _copy({bool? isRead, FriendRequestStatus? requestStatus}) =>
      AppNotification._(
        id: id,
        type: type,
        receivedAt: receivedAt,
        isRead: isRead ?? this.isRead,
        activity: activity,
        person: person,
        requestId: requestId,
        requestStatus: requestStatus ?? this.requestStatus,
        relatedActivityId: relatedActivityId,
        activityUnavailable: activityUnavailable,
        text: text,
        level: level,
        typeName: typeName,
        action: action,
        friendUsername: friendUsername,
        friendName: friendName,
        eventTitle: eventTitle,
      );
}
