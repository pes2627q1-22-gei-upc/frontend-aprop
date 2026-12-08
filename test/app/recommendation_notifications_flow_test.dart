import 'dart:convert';

import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/activities/data/http_activity_repository.dart';
import 'package:aprop/features/activities/data/http_enrollment_repository.dart';
import 'package:aprop/features/auth/models/app_user.dart';
import 'package:aprop/features/notifications/data/http_notification_repository.dart';
import 'package:aprop/features/notifications/presentation/widgets/notification_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../features/activities/backend_event_fixture.dart';
import '../features/auth/fake_auth_repository.dart';
import '../features/notifications/backend_notification_fixture.dart';

/// Only received recommendations are supplied; the client never creates them.
class _RecommendationBackend {
  _RecommendationBackend({this.enrolled = false});

  final requests = <String>[];
  bool enrolled;
  bool read = false;
  bool failRead = false;
  bool missingActivity = false;
  int contextFailures = 0;
  final now = DateTime.now();

  Map<String, Object?> get event {
    final tomorrow = now.add(const Duration(days: 1));
    final day = DateTime.utc(
      tomorrow.year,
      tomorrow.month,
      tomorrow.day,
    ).toIso8601String();
    return {
      ...backendEvent(7),
      'start-date': day,
      'end-date': day,
      'schedule': '19.00 h',
    };
  }

  Map<String, Object?> notice(int id, {int type = 83}) => {
    ...backendNotification(id, type: type, read: id == 1 && read),
    'notification-date': now.subtract(Duration(minutes: id)).toIso8601String(),
  };
  List<String> get writes =>
      requests.where((r) => !r.startsWith('GET ')).toList();

  Future<http.Response> respond(http.Request request) async {
    expect(request.headers['Authorization'], 'Bearer test-token');
    final path = request.url.path;
    requests.add('${request.method} $path');
    var status = 200;
    Object body;
    switch ((request.method, path)) {
      case ('GET', '/users/me'):
        body = backendOwnProfile();
      case ('GET', '/notificationtypes'):
        body = backendNotificationTypes;
      case ('GET', '/notifications/user/$backendUserId'):
        body = [notice(1), notice(2, type: 19)];
      case ('GET', '/notifications/1'):
        body = notice(1);
      case ('POST', '/notifications/1/read'):
        if (failRead) {
          status = 503;
          body = {'error': 'offline'};
        } else {
          read = true;
          body = {'message': 'read'};
        }
      case ('GET', '/events/7'):
        if (missingActivity || contextFailures > 0) {
          status = missingActivity ? 404 : 503;
          if (contextFailures > 0) contextFailures--;
          body = {'error': 'unavailable'};
        } else {
          body = event;
        }
      case ('GET', '/events'):
        body = [event];
      case ('GET', '/users/$backendUserId/events'):
        body = enrolled ? [event] : [];
      case ('GET', '/events/7/signup'):
        body = {'is-enrolled': enrolled, 'enrolled-count': enrolled ? 1 : 0};
      case ('POST', '/events/7/signup'):
        enrolled = true;
        body = {};
      default:
        throw StateError(
          'Unexpected endpoint or mutation: ${request.method} $path',
        );
    }
    return http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json'},
    );
  }
}

void main() {
  late _RecommendationBackend backend;
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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
      client: MockClient(backend.respond),
    );
    addTearDown(api.close);
    final activities = HttpActivityRepository(
      apiClient: api,
      clock: () => backend.now,
    );
    final enrollments = HttpEnrollmentRepository(apiClient: api);
    addTearDown(enrollments.dispose);
    await tester.pumpWidget(
      APropApp(
        authRepository: auth,
        activityRepository: activities,
        enrollmentRepository: enrollments,
        activityClock: () => backend.now,
        notificationRepository: HttpNotificationRepository(
          apiClient: api,
          activityRepository: activities,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Avisos'));
    await tester.pumpAndSettle();
    final filter = find.byKey(
      const ValueKey('notification-filter-recommendations'),
    );
    await tester.ensureVisible(filter);
    await tester.tap(filter);
    await tester.pumpAndSettle();
  }

  Finder getRecommendation() => find.byKey(const ValueKey('notification-1'));
  Future<void> openRecommendation(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: getRecommendation(),
        matching: find.textContaining('Activitat 7'),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectRecommendationFilter(WidgetTester tester) {
    expect(
      tester
          .widget<ChoiceChip>(
            find.byKey(const ValueKey('notification-filter-recommendations')),
          )
          .selected,
      isTrue,
    );
    expect(find.byType(NotificationCard), findsOneWidget);
    expect(find.byKey(const ValueKey('notification-2')), findsNothing);
  }

  for (final alreadyEnrolled in [false, true]) {
    testWidgets(
      '#130 opening a recommendation preserves enrollment=$alreadyEnrolled',
      (tester) async {
        backend = _RecommendationBackend(enrolled: alreadyEnrolled);
        await pumpApp(tester);
        expectRecommendationFilter(tester);
        expect(backend.writes, isEmpty);
        await openRecommendation(tester);
        expect(find.widgetWithText(AppBar, 'Activitat'), findsOneWidget);
        expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          3,
        );
        expect(backend.read, isTrue);
        expect(backend.enrolled, alreadyEnrolled);
        expect(backend.writes, ['POST /notifications/1/read']);
        expect(
          find.text(alreadyEnrolled ? 'Apuntat' : 'M’hi apunto'),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip('Tornar enrere'));
        await tester.pumpAndSettle();
        expectRecommendationFilter(tester);
        expect(
          find.byKey(const ValueKey('notification-unread-1')),
          findsNothing,
        );
        await openRecommendation(tester);
        expect(backend.writes, ['POST /notifications/1/read']);
        if (!alreadyEnrolled) {
          // Joining is possible, but only through this explicit detail action.
          await tester.tap(find.text('M’hi apunto'));
          await tester.pumpAndSettle();
          expect(backend.writes, [
            'POST /notifications/1/read',
            'POST /events/7/signup',
          ]);
          expect(backend.enrolled, isTrue);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    '#130 missing recommended activity is readable without a dead destination',
    (tester) async {
      backend = _RecommendationBackend()..missingActivity = true;
      await pumpApp(tester);
      expect(find.text('L’activitat ja no està disponible.'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
      await tester.tap(find.text('Tens una recomanació cultural.'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Avisos'), findsOneWidget);
      expectRecommendationFilter(tester);
      expect(backend.writes, ['POST /notifications/1/read']);
      expect(backend.enrolled, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '#130 temporary context error retries at details without enrollment',
    (tester) async {
      backend = _RecommendationBackend()..contextFailures = 1;
      await pumpApp(tester);
      expect(find.text('Tens una recomanació cultural.'), findsOneWidget);
      await tester.tap(find.text('Tens una recomanació cultural.'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Activitat'), findsOneWidget);
      expect(find.text('Activitat 7'), findsOneWidget);
      expect(backend.writes, ['POST /notifications/1/read']);
      expect(backend.enrolled, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '#130 failed read blocks navigation; retry never creates enrollment',
    (tester) async {
      backend = _RecommendationBackend()..failRead = true;
      await pumpApp(tester);
      await openRecommendation(tester);
      expect(find.widgetWithText(AppBar, 'Avisos'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('notification-unread-1')),
        findsOneWidget,
      );
      expect(backend.read, isFalse);
      expect(backend.enrolled, isFalse);
      backend.failRead = false;
      await openRecommendation(tester);
      expect(find.widgetWithText(AppBar, 'Activitat'), findsOneWidget);
      expect(backend.writes, [
        'POST /notifications/1/read',
        'POST /notifications/1/read',
      ]);
      expect(backend.enrolled, isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}
