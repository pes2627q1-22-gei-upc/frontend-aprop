import 'dart:async';

import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/activities/data/demo_activity_repository.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/activity_chat/presentation/screens/activity_chat_screen.dart';
import 'package:aprop/features/auth/models/app_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../features/auth/session_auth_fake.dart';
import '../features/activities/backend_event_fixture.dart';
import '../features/activities/fake_activity_repository.dart';
import '../features/activities/fake_enrollment_repository.dart';
import '../features/activity_chat/fake_activity_chat_repository.dart';

void main() {
  Future<SessionAuthFake> pump(WidgetTester tester) async {
    final auth = SessionAuthFake();
    addTearDown(auth.events.close);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      APropApp(
        authRepository: auth,
        activityRepository: DemoActivityRepository(),
      ),
    );
    await tester.pumpAndSettle();
    return auth;
  }

  ApiClient api(
    SessionAuthFake auth,
    Future<http.Response> Function(http.Request) response,
  ) {
    final client = ApiClient(
      baseUrl: Uri.parse('https://api.example.test'),
      idToken: auth.currentIdToken,
      sessionScope: () => auth.sessionScope,
      onAccountDeactivated: auth.reportAccountDeactivated,
      client: MockClient(response),
    );
    addTearDown(client.close);
    return client;
  }

  testWidgets(
    'a real HTTP rejection closes assistant, private navigation and sign-out once',
    (tester) async {
      final auth = await pump(tester);
      await tester.tap(find.widgetWithText(FloatingActionButton, 'Assistent'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('assistant-query-field')),
        'Private unsent draft',
      );
      final client = api(
        auth,
        (_) async => http.Response('{"error":"account deactivated"}', 403),
      );
      await expectLater(
        client.getJson('users/me'),
        throwsA(isA<ApiException>()),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('deactivated-account-screen')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('assistant-query-field')), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      expect(auth.signOutCalls, 1);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('deactivated-account-screen')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('deactivated-return-login')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('deactivated-account-screen')),
        findsNothing,
      );
      expect(find.text('Inicia sessió'), findsWidgets);
    },
  );
  testWidgets(
    'permission and network errors leave active account and navigation intact',
    (tester) async {
      final auth = await pump(tester);
      for (final status in [403, 500]) {
        final client = api(
          auth,
          (_) async => http.Response('{"error":"permission denied"}', status),
        );
        await expectLater(
          client.getJson('users/me'),
          throwsA(isA<ApiException>()),
        );
        await tester.pumpAndSettle();
      }
      final client = api(
        auth,
        (_) async => throw http.ClientException('offline'),
      );
      await expectLater(
        client.getJson('users/me'),
        throwsA(isA<ApiException>()),
      );
      await tester.pumpAndSettle();
      expect(auth.signOutCalls, 0);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(
        find.byKey(const ValueKey('deactivated-account-screen')),
        findsNothing,
      );
    },
  );
  testWidgets('late rejected response cannot close a different account', (
    tester,
  ) async {
    final auth = await pump(tester);
    final response = Completer<http.Response>();
    final client = api(auth, (_) => response.future);
    final op = client.getJson('users/me');
    final rejected = expectLater(op, throwsA(isA<ApiException>()));
    await tester.pump();
    auth.emit(
      const AppUser(
        id: 'firebase-b',
        email: 'other@example.test',
        firstName: 'Other',
        lastName: 'Account',
        emailVerified: true,
        username: 'other',
      ),
    );
    await tester.pumpAndSettle();
    response.complete(http.Response('{"error":"account deactivated"}', 403));
    await rejected;
    await tester.pumpAndSettle();
    expect(auth.signOutCalls, 0);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
  testWidgets(
    'sign-out failure remains blocked with retry instead of returning to private content',
    (tester) async {
      final auth = await pump(tester);
      auth.signOutError = StateError('failed');
      auth.reportAccountDeactivated(auth.scope);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      expect(
        find.byKey(const ValueKey('deactivated-return-login')),
        findsNothing,
      );
      expect(find.text('Tornar a tancar la sessió'), findsOneWidget);
      auth.signOutError = null;
      await tester.tap(find.text('Tornar a tancar la sessió'));
      await tester.pumpAndSettle();
      expect(auth.signOutCalls, 2);
      expect(
        find.byKey(const ValueKey('deactivated-return-login')),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'deactivation closes the real root activity chat and stops polling',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final auth = SessionAuthFake();
      addTearDown(auth.events.close);
      final activity = activityFromJson({
        ...backendEvent(7),
        'start-date': DateTime.now()
            .add(const Duration(days: 1))
            .toUtc()
            .toIso8601String(),
      });
      final activities = FakeActivityRepository()
        ..activities = [activity]
        ..findActivity = (_) async => activity;
      final enrollment = FakeEnrollmentRepository()
        ..emit(sessionUser.serverId!, {'7'});
      addTearDown(enrollment.dispose);
      final chat = FakeActivityChatRepository();
      await tester.pumpWidget(
        APropApp(
          authRepository: auth,
          activityRepository: activities,
          enrollmentRepository: enrollment,
          activityChatRepository: chat,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(NavigationDestination, 'Agenda'));
      await tester.pumpAndSettle();
      final title = find.descendant(
        of: find.byKey(const ValueKey('7')),
        matching: find.text(activity.title),
      );
      await tester.ensureVisible(title);
      await tester.tap(title);
      await tester.pumpAndSettle();
      final open = find.widgetWithText(OutlinedButton, 'Xat de l’activitat');
      await tester.scrollUntilVisible(
        open,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -220));
      await tester.pumpAndSettle();
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.byType(ActivityChatScreen), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Unsent private draft');
      final reads = chat.requestedPages.length;
      final client = api(
        auth,
        (_) async => http.Response('{"error":"account deactivated"}', 403),
      );
      await expectLater(
        client.getJson('users/me'),
        throwsA(isA<ApiException>()),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ActivityChatScreen), findsNothing);
      expect(
        find.byKey(const ValueKey('deactivated-account-screen')),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 20));
      expect(chat.requestedPages, hasLength(reads));
      expect(chat.sent, isEmpty);
      expect(enrollment.unenrolledRequests, isEmpty);
    },
  );
}
