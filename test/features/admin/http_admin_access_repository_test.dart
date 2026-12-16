import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/admin/data/http_admin_access_repository.dart';
import 'package:aprop/features/admin/models/admin_failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'admin_fakes.dart';

void main() {
  HttpAdminAccessRepository repository(
    Future<http.Response> Function(http.Request) handler, {
    String? token = 'firebase-test-token',
  }) {
    final api = ApiClient(
      baseUrl: Uri.parse('https://api.example.test/api'),
      client: MockClient(handler),
    );
    addTearDown(api.close);
    return HttpAdminAccessRepository(
      apiClient: api,
      idToken: () async => token,
    );
  }

  test(
    'uses the real GET /admin/me contract with a bearer and no user-id header',
    () async {
      final repo = repository((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), 'https://api.example.test/api/admin/me');
        expect(request.headers['Authorization'], 'Bearer firebase-test-token');
        expect(request.headers.containsKey('X-User-ID'), isFalse);
        expect(request.body, isEmpty);
        return http.Response(jsonEncode(moderatorJson()), 200);
      });
      final received = await repo.verifyAccess();
      expect(received.id, moderator.id);
      expect(received.displayName, moderator.name);
      expect(received.username, moderator.username);
    },
  );

  test('no token means no request or authorization', () async {
    var calls = 0;
    final repo = repository((_) async {
      calls++;
      return http.Response('{}', 200);
    }, token: null);
    await expectLater(
      repo.verifyAccess(),
      throwsA(AdminFailure.sessionExpired),
    );
    expect(calls, 0);
  });

  for (final (status, failure) in [
    (401, AdminFailure.sessionExpired),
    (403, AdminFailure.forbidden),
    (404, AdminFailure.unavailable),
    (503, AdminFailure.unavailable),
    (500, AdminFailure.unexpected),
  ]) {
    test('HTTP $status cannot grant access', () async {
      final repo = repository(
        (_) async =>
            http.Response('{"error":"private server details"}', status),
      );
      await expectLater(repo.verifyAccess(), throwsA(failure));
    });
  }

  for (final state in ['Deactivated', 'Deleted', '', 'active']) {
    test('a 200 with account-state=$state still denies access', () async {
      final json = moderatorJson()..['account-state'] = state;
      final repo = repository(
        (_) async => http.Response(jsonEncode(json), 200),
      );
      await expectLater(repo.verifyAccess(), throwsA(AdminFailure.forbidden));
    });
  }

  for (final flag in [false, null, 'true', 1]) {
    test('is-admin=$flag is never authorization', () async {
      final json = moderatorJson()..['is-admin'] = flag;
      final repo = repository(
        (_) async => http.Response(jsonEncode(json), 200),
      );
      await expectLater(
        repo.verifyAccess(),
        throwsA(
          flag == false ? AdminFailure.forbidden : AdminFailure.invalidResponse,
        ),
      );
    });
  }

  for (final body in ['[]', '{}', 'null', 'not json', '']) {
    test('malformed/incomplete response $body fails closed', () async {
      final repo = repository((_) async => http.Response(body, 200));
      await expectLater(
        repo.verifyAccess(),
        throwsA(AdminFailure.invalidResponse),
      );
    });
  }

  for (final (key, value) in [
    ('id', 'firebase-id'),
    ('id', '00000000-0000-0000-0000-000000000000'),
    ('username', ''),
    ('name', 9),
    ('email', null),
  ]) {
    test('invalid $key=$value cannot open the panel', () async {
      final json = moderatorJson()..[key] = value;
      final repo = repository(
        (_) async => http.Response(jsonEncode(json), 200),
      );
      await expectLater(
        repo.verifyAccess(),
        throwsA(AdminFailure.invalidResponse),
      );
    });
  }

  test('transport failures map to a safe network error', () async {
    final repo = repository(
      (_) async => throw http.ClientException('sensitive URL'),
    );
    await expectLater(repo.verifyAccess(), throwsA(AdminFailure.network));
  });
}
