import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/activity_chat/presentation/screens/activity_chat_screen.dart';
import 'package:aprop/features/auth/models/app_user.dart';
import 'package:aprop/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/activities/fake_activity_repository.dart';
import '../features/activities/fake_enrollment_repository.dart';
import '../features/activities/withdrawn_event_fixture.dart';
import '../features/activity_chat/fake_activity_chat_repository.dart';
import '../features/auth/fake_auth_repository.dart';
import '../features/notifications/fake_notification_repository.dart';

void main() {
  testWidgets(
    'a withdrawal received while chat is open disposes input and polling without removing enrollment',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final activity = activityFromJson(
        withdrawnEvent(
          state: 'Active',
          day: DateTime.now().add(const Duration(days: 1)),
        ),
      );
      final activities = FakeActivityRepository()
        ..activities = [activity]
        ..findActivity = (_) async => activity;
      final enrollment = FakeEnrollmentRepository()..emit('viewer', {'7'});
      addTearDown(enrollment.dispose);
      final chat = FakeActivityChatRepository();
      final auth = FakeAuthRepository()
        ..signedInUser = const AppUser(
          id: 'viewer',
          email: 'viewer@example.test',
          firstName: 'Test',
          lastName: 'User',
          emailVerified: true,
          username: 'viewer',
        );
      await tester.pumpWidget(
        APropApp(
          authRepository: auth,
          activityRepository: activities,
          enrollmentRepository: enrollment,
          notificationRepository: FakeNotificationRepository(),
          activityChatRepository: chat,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(NavigationDestination, 'Avisos'));
      await tester.pumpAndSettle();
      final inbox = tester.widget<NotificationsScreen>(
        find.byType(NotificationsScreen),
      );
      await tester.tap(find.widgetWithText(NavigationDestination, 'Agenda'));
      await tester.pumpAndSettle();
      final title = find.descendant(
        of: find.byKey(const ValueKey('7')),
        matching: find.text(activity.title),
      );
      await tester.ensureVisible(title);
      await tester.tap(title);
      await tester.pumpAndSettle();
      final openChat = find.widgetWithText(OutlinedButton, currentL10n.actChat);
      await tester.scrollUntilVisible(
        openChat,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -220));
      await tester.pumpAndSettle();
      expect(tester.widget<OutlinedButton>(openChat).onPressed, isNotNull);
      await tester.tap(openChat);
      await tester.pumpAndSettle();
      expect(find.byType(ActivityChatScreen), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        'Missatge encara no enviat',
      );
      final reads = chat.requestedPages.length;
      // Same public callback used when a refreshed inbox confirms Withdrawn.
      inbox.onActivitiesWithdrawn!({'7'});
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('withdrawn-activity-chat')),
        findsOneWidget,
      );
      expect(find.text(currentL10n.activityWithdrawnChat), findsOneWidget);
      expect(find.byType(ActivityChatScreen), findsNothing);
      expect(find.byType(TextField), findsNothing);
      await tester.pump(const Duration(seconds: 20));
      expect(chat.requestedPages, hasLength(reads));
      expect(chat.sent, isEmpty);
      expect(enrollment.unenrolledRequests, isEmpty);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Retirat'), findsOneWidget);
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, currentL10n.actChat),
            )
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
