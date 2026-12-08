import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/notifications/data/http_notification_repository.dart';
import 'package:aprop/features/notifications/models/app_notification.dart';
import 'package:aprop/features/notifications/presentation/formatters/notification_formatter.dart';
import 'package:aprop/features/profile/data/http_friendship_repository.dart';
import 'package:aprop/features/profile/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../activities/backend_event_fixture.dart';
import '../activities/fake_activity_repository.dart';
import 'backend_notification_fixture.dart';

http.Response json(Object? data, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(data)),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  late FakeActivityRepository activities;
  setUp(() {
    activities = FakeActivityRepository()
      ..findActivity = (id) async =>
          activityFromJson(backendEvent(int.parse(id)));
  });
  HttpNotificationRepository repository(
    Future<http.Response> Function(http.Request) handle, {
    Future<String?> Function()? token,
  }) => HttpNotificationRepository(
    apiClient: ApiClient(
      idToken: token ?? () async => 'test-token',
      client: MockClient(handle),
    ),
    activityRepository: activities,
  );

  test('Acceptance wording in a generic Social notice does not invent a structured acceptance event', () async {
    final client = ApiClient(
      idToken: () async => 'test-token',
      client: MockClient((request) async {
        switch (request.url.path) {
          case '/users/me':
            return json(backendOwnProfile());
          case '/users/me/friend-requests':
            return json([]);
          case '/notifications/user/$backendUserId':
            return json([
              {
                ...backendNotification(8, type: 41, event: null),
                'friend-id': backendOtherUserId,
                'request-date': '2026-10-25T12:34:56.123456',
                'text': "Marc ha acceptat la teva sol·licitud d'amistat",
              },
            ]);
          case '/notificationtypes':
            return json(backendNotificationTypes);
          case '/users/$backendOtherUserId':
            return json({'id': backendOtherUserId, 'name': 'Marc Vidal'});
          default:
            throw StateError('Unexpected endpoint ${request.url}');
        }
      }),
    );
    final repo = HttpNotificationRepository(
      apiClient: client,
      activityRepository: activities,
      friendshipRepository: HttpFriendshipRepository(apiClient: client),
    );
    final notice = (await repo.getNotifications(firebaseAccountId)).single;
    expect(notice.type, NotificationType.socialUpdate);
    expect(notice.category, NotificationCategory.social);
    expect(notice.person!.id, backendOtherUserId);
    expect(notice.requestId, isNull);
    expect(notice.requestStatus, isNull);
    // #311: the backend's text, with the username, reaches the card.
    expect(notice.text, "Marc ha acceptat la teva sol·licitud d'amistat");
  });

  test(
    'Uses the real profile UUID and names from the type catalogue',
    () async {
      final paths = <String>[];
      final repo = repository((request) async {
        paths.add(request.url.path);
        expect(request.headers['Authorization'], 'Bearer test-token');
        if (request.url.path == '/users/me') {
          expect(request.headers.containsKey('X-User-ID'), isFalse);
          return json(backendOwnProfile());
        }
        expect(request.headers.containsKey('X-User-ID'), isFalse);
        if (request.url.path == '/notificationtypes') {
          return json(backendNotificationTypes);
        }
        if (request.url.path == '/users/$backendOtherUserId') {
          return json({'id': backendOtherUserId, 'name': 'Laia Soler'});
        }
        expect(request.url.path, '/notifications/user/$backendUserId');
        return json([
          backendNotification(1),
          backendNotification(2, type: 83),
          {
            ...backendNotification(3, type: 41),
            'friend-id': backendOtherUserId,
          },
        ]);
      });
      final notices = await repo.getNotifications(firebaseAccountId);
      expect(notices.map((n) => n.category), [
        NotificationCategory.reminders,
        NotificationCategory.recommendations,
        NotificationCategory.social,
      ]);
      // A Social notice with a friend and an activity is a friend joining it.
      expect(notices.last.type, NotificationType.friendEnrolled);
      expect(notices.last.requestStatus, isNull);
      expect(notices.last.person!.name, 'Laia Soler');
      expect(activities.requestedIds, ['7']);
      expect(paths, [
        '/users/me',
        '/notifications/user/$backendUserId',
        '/notificationtypes',
        '/users/$backendOtherUserId',
      ]);
      expect(() => notices.clear(), throwsUnsupportedError);
    },
  );

  group('A friend joining an activity (#17)', () {
    Future<List<AppNotification>> inbox(
      Map<String, Object?> notice, {
      bool activityExists = true,
    }) {
      if (!activityExists) activities.findActivity = (_) async => null;
      return repository((request) async {
        switch (request.url.path) {
          case '/users/me':
            return json(backendOwnProfile());
          case '/notifications/user/$backendUserId':
            return json([notice]);
          case '/notificationtypes':
            return json(backendNotificationTypes);
          case '/users/$backendOtherUserId':
            return json({'id': backendOtherUserId, 'name': 'Laia Soler'});
          default:
            throw StateError('Unexpected endpoint ${request.url}');
        }
      }).getNotifications(firebaseAccountId);
    }

    Map<String, Object?> signup(String text) => {
      ...backendNotification(5, type: 41, event: 12),
      'friend-id': backendOtherUserId,
      'text': text,
    };

    test('becomes a card with the friend and the activity to open', () async {
      final notice = (await inbox(signup("laia s'ha apuntat a Activitat 12")))
          .single;
      expect(notice.type, NotificationType.friendEnrolled);
      expect(notice.category, NotificationCategory.social);
      expect(notice.person!.id, backendOtherUserId);
      expect(notice.person!.name, 'Laia Soler');
      expect(notice.activity!.id, '12');
      expect(notice.canOpenActivity, isTrue);
      expect(notice.isRead, isFalse);
    });

    test('a friend leaving the activity is not shown as joining', () async {
      final notice = (await inbox(
        signup("laia s'ha desapuntat de Activitat 12"),
      )).single;
      expect(notice.type, NotificationType.socialUpdate);
      expect(notice.activityId, '12');
    });

    test('without the activity it stays a generic Social notice', () async {
      final notice = (await inbox(
        signup("laia s'ha apuntat a Activitat 12"),
        activityExists: false,
      )).single;
      expect(notice.type, NotificationType.socialUpdate);
      expect(notice.activityUnavailable, isTrue);
    });
  });

  group('Level-up notice (#66, DP-091)', () {
    Future<AppNotification> notice(String text) async {
      final notices = await repository((request) async {
        switch (request.url.path) {
          case '/users/me':
            return json(backendOwnProfile());
          case '/notifications/user/$backendUserId':
            return json([
              {...backendNotification(9, type: 64, event: null), 'text': text},
            ]);
          case '/notificationtypes':
            return json([
              ...backendNotificationTypes,
              {'id': 64, 'name': 'Nivell'},
            ]);
          default:
            throw StateError('Unexpected endpoint ${request.url}');
        }
      }).getNotifications(firebaseAccountId);
      return notices.single;
    }

    test('reads the new level from the backend text', () async {
      final level = await notice(
        'Has assolit el nivell "Aventurer/a cultural". Enhorabona!',
      );
      expect(level.type, NotificationType.levelUp);
      expect(level.level, ProfileLevel.adventurer);
      expect(level.category, isNull);
      expect(level.isRead, isFalse);
    });

    test('an unknown level keeps the backend text', () async {
      final level = await notice('Has assolit el nivell "Mestre/a".');
      expect(level.type, NotificationType.levelUp);
      expect(level.level, isNull);
      expect(level.text, 'Has assolit el nivell "Mestre/a".');
    });
  });

  test('A genuine empty inbox needs no type/context lookups', () async {
    final paths = <String>[];
    final repo = repository((request) async {
      paths.add(request.url.path);
      return json(request.url.path == '/users/me' ? backendOwnProfile() : []);
    });
    expect(await repo.getNotifications(firebaseAccountId), isEmpty);
    expect(paths, ['/users/me', '/notifications/user/$backendUserId']);
    expect(activities.requestedIds, isEmpty);
  });

  test('A shared friend reference does not attach actors to reminders or recommendations', () async {
    final repo = repository((request) async {
      if (request.url.path == '/users/me') return json(backendOwnProfile());
      if (request.url.path == '/notificationtypes') {
        return json(backendNotificationTypes);
      }
      if (request.url.path == '/users/$backendOtherUserId') {
        return json({'id': backendOtherUserId, 'name': 'Laia'});
      }
      return json([
        for (final type in [19, 83, 41])
          {
            ...backendNotification(type, type: type),
            'friend-id': backendOtherUserId,
          },
      ]);
    });
    final notices = await repo.getNotifications(firebaseAccountId);
    expect(notices, hasLength(3));
    expect(notices.first.person, isNull);
    expect(notices[1].person, isNull);
    expect(notices.last.person!.name, 'Laia');
  });

  test(
    'Transport and identity failures are not turned into an empty inbox',
    () async {
      for (final failedPath in [
        '/users/me',
        '/notifications/user/$backendUserId',
        '/notificationtypes',
      ]) {
        final repo = repository((request) async {
          if (request.url.path == failedPath) {
            return json({'error': 'offline'}, 503);
          }
          if (request.url.path == '/users/me') return json(backendOwnProfile());
          return json([backendNotification(1)]);
        });
        await expectLater(
          repo.getNotifications(firebaseAccountId),
          throwsA(isA<ApiException>()),
        );
      }
      var calls = 0;
      final noSession = repository((_) async {
        calls++;
        return json([]);
      }, token: () async => null);
      await expectLater(
        noSession.getNotifications(firebaseAccountId),
        throwsA(isA<ApiException>()),
      );
      expect(calls, 0);
    },
  );

  test('Malformed payloads are distinct from an empty inbox', () async {
    for (final body in [
      null,
      {'events': []},
      [null],
      [
        {...backendNotification(1), 'notification-date': null},
      ],
      [
        {...backendNotification(1), 'read': 'false'},
      ],
      [backendNotification(1), backendNotification(1)],
    ]) {
      final repo = repository(
        (request) async =>
            json(request.url.path == '/users/me' ? backendOwnProfile() : body),
      );
      await expectLater(
        repo.getNotifications(firebaseAccountId),
        throwsFormatException,
      );
    }
  });

  test('Wrong account profiles and foreign inbox rows are rejected', () async {
    var inboxCalls = 0;
    final mismatched = repository((request) async {
      if (request.url.path == '/users/me') {
        return json(backendOwnProfile(firebaseId: 'another-account'));
      }
      inboxCalls++;
      return json([]);
    });
    await expectLater(
      mismatched.getNotifications(firebaseAccountId),
      throwsA(isA<ApiException>()),
    );
    expect(inboxCalls, 0);
    final foreign = repository(
      (request) async => json(
        request.url.path == '/users/me'
            ? backendOwnProfile()
            : [
                {...backendNotification(1), 'user-id': backendOtherUserId},
              ],
      ),
    );
    await expectLater(
      foreign.getNotifications(firebaseAccountId),
      throwsFormatException,
    );
  });

  test(
    'Unknown categories remain as unclassified notices without social actions',
    () async {
      final repo = repository((request) async {
        if (request.url.path == '/users/me') return json(backendOwnProfile());
        if (request.url.path == '/notificationtypes') {
          return json([
            ...backendNotificationTypes,
            {'id': 99, 'name': 'A future type'},
          ]);
        }
        return json([
          backendNotification(1, type: 99, event: null),
          backendNotification(2, type: 500, event: null),
        ]);
      });
      final notices = await repo.getNotifications(firebaseAccountId);
      expect(
        notices.map((notice) => notice.type),
        everyElement(NotificationType.other),
      );
      expect(notices.map((notice) => notice.category), everyElement(isNull));
      expect(
        notices.map((notice) => notice.requestStatus),
        everyElement(isNull),
      );
    },
  );

  test(
    'Missing and temporarily unavailable activities preserve received notices',
    () async {
      activities.findActivity = (id) async {
        if (id == '7') return null;
        throw ApiException.network();
      };
      final repo = repository((request) async {
        if (request.url.path == '/users/me') return json(backendOwnProfile());
        if (request.url.path == '/notificationtypes') {
          return json(backendNotificationTypes);
        }
        return json([backendNotification(1), backendNotification(2, event: 8)]);
      });
      final notices = await repo.getNotifications(firebaseAccountId);
      expect(notices, hasLength(2));
      expect(notices.first.activityId, '7');
      expect(notices.first.activityUnavailable, isTrue);
      expect(notices.first.canOpenActivity, isFalse);
      expect(notices.last.activityId, '8');
      expect(notices.last.activityUnavailable, isFalse);
      expect(notices.last.canOpenActivity, isTrue);
    },
  );

  test(
    'One lookup per unique actor; missing names do not drop social notices',
    () async {
      var actorCalls = 0;
      final repo = repository((request) async {
        if (request.url.path == '/users/me') return json(backendOwnProfile());
        if (request.url.path == '/notificationtypes') {
          return json(backendNotificationTypes);
        }
        if (request.url.path == '/users/$backendOtherUserId') {
          actorCalls++;
          return json({'error': 'not found'}, 404);
        }
        return json([
          for (var id = 1; id <= 3; id++)
            {
              ...backendNotification(id, type: 41, event: null),
              'friend-id': backendOtherUserId,
            },
        ]);
      });
      final notices = await repo.getNotifications(firebaseAccountId);
      expect(notices, hasLength(3));
      expect(notices.first.person!.name, 'Una persona');
      expect(actorCalls, 1);
    },
  );

  test('Reading is persisted only after success, and refresh reads the server state', () async {
    var read = false;
    var fail = true;
    var writes = 0;
    final repo = repository((request) async {
      if (request.url.path == '/users/me') return json(backendOwnProfile());
      if (request.url.path == '/notificationtypes') {
        return json(backendNotificationTypes);
      }
      if (request.method == 'POST') {
        writes++;
        expect(request.url.path, '/notifications/1/read');
        if (fail) return json({'error': 'offline'}, 503);
        read = true;
        return json({'message': 'notification 1 read'});
      }
      final notice = backendNotification(1, read: read);
      return json(request.url.path == '/notifications/1' ? notice : [notice]);
    });
    expect(
      (await repo.getNotifications(firebaseAccountId)).single.isRead,
      isFalse,
    );
    await expectLater(
      repo.markAsRead(userId: firebaseAccountId, notificationId: '1'),
      throwsA(isA<ApiException>()),
    );
    expect(read, isFalse);
    fail = false;
    await repo.markAsRead(userId: firebaseAccountId, notificationId: '1');
    await repo.markAsRead(userId: firebaseAccountId, notificationId: '1');
    expect(writes, 2);
    expect(
      (await repo.getNotifications(firebaseAccountId)).single.isRead,
      isTrue,
    );
  });

  test(
    'Reading a foreign or different notification never sends a write',
    () async {
      for (final row in [
        {...backendNotification(1), 'user-id': backendOtherUserId},
        backendNotification(2),
      ]) {
        var writes = 0;
        final repo = repository((request) async {
          if (request.url.path == '/users/me') return json(backendOwnProfile());
          if (request.method == 'POST') writes++;
          return json(row);
        });
        await expectLater(
          repo.markAsRead(userId: firebaseAccountId, notificationId: '1'),
          throwsFormatException,
        );
        expect(writes, 0);
      }
    },
  );

  test(
    'One operation keeps its token while the next account resolves afresh',
    () async {
      var token = 'first-token';
      var currentAccount = firebaseAccountId;
      final seenTokens = <String?>[];
      final repo = repository((request) async {
        if (request.url.path == '/users/me') {
          final profile = currentAccount == firebaseAccountId
              ? backendOwnProfile()
              : backendOwnProfile(
                  id: backendOtherUserId,
                  firebaseId: currentAccount,
                );
          token = 'second-token';
          return json(profile);
        }
        seenTokens.add(request.headers['Authorization']);
        return json([]);
      }, token: () async => token);
      await repo.getNotifications(firebaseAccountId);
      currentAccount = 'second-account';
      await repo.getNotifications(currentAccount);
      expect(seenTokens, ['Bearer first-token', 'Bearer second-token']);
    },
  );

  test('Context lookup concurrency is bounded', () async {
    var active = 0;
    var maximum = 0;
    final gates = <Completer<void>>[];
    activities.findActivity = (id) async {
      active++;
      if (active > maximum) maximum = active;
      final gate = Completer<void>();
      gates.add(gate);
      await gate.future;
      active--;
      return activityFromJson(backendEvent(int.parse(id)));
    };
    final repo = repository((request) async {
      if (request.url.path == '/users/me') return json(backendOwnProfile());
      if (request.url.path == '/notificationtypes') {
        return json(backendNotificationTypes);
      }
      return json([
        for (var id = 1; id <= 6; id++) backendNotification(id, event: id),
      ]);
    });
    final loading = repo.getNotifications(firebaseAccountId);
    await Future<void>.delayed(Duration.zero);
    expect(gates, hasLength(4));
    for (final gate in gates.toList()) {
      gate.complete();
    }
    await Future<void>.delayed(Duration.zero);
    expect(gates, hasLength(6));
    for (final gate in gates.skip(4)) {
      gate.complete();
    }
    await loading;
    expect(maximum, 4);
  });

  test('HTTP friendship responses never simulate confirmation', () async {
    var calls = 0;
    final repo = repository((_) async {
      calls++;
      return json({});
    });
    await expectLater(
      repo.respondToFriendRequest(
        userId: firebaseAccountId,
        requestId: 'req-1',
        accept: true,
      ),
      throwsUnsupportedError,
    );
    expect(calls, 0);
  });

  test(
    'A backend rating reminder (#207) becomes the card to rate the activity',
    () async {
      final repo = repository(
        (request) async => switch (request.url.path) {
          '/users/me' => json(backendOwnProfile()),
          '/notifications/user/$backendUserId' => json([
            {
              ...backendNotification(31, type: 57, event: 7),
              'text': "No t'oblidis de valorar l'esdeveniment Jazz al parc!",
            },
            backendNotification(32, type: 19, event: 7),
          ]),
          '/notificationtypes' => json([
            ...backendNotificationTypes,
            {'id': 57, 'name': 'Valoracio'},
          ]),
          _ => throw StateError('Unexpected endpoint ${request.url}'),
        },
      );
      final notices = await repo.getNotifications(firebaseAccountId);
      final rate = notices.singleWhere((n) => n.id == '31');
      expect(rate.type, NotificationType.ratingReminder);
      expect(rate.category, NotificationCategory.reminders);
      expect(rate.activity!.id, '7');
      expect(
        notices.singleWhere((n) => n.id == '32').type,
        NotificationType.reminder,
      );
    },
  );

  test('#355: structured fields and ?lang= localize notifications in es/en even with Catalan text', () async {
    final previous = LocaleController.active;
    try {
      LocaleController.active = const Locale('en');
      final seenLangByPath = <String, String?>{};
      final repo = HttpNotificationRepository(
        apiClient: ApiClient(
          idToken: () async => 'test-token',
          language: () => 'en',
          client: MockClient((request) async {
            seenLangByPath[request.url.path] =
                request.url.queryParameters['lang'];
            switch (request.url.path) {
              case '/users/me':
                return json(backendOwnProfile());
              case '/notificationtypes':
                return json(backendNotificationTypes);
              case '/users/$backendOtherUserId':
                // Simulate unavailable user profile to verify fallback to
                // structured friend-name / friend-username.
                return json({'error': 'not found'}, 404);
              case '/notifications/user/$backendUserId':
                return json([
                  {
                    ...backendNotification(40, type: 41, event: null),
                    'friend-id': backendOtherUserId,
                    'type-name': 'Social',
                    'action': 'friend-accepted',
                    'friend-username': 'marc_v',
                    'friend-name': 'Marc Vidal',
                    'text': "marc_v ha acceptat la teva sol·licitud d'amistat",
                  },
                  {
                    ...backendNotification(41, type: 41, event: 7),
                    'friend-id': backendOtherUserId,
                    'type-name': 'Social',
                    'action': 'friend-unenroll',
                    'friend-username': 'marc_v',
                    'friend-name': 'Marc Vidal',
                    'event-title': 'Jazz in the Park',
                    'text': "marc_v s'ha desapuntat de Jazz al parc",
                  },
                  {
                    ...backendNotification(42, type: 41, event: 7),
                    'friend-id': backendOtherUserId,
                    'type-name': 'Social',
                    'action': 'event-published',
                    'friend-username': 'marc_v',
                    'friend-name': 'Marc Vidal',
                    'event-title': 'Jazz in the Park',
                    'text': 'marc_v ha publicat Jazz al parc',
                  },
                  {
                    ...backendNotification(43, type: 19, event: 7),
                    'type-name': 'Recordatori',
                    'action': 'reminder',
                    'event-title': 'Jazz in the Park',
                    'text': 'Jazz al parc comença aviat. No hi faltis!',
                  },
                ]);
              default:
                throw StateError('Unexpected endpoint ${request.url}');
            }
          }),
        ),
        activityRepository: activities,
      );

      final notices = await repo.getNotifications(firebaseAccountId);
      expect(seenLangByPath['/notifications/user/$backendUserId'], 'en');
      expect(seenLangByPath['/notificationtypes'], isNull);

      final accepted = notices.singleWhere((n) => n.id == '40');
      expect(accepted.type, NotificationType.friendRequestAccepted);
      expect(accepted.action, NotificationAction.friendAccepted);
      expect(accepted.person?.name, 'Marc Vidal');
      expect(
        notificationMessage(accepted),
        '@marc_v accepted your friend request.',
      );

      final unenrolled = notices.singleWhere((n) => n.id == '41');
      expect(unenrolled.type, NotificationType.socialUpdate);
      expect(unenrolled.action, NotificationAction.friendUnenroll);
      expect(unenrolled.eventTitle, 'Jazz in the Park');
      expect(
        notificationMessage(unenrolled),
        '@marc_v left “Jazz in the Park”.',
      );

      final published = notices.singleWhere((n) => n.id == '42');
      expect(published.type, NotificationType.activityPublished);
      expect(published.action, NotificationAction.eventPublished);
      expect(
        notificationMessage(published),
        '@marc_v published “Jazz in the Park”.',
      );

      final reminder = notices.singleWhere((n) => n.id == '43');
      expect(reminder.type, NotificationType.reminder);
      expect(reminder.action, NotificationAction.reminder);
      expect(reminder.eventTitle, 'Jazz in the Park');
      expect(notificationMessage(reminder), '“Jazz in the Park” starts soon.');
    } finally {
      LocaleController.active = previous;
    }
  });
}
