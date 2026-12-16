import 'dart:convert';

import 'package:aprop/app/admin/admin_app.dart';
import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/core/theme/theme_mode_controller.dart';
import 'package:aprop/features/activities/data/http_activity_repository.dart';
import 'package:aprop/features/activities/data/http_enrollment_repository.dart';
import 'package:aprop/features/admin/data/http_admin_access_repository.dart';
import 'package:aprop/features/admin/data/http_admin_events_repository.dart';
import 'package:aprop/features/auth/models/app_user.dart';
import 'package:aprop/features/notifications/data/http_notification_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../features/activities/withdrawn_event_fixture.dart';
import '../features/admin/admin_event_fakes.dart';
import '../features/admin/admin_fakes.dart';
import '../features/auth/fake_auth_repository.dart';
import '../features/notifications/backend_notification_fixture.dart';

void main() {
  for (final creatorView in [false, true]) {
    testWidgets(
      'admin withdrawal reaches ${creatorView ? 'creator with reason' : 'attendee'} in mobile details, agenda and inbox',
      (tester) async {
        tester.view.physicalSize = const Size(1400, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final now = DateTime.now();
        final day = now.add(const Duration(days: 1));
        final viewerId = creatorView ? backendOtherUserId : backendUserId;
        const reason = 'Contingut inadequat';
        const creatorNotice =
            'El teu esdeveniment Activitat comunitària s’ha retirat per moderació. Motiu: Contingut inadequat';
        var withdrawn = false;
        var read = false;
        final writes = <String>[];

        Map<String, Object?> mobileEvent() =>
            withdrawnEvent(state: withdrawn ? 'Withdrawn' : 'Active', day: day);
        Map<String, Object?> moderatedEvent() => {
          ...adminEventJson(
            id: 7,
            status: withdrawn ? 'Withdrawn' : 'Pending',
            state: withdrawn ? 'Withdrawn' : 'Active',
          ),
          'title': 'Activitat comunitària',
          'creator': {
            ...adminPersonJson(id: backendOtherUserId),
            'email': 'creator@example.test',
            'account-state': 'Active',
          },
          'pending-reports': 0,
        };
        Map<String, Object?> notice() => {
          ...backendNotification(1, type: creatorView ? 888 : 5, read: read),
          'user-id': viewerId,
          'text': creatorView
              ? creatorNotice
              : 'Activitat comunitària s’ha retirat.',
        };
        final client = MockClient((request) async {
          final path = request.url.path;
          final isAdmin = path.startsWith('/admin/');
          expect(
            request.headers['Authorization'],
            isAdmin ? 'Bearer moderator-token' : 'Bearer participant-token',
          );
          if (request.method != 'GET') writes.add('${request.method} $path');
          Object body;
          switch ((request.method, path)) {
            case ('GET', '/admin/me'):
              body = moderatorJson();
            case ('GET', '/admin/events/unofficial'):
              body = {
                'events': withdrawn ? [] : [moderatedEvent()],
                'total': withdrawn ? 0 : 1,
                'pending-count': withdrawn ? 0 : 1,
                'page-num': 0,
                'page-size': 20,
              };
            case ('GET', '/admin/events/7'):
              body = {
                ...moderatedEvent(),
                'reports': withdrawn
                    ? [
                        {
                          'id': 81,
                          'type': 'Event',
                          'state': 'Accepted',
                          'reason': reason,
                          'date-created': now.toUtc().toIso8601String(),
                          'ex-officio': true,
                          'reporter': null,
                          'reported-event': {'id': 7},
                          'resolved-by': null,
                          'date-resolved': now.toUtc().toIso8601String(),
                          'resolution': reason,
                        },
                      ]
                    : [],
              };
            case ('POST', '/admin/events/7/withdraw'):
              expect(jsonDecode(request.body), {'reason': reason});
              expect(withdrawn, isFalse);
              withdrawn = true;
              body = {
                'event': moderatedEvent(),
                'report-id': 81,
                'accepted-reports': 0,
                'notified-users': 1,
              };
            case ('GET', '/users/me'):
              body = backendOwnProfile(id: viewerId);
            case ('GET', '/events'):
              body = withdrawn ? [] : [mobileEvent()];
            case ('GET', '/events/7'):
              body = mobileEvent();
            case ('GET', final String value)
                when value == '/users/$viewerId/events':
              body = [mobileEvent()];
            case ('GET', '/notificationtypes'):
              // Administracio is intentionally absent from the configurable type
              // catalogue. No fixed ID or text parsing identifies it in the app.
              body = [
                ...backendNotificationTypes,
                {'id': 5, 'name': 'Cancelacio'},
              ];
            case ('GET', final String value)
                when value == '/notifications/user/$viewerId':
              body = withdrawn ? [notice()] : [];
            case ('GET', '/notifications/1'):
              body = notice();
            case ('POST', '/notifications/1/read'):
              read = true;
              body = {};
            default:
              throw StateError('Unexpected operation ${request.method} $path');
          }
          return http.Response.bytes(
            utf8.encode(jsonEncode(body)),
            200,
            headers: {'content-type': 'application/json'},
          );
        });
        final mobileApi = ApiClient(
          baseUrl: Uri.parse('https://api.example.test'),
          client: client,
          idToken: () async => 'participant-token',
        );
        final adminApi = ApiClient(
          baseUrl: Uri.parse('https://api.example.test'),
          client: client,
        );
        addTearDown(client.close);
        final auth = FakeAuthRepository()
          ..signedInUser = AppUser(
            id: firebaseAccountId,
            serverId: viewerId,
            email: 'participant@example.test',
            firstName: 'Test',
            lastName: 'User',
            emailVerified: true,
            username: 'test_user',
          );
        Future<void> mobile(int instance) async {
          tester.view.physicalSize = const Size(390, 844);
          final activities = HttpActivityRepository(
            apiClient: mobileApi,
            clock: () => now,
          );
          final enrollment = HttpEnrollmentRepository(apiClient: mobileApi);
          addTearDown(enrollment.dispose);
          await tester.pumpWidget(
            APropApp(
              key: ValueKey('mobile-$instance'),
              authRepository: auth,
              activityRepository: activities,
              activityClock: () => now,
              enrollmentRepository: enrollment,
              notificationRepository: HttpNotificationRepository(
                apiClient: mobileApi,
                activityRepository: activities,
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        Future<void> tap(Finder finder) async {
          await tester.ensureVisible(finder);
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        await mobile(1);
        await tester.tap(find.widgetWithText(NavigationDestination, 'Agenda'));
        await tester.pumpAndSettle();
        expect(find.text('Retirat'), findsNothing);
        final adminAuth = FakeAdminAuthRepository()
          ..identity = moderatorIdentity;
        final locale = LocaleController();
        final theme = ThemeModeController();
        addTearDown(adminAuth.changes.close);
        addTearDown(locale.dispose);
        addTearDown(theme.dispose);
        tester.view.physicalSize = const Size(1400, 1000);
        await tester.pumpWidget(
          AdminApp(
            key: const ValueKey('admin'),
            authRepository: adminAuth,
            accessRepository: HttpAdminAccessRepository(
              apiClient: adminApi,
              idToken: () async => 'moderator-token',
            ),
            eventsRepository: HttpAdminEventsRepository(
              apiClient: adminApi,
              idToken: () async => 'moderator-token',
            ),
            localeController: locale,
            themeModeController: theme,
          ),
        );
        await tester.pumpAndSettle();
        await tap(find.byKey(const ValueKey('admin-nav-backlog')));
        await tap(find.byKey(const ValueKey('admin-event-7')));
        await tap(find.byKey(const ValueKey('admin-withdraw')));
        await tester.enterText(
          find.byKey(const ValueKey('admin-withdraw-reason')),
          reason,
        );
        await tap(find.byKey(const ValueKey('admin-withdraw-confirm')));
        expect(withdrawn, isTrue);
        expect(find.text('Retirada per moderació'), findsOneWidget);

        await mobile(2);
        await tester.tap(find.widgetWithText(NavigationDestination, 'Agenda'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Retirat'),
          160,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Retirat'), findsOneWidget);
        expect(find.text('M’hi apunto'), findsNothing);
        expect(find.text('Desapunta’m'), findsNothing);
        await tester.tap(find.widgetWithText(NavigationDestination, 'Avisos'));
        await tester.pumpAndSettle();
        final message = find.text(
          creatorView ? creatorNotice : 'S’ha retirat «Activitat comunitària».',
        );
        expect(message, findsOneWidget);
        expect(find.text('Retirat'), findsOneWidget);
        await tap(message);
        expect(find.widgetWithText(AppBar, 'Activitat'), findsOneWidget);
        expect(find.text('Retirat'), findsOneWidget);
        expect(find.text('Cancel·lada'), findsNothing);
        expect(find.text('M’hi apunto'), findsNothing);
        expect(find.byTooltip('Edita l’activitat'), findsNothing);
        expect(find.byKey(const ValueKey('activity-cancel')), findsNothing);
        expect(writes, [
          'POST /admin/events/7/withdraw',
          'POST /notifications/1/read',
        ]);
        await mobile(3);
        await tester.tap(find.widgetWithText(NavigationDestination, 'Agenda'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Retirat'),
          160,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Retirat'), findsOneWidget);
        expect(find.text('Com va anar?'), findsNothing);
        expect(writes, [
          'POST /admin/events/7/withdraw',
          'POST /notifications/1/read',
        ]);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
