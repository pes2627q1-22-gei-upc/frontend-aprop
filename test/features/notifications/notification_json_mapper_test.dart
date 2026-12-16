import 'dart:ui';

import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/notifications/data/notification_json_mapper.dart';
import 'package:aprop/features/notifications/models/app_notification.dart';
import 'package:aprop/features/notifications/presentation/formatters/notification_formatter.dart';
import 'package:aprop/features/activities/models/activity.dart';
import 'package:flutter_test/flutter_test.dart';

import 'backend_notification_fixture.dart';
import 'notification_test_data.dart';

void main() {
  test('Required fields never become invented IDs, dates or unread flags', () {
    for (final patch in <Map<String, Object?>>[
      {'id': null},
      {'id': -1},
      {'type': '19'},
      {'read': null},
      {'notification-date': 'not-a-date'},
      {'notification-date': '0001-01-01T00:00:00'},
      {'friend-id': 12},
      {'event': 0},
      {'user-id': 1},
    ]) {
      expect(
        () => NotificationRecord.fromJson({
          ...backendNotification(1),
          ...patch,
        }, ownerId: backendUserId),
        throwsFormatException,
      );
    }
  });

  test(
    'Received timestamps retain explicit offsets and zone-less calendar fields',
    () {
      final zoned = NotificationRecord.fromJson({
        ...backendNotification(1),
        'notification-date': '2026-10-26T13:05:00+02:00',
      }, ownerId: backendUserId);
      expect(zoned.receivedAt, DateTime.utc(2026, 10, 26, 11, 5));
      final local = NotificationRecord.fromJson(
        backendNotification(1),
        ownerId: backendUserId,
      );
      expect(local.receivedAt, DateTime(2026, 10, 26, 10, 5));
    },
  );

  test(
    'Type metadata must be valid; category spelling is independent of IDs',
    () {
      for (final payload in [
        null,
        {},
        [null],
        [
          {'id': 1},
        ],
        [
          {'id': 1, 'name': 'Social'},
          {'id': 1, 'name': 'Recordatori'},
        ],
      ]) {
        expect(() => notificationTypesFromJson(payload), throwsFormatException);
      }
      final types = notificationTypesFromJson([
        {'id': 92, 'name': ' Recomanació '},
        {'id': 18, 'name': 'SOCIAL'},
        {'id': 45, 'name': 'SolicitudAmistat'},
        {'id': 7, 'name': 'Nivell'},
      ]);
      expect(types['92'], NotificationType.recommendation);
      expect(types['18'], NotificationType.socialUpdate);
      expect(types['45'], NotificationType.friendRequest);
      expect(types['7'], NotificationType.levelUp);
      expect(() => types.clear(), throwsUnsupportedError);
    },
  );

  test('A rating reminder without its activity uses a generic text', () {
    final notice = AppNotification.received(
      id: '2',
      type: NotificationType.ratingReminder,
      receivedAt: notificationNow,
      isRead: false,
      activityId: '7',
      activityUnavailable: true,
    );
    expect(notificationMessage(notice), 'Tens una activitat per valorar.');
    expect(notice.canOpenActivity, isFalse);
  });

  test('Generic notices preserve missing context through a confirmed read', () {
    final original = AppNotification.received(
      id: '1',
      type: NotificationType.reminder,
      receivedAt: notificationNow,
      isRead: false,
      activityId: '7',
      activityUnavailable: true,
    );
    final read = original.markRead();
    expect(original.isRead, isFalse);
    expect(read.isRead, isTrue);
    expect(read.activityId, '7');
    expect(read.activityUnavailable, isTrue);
    expect(read.canOpenActivity, isFalse);
    expect(notificationMessage(read), 'Tens un recordatori cultural.');
    expect(
      notificationActivitySchedule(
        Activity(
          id: 'unknown',
          title: 'Concert',
          category: 'Música',
          municipality: 'Manresa',
          startsAt: DateTime(1),
          imageAsset: 'assets/images/jazz_al_parc.jpg',
          source: ActivitySource.culturalAgenda,
        ),
      ),
      'Data no informada',
    );
    expect(
      () => original.resolveRequest(FriendRequestStatus.accepted),
      throwsArgumentError,
    );
  });

  group('#311: el text del backend', () {
    AppNotification received(
      NotificationType type, {
      String? text,
      Activity? activity,
      NotificationPerson? person,
    }) => AppNotification.received(
      id: '1',
      type: type,
      receivedAt: notificationNow,
      isRead: false,
      activity: activity,
      person: person,
      text: text,
    );

    test(
      'Substitueix els textos genèrics quan no hi ha camps estructurats',
      () {
        expect(
          notificationMessage(
            received(
              NotificationType.socialUpdate,
              person: const NotificationPerson(id: 'marc', name: 'Marc Vidal'),
              text: "marc_v ha acceptat la teva sol·licitud d'amistat",
            ),
          ),
          "marc_v ha acceptat la teva sol·licitud d'amistat",
        );
        expect(
          notificationMessage(
            received(
              NotificationType.reminder,
              text: 'Jazz al parc comença aviat. No hi faltis!',
            ),
          ),
          'Jazz al parc comença aviat. No hi faltis!',
        );
        expect(
          notificationMessage(received(NotificationType.other, text: 'Hola!')),
          'Hola!',
        );
      },
    );

    test('Sense text, o amb text buit, es queda el de l’app', () {
      expect(
        notificationMessage(received(NotificationType.other, text: '   ')),
        'Tens un nou avís.',
      );
      expect(
        notificationMessage(
          received(NotificationType.reminder, activity: notificationActivity),
        ),
        '“Jazz al parc” comença aviat.',
      );
    });

    test('Es conserva en marcar-lo com a llegit', () {
      final read = received(NotificationType.other, text: 'Hola!').markRead();
      expect(read.text, 'Hola!');
    });

    test('Si l’app sap què ha passat, en fa servir la frase traduïda', () {
      expect(
        notificationMessage(
          received(
            NotificationType.activityCancelled,
            activity: notificationActivity,
            text: "Jazz al parc s'ha cancel·lat.",
          ),
        ),
        'S’ha cancel·lat «Jazz al parc».',
      );
      expect(
        notificationMessage(
          received(
            NotificationType.reminder,
            activity: notificationActivity,
            text: 'Jazz al parc comença aviat. No hi faltis!',
          ),
        ),
        '“Jazz al parc” comença aviat.',
      );
    });
  });

  group('#355: camps estructurats i missatges localitzats (ca/es/en)', () {
    test(
      'NotificationRecord.fromJson parseja els camps estructurats opcionals',
      () {
        final record = NotificationRecord.fromJson({
          ...backendNotification(99, type: 41, event: 7),
          'friend-id': backendOtherUserId,
          'type-name': 'Social',
          'action': 'friend-unenroll',
          'friend-username': 'marc_v',
          'friend-name': 'Marc Vidal',
          'event-title': 'Jazz in the Park',
          'text': "marc_v s'ha desapuntat de Jazz al parc",
        }, ownerId: backendUserId);
        expect(record.typeName, 'Social');
        expect(record.action, NotificationAction.friendUnenroll);
        expect(record.friendUsername, 'marc_v');
        expect(record.friendName, 'Marc Vidal');
        expect(record.eventTitle, 'Jazz in the Park');
        expect(record.isFriendSignup, isFalse);

        final signupRecord = NotificationRecord.fromJson({
          ...backendNotification(100, type: 41, event: 7),
          'friend-id': backendOtherUserId,
          'action': 'friend-signup',
          'text': "text qualsevol que no s'ha d'interpretar",
        }, ownerId: backendUserId);
        expect(signupRecord.action, NotificationAction.friendSignup);
        expect(signupRecord.isFriendSignup, isTrue);

        final unknownAction = NotificationRecord.fromJson({
          ...backendNotification(101, type: 41, event: null),
          'action': 'future-unknown-action',
          'friend-name': '   ',
          'event-title': '',
        }, ownerId: backendUserId);
        expect(unknownAction.action, isNull);
        expect(unknownAction.friendName, isNull);
        expect(unknownAction.eventTitle, isNull);
      },
    );

    test('markRead conserva tots els camps estructurats', () {
      final notice = AppNotification.received(
        id: '50',
        type: NotificationType.socialUpdate,
        receivedAt: notificationNow,
        isRead: false,
        typeName: 'Social',
        action: NotificationAction.friendRemoved,
        friendUsername: 'marc_v',
        friendName: 'Marc Vidal',
        eventTitle: 'Jazz al parc',
        text: 'marc_v ha eliminat amistat',
      );
      final read = notice.markRead();
      expect(read.isRead, isTrue);
      expect(read.typeName, 'Social');
      expect(read.action, NotificationAction.friendRemoved);
      expect(read.friendUsername, 'marc_v');
      expect(read.friendName, 'Marc Vidal');
      expect(read.eventTitle, 'Jazz al parc');
      expect(read.text, 'marc_v ha eliminat amistat');
    });

    for (final entry in <String, Map<NotificationAction, String>>{
      'ca': {
        NotificationAction.reminder: '“Jazz al parc” comença aviat.',
        NotificationAction.ratingReminder:
            'Com va anar “Jazz al parc”? Valora-la.',
        NotificationAction.recommendation: '“Jazz al parc” et pot interessar.',
        NotificationAction.eventCancelled: 'S’ha cancel·lat «Jazz al parc».',
        NotificationAction.friendRequest:
            '@marc_v t’ha enviat una sol·licitud d’amistat.',
        NotificationAction.friendAccepted:
            '@marc_v ha acceptat la teva sol·licitud d’amistat.',
        NotificationAction.friendRejected:
            '@marc_v ha rebutjat la teva sol·licitud d’amistat.',
        NotificationAction.friendRemoved:
            '@marc_v ha eliminat l’amistat amb tu.',
        NotificationAction.friendSignup:
            '@marc_v s’ha apuntat a “Jazz al parc”.',
        NotificationAction.friendUnenroll:
            '@marc_v s’ha desapuntat de “Jazz al parc”.',
        NotificationAction.eventPublished:
            '@marc_v ha publicat “Jazz al parc”.',
      },
      'es': {
        NotificationAction.reminder: '“Jazz al parc” empieza pronto.',
        NotificationAction.ratingReminder:
            '¿Qué tal fue “Jazz al parc”? Valórala.',
        NotificationAction.recommendation: '“Jazz al parc” te puede interesar.',
        NotificationAction.eventCancelled: 'Se ha cancelado «Jazz al parc».',
        NotificationAction.friendRequest:
            '@marc_v te ha enviado una solicitud de amistad.',
        NotificationAction.friendAccepted:
            '@marc_v ha aceptado tu solicitud de amistad.',
        NotificationAction.friendRejected:
            '@marc_v ha rechazado tu solicitud de amistad.',
        NotificationAction.friendRemoved:
            '@marc_v ha eliminado la amistad contigo.',
        NotificationAction.friendSignup:
            '@marc_v se ha apuntado a “Jazz al parc”.',
        NotificationAction.friendUnenroll:
            '@marc_v se ha desapuntado de “Jazz al parc”.',
        NotificationAction.eventPublished:
            '@marc_v ha publicado “Jazz al parc”.',
      },
      'en': {
        NotificationAction.reminder: '“Jazz al parc” starts soon.',
        NotificationAction.ratingReminder: 'How was “Jazz al parc”? Rate it.',
        NotificationAction.recommendation: '“Jazz al parc” might interest you.',
        NotificationAction.eventCancelled: '«Jazz al parc» has been cancelled.',
        NotificationAction.friendRequest: '@marc_v sent you a friend request.',
        NotificationAction.friendAccepted:
            '@marc_v accepted your friend request.',
        NotificationAction.friendRejected:
            '@marc_v declined your friend request.',
        NotificationAction.friendRemoved:
            '@marc_v removed you from their friends.',
        NotificationAction.friendSignup:
            '@marc_v signed up for “Jazz al parc”.',
        NotificationAction.friendUnenroll: '@marc_v left “Jazz al parc”.',
        NotificationAction.eventPublished: '@marc_v published “Jazz al parc”.',
      },
    }.entries) {
      test(
        'Totes les accions es tradueixen a ${entry.key} amb @username encara que arribi text en català',
        () {
          final previous = LocaleController.active;
          try {
            LocaleController.active = Locale(entry.key);
            for (final actionEntry in entry.value.entries) {
              final action = actionEntry.key;
              final isSocialAction = switch (action) {
                NotificationAction.reminder ||
                NotificationAction.ratingReminder ||
                NotificationAction.recommendation ||
                NotificationAction.eventCancelled => false,
                _ => true,
              };
              final notice = AppNotification.received(
                id: 'a-${action.name}',
                type: isSocialAction
                    ? NotificationType.socialUpdate
                    : NotificationType.reminder,
                receivedAt: notificationNow,
                isRead: false,
                action: action,
                friendName: isSocialAction ? 'Marc Vidal' : null,
                friendUsername: isSocialAction ? 'marc_v' : null,
                eventTitle: 'Jazz al parc',
                text: 'Text antic només en català que no s’ha de mostrar',
              );
              expect(
                notificationMessage(notice),
                actionEntry.value,
                reason: 'action=${action.name}, lang=${entry.key}',
              );
            }
          } finally {
            LocaleController.active = previous;
          }
        },
      );
    }

    test('Mostra @username sense duplicar @ i fa fallback a friendName o person.name si falta', () {
      final previous = LocaleController.active;
      try {
        LocaleController.active = const Locale('en');
        expect(
          notificationMessage(
            AppNotification.received(
              id: 'u1',
              type: NotificationType.socialUpdate,
              receivedAt: notificationNow,
              isRead: false,
              action: NotificationAction.friendRejected,
              friendUsername: 'marc_v',
              text: "marc_v ha rebutjat la teva sol·licitud d'amistat",
            ),
          ),
          '@marc_v declined your friend request.',
        );
        expect(
          notificationMessage(
            AppNotification.received(
              id: 'u1b',
              type: NotificationType.socialUpdate,
              receivedAt: notificationNow,
              isRead: false,
              action: NotificationAction.friendRejected,
              friendUsername: '@marc_v',
              friendName: 'Marc Vidal',
            ),
          ),
          '@marc_v declined your friend request.',
        );
        expect(
          notificationMessage(
            AppNotification.received(
              id: 'u1c',
              type: NotificationType.socialUpdate,
              receivedAt: notificationNow,
              isRead: false,
              action: NotificationAction.friendAccepted,
              friendName: 'Marc Vidal',
            ),
          ),
          'Marc Vidal accepted your friend request.',
        );
        expect(
          notificationMessage(
            AppNotification.friendRequest(
              id: 'u1d',
              receivedAt: notificationNow,
              person: const NotificationPerson(id: 'marc', name: 'Marc Vidal'),
              requestId: 'req-1',
            ),
          ),
          'Marc Vidal sent you a friend request.',
        );
        expect(
          notificationMessage(
            AppNotification.friendRequest(
              id: 'u1e',
              receivedAt: notificationNow,
              person: const NotificationPerson(id: 'marc', name: 'Marc Vidal'),
              requestId: 'req-1',
              friendUsername: 'marc_v',
            ),
          ),
          '@marc_v sent you a friend request.',
        );
        expect(
          notificationMessage(
            AppNotification.received(
              id: 'u2',
              type: NotificationType.reminder,
              receivedAt: notificationNow,
              isRead: false,
              action: NotificationAction.reminder,
              text: 'Text en català sense títol',
            ),
          ),
          'You have a cultural reminder.',
        );
        expect(
          notificationMessage(
            AppNotification.received(
              id: 'u3',
              type: NotificationType.activityCancelled,
              receivedAt: notificationNow,
              isRead: false,
              eventTitle: 'Concert in the Park',
              text: "Concert al parc s'ha cancel·lat.",
            ),
          ),
          '«Concert in the Park» has been cancelled.',
        );
      } finally {
        LocaleController.active = previous;
      }
    });
  });

  test('A broad backend category cannot manufacture a social action or mismatched context', () {
    expect(
      () => AppNotification.received(
        id: '1',
        type: NotificationType.friendRequest,
        receivedAt: notificationNow,
        isRead: false,
      ),
      throwsArgumentError,
    );
    expect(
      () => AppNotification.received(
        id: '1',
        type: NotificationType.reminder,
        receivedAt: notificationNow,
        isRead: false,
        person: notificationPerson,
      ),
      throwsArgumentError,
    );
    expect(
      () => AppNotification.received(
        id: '1',
        type: NotificationType.recommendation,
        receivedAt: notificationNow,
        isRead: false,
        activity: notificationActivity,
        activityId: 'different',
      ),
      throwsArgumentError,
    );
  });
}
