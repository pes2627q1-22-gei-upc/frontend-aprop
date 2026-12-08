import '../../../core/network/api_client.dart';
import '../../activities/models/activity.dart';
import '../../activities/repositories/activity_details_repository.dart';
import '../models/app_notification.dart';
import '../../profile/data/profile_json_mapper.dart' show profileLevelFromName;
import '../../profile/models/received_friend_request.dart';
import '../../profile/models/user_profile.dart' show ProfileLevel;
import '../../profile/repositories/friendship_repository.dart';
import '../repositories/notification_repository.dart';
import 'notification_json_mapper.dart';

/// Received inbox and confirmed reads using the authenticated profile's UUID.
/// No synthetic user IDs or simulated social mutations.
class HttpNotificationRepository implements NotificationRepository {
  HttpNotificationRepository({
    required this.apiClient,
    required this.activityRepository,
    this.friendshipRepository,
  });
  final FriendshipRepository? friendshipRepository;
  final ApiClient apiClient;
  final ActivityDetailsRepository activityRepository;

  Future<({String id, ApiRequestContext requestContext})> _sessionFor(
    String accountId,
  ) async {
    if (accountId.isEmpty) throw ArgumentError.value(accountId, 'userId');
    // Freeze one authenticated context for this operation. A response from a
    // different signed-in account cannot resolve this caller's inbox.
    final requestContext = await apiClient.captureContext();
    final headers = requestContext.headers;
    if (!RegExp(r'^Bearer \S+$').hasMatch(headers['Authorization'] ?? '')) {
      throw ApiException(
        'Cal iniciar sessió per consultar els avisos.',
        statusCode: 401,
      );
    }
    final profile = await apiClient.getJson(
      'users/me',
      requestContext: requestContext,
    );
    if (profile is! Map<String, Object?>) {
      throw const FormatException('Expected the authenticated user profile');
    }
    final id = notificationUserId(profile['id']);
    final matchesUuid = accountId.toLowerCase() == id;
    if (!matchesUuid && profile['firebase-uid'] != accountId) {
      throw ApiException(
        'La sessió ha canviat. Torna a carregar els avisos.',
        statusCode: 401,
      );
    }
    return (id: id, requestContext: requestContext);
  }

  @override
  Future<List<AppNotification>> getNotifications(String userId) async {
    final session = await _sessionFor(userId);
    final decoded = await apiClient.getJson(
      'notifications/user/${session.id}',
      requestContext: session.requestContext,
    );
    if (decoded is! List<Object?>) {
      throw const FormatException('Expected a notification list');
    }
    final records = <NotificationRecord>[
      for (final row in decoded)
        if (row is Map<String, Object?>)
          NotificationRecord.fromJson(row, ownerId: session.id)
        else
          throw const FormatException('Expected a notification object'),
    ];
    final friends = friendshipRepository;
    final requests = friends == null
        ? const <ReceivedFriendRequest>[]
        : await friends.getReceivedRequests(userId);
    final resolutions =
        friends?.resolutions(userId) ?? const <FriendRequestResolution>[];
    final known = <String, ReceivedFriendRequest>{
      for (final r in requests) r.id: r,
      for (final r in resolutions) r.request.id: r.request,
    };
    if (records.isEmpty && known.isEmpty) return const [];
    if (records.map((record) => record.id).toSet().length != records.length) {
      throw const FormatException('Duplicate received notification ID');
    }
    final types = records.isEmpty
        ? const <String, NotificationType>{}
        : notificationTypesFromJson(
            await apiClient.getJson(
              'notificationtypes',
              requestContext: session.requestContext,
            ),
          );
    final activities = <String, ({Activity? activity, bool missing})>{};
    final people = <String, NotificationPerson>{};
    final jobs = <Future<void> Function()>[
      for (final id in records.map((r) => r.activityId).nonNulls.toSet())
        () async {
          try {
            final activity = await activityRepository.getActivityById(id);
            activities[id] = (activity: activity, missing: activity == null);
          } catch (error) {
            if (error is ApiException && error.statusCode == 401) rethrow;
            activities[id] = (activity: null, missing: false);
          }
        },
      for (final id in {
        ...records
            .where((r) => types[r.typeId] == NotificationType.socialUpdate)
            .map((r) => r.personId)
            .nonNulls,
        ...known.values.map((r) => r.senderId),
      })
        () async {
          var name = 'Una persona';
          try {
            final profile = await apiClient.getJson(
              'users/$id',
              requestContext: session.requestContext,
            );
            if (profile is Map<String, Object?> &&
                notificationUserId(profile['id']) == id) {
              for (final field in ['name', 'username']) {
                if (profile[field] case final String value
                    when value.trim().isNotEmpty) {
                  name = value.trim();
                  break;
                }
              }
            }
          } catch (error) {
            if (error is ApiException && error.statusCode == 401) rethrow;
            // A deleted or unavailable actor does not delete a received notice.
          }
          people[id] = NotificationPerson(id: id, name: name);
        },
    ];
    // Resolve each unique reference once per refresh, with a shared limit.
    for (var offset = 0; offset < jobs.length; offset += 4) {
      await Future.wait(jobs.skip(offset).take(4).map((job) => job()));
    }
    final matched = <String>{};
    final result = <AppNotification>[];
    for (final record in records) {
      final request = types[record.typeId] == NotificationType.friendRequest
          ? known.values
                    .where(
                      (r) =>
                          !matched.contains(r.id) &&
                          r.senderId == record.personId &&
                          (record.requestDate == null ||
                              r.sentAt == record.requestDate),
                    )
                    .firstOrNull ??
                known.values
                    .where(
                      (r) =>
                          !matched.contains(r.id) &&
                          r.senderId == record.personId,
                    )
                    .firstOrNull
          : types[record.typeId] == NotificationType.socialUpdate
          ? known.values
                .where(
                  (r) =>
                      !matched.contains(r.id) &&
                      r.senderId == record.personId &&
                      r.sentAt == record.requestDate,
                )
                .firstOrNull
          : null;
      if (request != null) {
        matched.add(request.id);
        result.add(
          _requestNotice(
            request,
            resolutions,
            people[request.senderId]!,
            id: record.id,
            isRead: record.isRead,
          ),
        );
      } else if (types[record.typeId] == NotificationType.friendRequest) {
        // A persisted request notice is actionable only while the matching
        // request remains pending in the canonical friend-requests response.
        continue;
      } else if (types[record.typeId] == NotificationType.socialUpdate &&
          record.isFriendSignup &&
          activities[record.activityId]?.activity != null &&
          people[record.personId] != null) {
        // #17: a friend joined an activity. Without the activity or the
        // friend it stays a generic Social notice below.
        result.add(
          AppNotification.activity(
            id: record.id,
            type: NotificationType.friendEnrolled,
            receivedAt: record.receivedAt,
            isRead: record.isRead,
            activity: activities[record.activityId]!.activity!,
            person: people[record.personId],
          ),
        );
      } else if (types[record.typeId] == NotificationType.levelUp &&
          _levelFromText(record.text) != null) {
        result.add(
          AppNotification.levelUp(
            id: record.id,
            receivedAt: record.receivedAt,
            isRead: record.isRead,
            level: _levelFromText(record.text)!,
          ),
        );
      } else {
        // TODO(DP-070): Social has no structured acceptance subtype. Keep it
        // generic; neither free text nor current friendship proves this event.
        result.add(
          AppNotification.received(
            id: record.id,
            receivedAt: record.receivedAt,
            isRead: record.isRead,
            type: types[record.typeId] ?? NotificationType.other,
            activityId: record.activityId,
            activity: activities[record.activityId]?.activity,
            activityUnavailable:
                activities[record.activityId]?.missing ?? false,
            person: types[record.typeId] == NotificationType.socialUpdate
                ? people[record.personId]
                : null,
            text: record.text,
          ),
        );
      }
    }
    // Requests without a persisted notification retain the API-backed card.
    for (final request in known.values.where((r) => !matched.contains(r.id))) {
      result.add(
        _requestNotice(
          request,
          resolutions,
          people[request.senderId]!,
          id: 'friend-request:${request.id}',
          isRead: true,
        ),
      );
    }
    return List.unmodifiable(result);
  }

  AppNotification _requestNotice(
    ReceivedFriendRequest request,
    List<FriendRequestResolution> resolutions,
    NotificationPerson person, {
    required String id,
    required bool isRead,
  }) => AppNotification.friendRequest(
    id: id,
    receivedAt: request.sentAt,
    person: person,
    requestId: request.id,
    status:
        resolutions
            .where((r) => r.request.id == request.id)
            .firstOrNull
            ?.status ??
        FriendRequestStatus.pending,
    isRead: isRead,
  );

  @override
  Future<void> markAsRead({
    required String userId,
    required String notificationId,
  }) async {
    final id = int.tryParse(notificationId);
    if (id == null || id < 1) {
      throw ArgumentError.value(notificationId, 'notificationId');
    }
    final session = await _sessionFor(userId);
    // TODO(DP-039): The server must also enforce recipient ownership. This
    // check prevents accidental writes but does not replace server security.
    final decoded = await apiClient.getJson(
      'notifications/$id',
      requestContext: session.requestContext,
    );
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Expected a notification object');
    }
    final notice = NotificationRecord.fromJson(decoded, ownerId: session.id);
    if (notice.id != '$id') {
      throw const FormatException('Unexpected notification ID');
    }
    if (notice.isRead) return;
    await apiClient.postJson(
      'notifications/$id/read',
      requestContext: session.requestContext,
    );
  }

  Future<void> markAllAsRead(String userId) async {
    final session = await _sessionFor(userId);
    await apiClient.postJson(
      'notifications/user/${session.id}/read',
      requestContext: session.requestContext,
    );
  }

  @override
  Future<FriendRequestStatus> respondToFriendRequest({
    required String userId,
    required String requestId,
    required bool accept,
  }) async {
    final repository = friendshipRepository;
    if (repository == null) {
      throw UnsupportedError('Friendship repository unavailable');
    }
    return (await repository.respond(
      userId: userId,
      requestId: requestId,
      accept: accept,
    )).status;
  }
}

// TODO(DP-091): the level is only in the text
// («Has assolit el nivell "Explorador/a". Enhorabona!»). If it cannot be read,
// the notice keeps the backend text and still opens the profile.
ProfileLevel? _levelFromText(String? text) {
  final name = RegExp(r'"([^"]+)"').firstMatch(text ?? '')?.group(1);
  return profileLevelFromName(name?.trim());
}
