import 'dart:convert';

import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/activities/data/http_activity_repository.dart';
import 'package:aprop/features/activities/data/http_enrollment_repository.dart';
import 'package:aprop/features/auth/models/app_user.dart';
import 'package:aprop/features/notifications/data/http_notification_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../features/activities/withdrawn_event_fixture.dart';
import '../features/auth/fake_auth_repository.dart';
import '../features/notifications/backend_notification_fixture.dart';

void main() {
  for (final noticeType in [19, 5]) {
    testWidgets(
      '#323 withdrawn state survives details, Agenda, notices and reopening (type $noticeType)',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final now = DateTime.now();
        final event = withdrawnEvent(day: now.add(const Duration(days: 1)));
        final requests = <String>[];
        var read = false;
        final auth = FakeAuthRepository()
          ..signedInUser = const AppUser(
            id: firebaseAccountId,
            serverId: backendUserId,
            email: 'test@example.test',
            firstName: 'Test',
            lastName: 'User',
            emailVerified: true,
            username: 'test_user',
          );
        final api = ApiClient(
          baseUrl: Uri.parse('https://api.example.test/'),
          idToken: () async => 'test-token',
          client: MockClient((request) async {
            expect(request.headers['Authorization'], 'Bearer test-token');
            final path = request.url.path;
            requests.add('${request.method} $path');
            final notice = {
              ...backendNotification(1, type: noticeType, read: read),
              'notification-date': now
                  .subtract(const Duration(minutes: 5))
                  .toIso8601String(),
            };
            Object body;
            switch ((request.method, path)) {
              case ('GET', '/users/me'):
                body = backendOwnProfile();
              case ('GET', '/events'):
                body = []; // The server excludes non-active events.
              case ('GET', '/events/7'):
                body = event;
              case ('GET', '/users/$backendUserId/events'):
                body = [event];
              case ('GET', '/notificationtypes'):
                body = [
                  ...backendNotificationTypes,
                  {'id': 5, 'name': 'Cancelacio'},
                ];
              case ('GET', '/notifications/user/$backendUserId'):
                body = [notice];
              case ('GET', '/notifications/1'):
                body = notice;
              case ('POST', '/notifications/1/read'):
                read = true;
                body = {};
              default:
                throw StateError(
                  'Unexpected operation ${request.method} $path',
                );
            }
            return http.Response.bytes(
              utf8.encode(jsonEncode(body)),
              200,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        addTearDown(api.close);
        Future<void> pumpApp(int instance) async {
          final activities = HttpActivityRepository(
            apiClient: api,
            clock: () => now,
          );
          final enrollments = HttpEnrollmentRepository(apiClient: api);
          addTearDown(enrollments.dispose);
          await tester.pumpWidget(
            APropApp(
              key: ValueKey(instance),
              authRepository: auth,
              activityRepository: activities,
              activityClock: () => now,
              enrollmentRepository: enrollments,
              notificationRepository: HttpNotificationRepository(
                apiClient: api,
                activityRepository: activities,
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        Future<void> openAgenda() async {
          await tester.tap(
            find.widgetWithText(NavigationDestination, 'Agenda'),
          );
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.text('Retirat'),
            150,
            scrollable: find.byType(Scrollable).first,
          );
        }

        await pumpApp(1);
        await openAgenda();
        final card = find.byKey(const ValueKey('7'));
        expect(
          find.descendant(of: card, matching: find.text('Retirat')),
          findsOneWidget,
        );
        expect(find.text('M’hi apunto'), findsNothing);
        expect(find.text('Desapunta’m'), findsNothing);
        final before = tester.getTopLeft(card).dy;
        await tester.tap(
          find.descendant(
            of: card,
            matching: find.text('Activitat comunitària'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.widgetWithText(AppBar, 'Activitat'), findsOneWidget);
        expect(find.text('Retirat'), findsOneWidget);
        expect(find.text('Cancel·lada'), findsNothing);
        expect(find.text('M’hi apunto'), findsNothing);
        await tester.tap(find.byTooltip('Tornar enrere'));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(card).dy, closeTo(before, 1));

        await tester.tap(find.widgetWithText(NavigationDestination, 'Avisos'));
        await tester.pumpAndSettle();
        final filter = find.byKey(
          const ValueKey('notification-filter-reminders'),
        );
        await tester.ensureVisible(filter);
        await tester.tap(filter);
        await tester.pumpAndSettle();
        final message = find.text('S’ha retirat «Activitat comunitària».');
        expect(message, findsOneWidget);
        expect(find.text('Retirat'), findsOneWidget);
        await tester.tap(message);
        await tester.pumpAndSettle();
        expect(find.widgetWithText(AppBar, 'Activitat'), findsOneWidget);
        expect(find.text('Retirat'), findsOneWidget);
        expect(find.text('Cancel·lada'), findsNothing);
        expect(requests.where((r) => !r.startsWith('GET ')), [
          'POST /notifications/1/read',
        ]);

        // New UI and repository instances must still read Withdrawn from JSON,
        // rather than rely on an in-memory moderation/cancellation flag.
        await pumpApp(2);
        await openAgenda();
        expect(find.text('Retirat'), findsOneWidget);
        expect(find.text('Com va anar?'), findsNothing);
        expect(requests.where((r) => !r.startsWith('GET ')), [
          'POST /notifications/1/read',
        ]);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
