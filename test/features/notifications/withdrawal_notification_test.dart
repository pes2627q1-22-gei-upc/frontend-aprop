import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/notifications/models/app_notification.dart';
import 'package:aprop/features/notifications/presentation/formatters/notification_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../activities/withdrawn_event_fixture.dart';

void main() {
  for (final language in ['ca', 'es', 'en']) {
    test('creator reason survives generic hidden type in $language', () {
      final old = LocaleController.active;
      LocaleController.active = Locale(language);
      addTearDown(() => LocaleController.active = old);
      const original =
          'El teu esdeveniment s’ha retirat per moderació. Motiu: dades enganyoses.';
      final notice = AppNotification.received(
        id: '1',
        type: NotificationType.other,
        receivedAt: DateTime(2026, 12, 7),
        isRead: false,
        activity: activityFromJson(withdrawnEvent()),
        text: original,
      );
      expect(notificationMessage(notice), original);
      expect(notificationMessage(notice.markRead()), original);
      expect(notice.category, isNull);
    });

    test(
      'attendee notice uses translated withdrawal, without inferring state from text in $language',
      () {
        final old = LocaleController.active;
        LocaleController.active = Locale(language);
        addTearDown(() => LocaleController.active = old);
        final withdrawn = activityFromJson(withdrawnEvent());
        final notice = AppNotification.received(
          id: '2',
          type: NotificationType.activityCancelled,
          receivedAt: DateTime(2026, 12, 7),
          isRead: false,
          activity: withdrawn,
          text: 'Activitat s’ha retirat.',
        );
        expect(
          notificationMessage(notice),
          currentL10n.notifMessageWithdrawnFor(withdrawn.title),
        );
        expect(notice.category, NotificationCategory.reminders);
        final unknown = AppNotification.received(
          id: '3',
          type: NotificationType.other,
          receivedAt: DateTime(2026, 12, 7),
          isRead: false,
          activityId: '7',
          text: 'Text original sense context',
        );
        expect(notificationMessage(unknown), 'Text original sense context');
        expect(unknown.activity, isNull);
      },
    );

    test(
      'withdrawn activity takes precedence over structured action in $language',
      () {
        final old = LocaleController.active;
        LocaleController.active = Locale(language);
        addTearDown(() => LocaleController.active = old);
        final withdrawn = activityFromJson(withdrawnEvent());

        final attendeeWithAction = AppNotification.received(
          id: '4',
          type: NotificationType.activityCancelled,
          receivedAt: DateTime(2026, 12, 7),
          isRead: false,
          activity: withdrawn,
          action: NotificationAction.eventCancelled,
          eventTitle: withdrawn.title,
          text: 'Activitat cancel·lada.',
        );
        expect(
          notificationMessage(attendeeWithAction),
          currentL10n.notifMessageWithdrawnFor(withdrawn.title),
        );

        const creatorReason =
            'El teu esdeveniment s’ha retirat per moderació. Motiu: contingut duplicat.';
        final creatorWithAction = AppNotification.received(
          id: '5',
          type: NotificationType.other,
          receivedAt: DateTime(2026, 12, 7),
          isRead: false,
          activity: withdrawn,
          action: NotificationAction.eventCancelled,
          eventTitle: withdrawn.title,
          text: creatorReason,
        );
        expect(notificationMessage(creatorWithAction), creatorReason);
      },
    );
  }
}
