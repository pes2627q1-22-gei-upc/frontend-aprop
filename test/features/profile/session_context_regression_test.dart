import 'dart:async';
import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/activities/data/http_discovery_repository.dart';
import 'package:aprop/features/notifications/data/http_notification_repository.dart';
import 'package:aprop/features/profile/data/http_profile_repository.dart';
import 'package:aprop/features/profile/data/http_profile_settings_repository.dart';
import 'package:aprop/features/profile/data/profile_api.dart';
import 'package:aprop/features/profile/models/profile_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../activities/fake_activity_repository.dart';
import '../auth/session_auth_fake.dart';

Map<String, Object?> ownProfile() => {
  'id': sessionUser.serverId!,
  'firebase-uid': sessionUser.id,
  'username': 'prova',
  'email': 'account@example.test',
  'name': 'Compte Prova',
};
void main() {
  for (final operation in [
    'profile-completed',
    'profile-created',
    'notifications',
    'discovery',
    'settings-write',
  ]) {
    test(
      '$operation cannot continue under another login while resolving its owner',
      () async {
        final auth = SessionAuthFake();
        addTearDown(auth.events.close);
        final first = Completer<http.Response>();
        final seen = Completer<void>();
        final paths = <String>[];
        final api = ApiClient(
          baseUrl: Uri.parse('https://api.example.test'),
          idToken: auth.currentIdToken,
          sessionScope: () => auth.sessionScope,
          onAccountDeactivated: auth.reportAccountDeactivated,
          client: MockClient((request) async {
            paths.add(request.url.path);
            if (paths.length == 1) {
              seen.complete();
              return first.future;
            }
            return http.Response('{"error":"account deactivated"}', 403);
          }),
        );
        addTearDown(api.close);
        final future = switch (operation) {
          'profile-completed' => HttpProfileRepository(
            apiClient: api,
          ).getCompletedPlans(sessionUser),
          'profile-created' => HttpProfileRepository(
            apiClient: api,
          ).getCreatedActivities(sessionUser),
          'notifications' => HttpNotificationRepository(
            apiClient: api,
            activityRepository: FakeActivityRepository(),
          ).getNotifications(sessionUser.id),
          'discovery' => HttpDiscoveryRepository(
            apiClient: api,
          ).getFeed(userId: sessionUser.id),
          _ =>
            HttpProfileSettingsRepository(apiClient: api)
                .updateNotificationPreference(
                  userId: sessionUser.id,
                  preference: ProfilePreference.reminders,
                  enabled: false,
                ),
        };
        final rejected = expectLater(
          future,
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'status', 401),
          ),
        );
        await seen.future;
        auth.emit(null);
        auth.emit(sessionUser);
        final newScope = auth.scope;
        first.complete(http.Response(jsonEncode(ownProfile()), 200));
        await rejected;
        expect(paths, ['/users/me']);
        expect(auth.signOutCalls, 0);
        expect(identical(auth.scope, newScope), true);
      },
    );
  }
  test(
    'returned owner context keeps its bearer bound across the operation',
    () async {
      var scope = Object();
      var token = 'token-a';
      final sent = <String>[];
      var notices = 0;
      final api = ApiClient(
        baseUrl: Uri.parse('https://api.example.test'),
        idToken: () async => token,
        sessionScope: () => scope,
        onAccountDeactivated: (_) => notices++,
        client: MockClient((request) async {
          sent.add(request.url.path);
          expect(request.headers['Authorization'], 'Bearer token-a');
          return http.Response(jsonEncode(ownProfile()), 200);
        }),
      );
      addTearDown(api.close);
      final owner = await ProfileApi(api).own(sessionUser.id);
      scope = Object();
      token = 'token-b';
      await expectLater(
        api.getJson(
          'users/me/created-events',
          requestContext: owner.requestContext,
        ),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
      );
      expect(sent, ['/users/me']);
      expect(notices, 0);
    },
  );
  test('token refresh within the same login does not relabel or refetch the operation bearer', () async {
    final scope = Object();
    var token = 'token-a';
    var tokenReads = 0;
    final bearers = <String?>[];
    final api = ApiClient(
      baseUrl: Uri.parse('https://api.example.test'),
      idToken: () async {
        tokenReads++;
        return token;
      },
      sessionScope: () => scope,
      client: MockClient((r) async {
        bearers.add(r.headers['Authorization']);
        return http.Response('{}', 200);
      }),
    );
    addTearDown(api.close);
    final context = await api.captureContext();
    token = 'refreshed-token';
    await api.getJson('users/me', requestContext: context);
    await api.postJson('events/7/signup', requestContext: context);
    expect(tokenReads, 1);
    expect(bearers, ['Bearer token-a', 'Bearer token-a']);
  });
}
