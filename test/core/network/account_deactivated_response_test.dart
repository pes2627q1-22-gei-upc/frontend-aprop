import 'dart:async';

import 'package:aprop/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final stableScope = Object();
  for (final verb in ['get', 'post', 'put', 'patch', 'delete', 'multipart']) {
    test(
      '$verb reports scoped deactivation and still returns its typed HTTP error',
      () async {
        final scope = Object();
        final notices = <Object?>[];
        final api = ApiClient(
          baseUrl: Uri.parse('https://api.example.test'),
          idToken: () async => 'token',
          sessionScope: () => scope,
          onAccountDeactivated: notices.add,
          client: MockClient(
            (_) async => http.Response('{"error":"account deactivated"}', 403),
          ),
        );
        addTearDown(api.close);
        final operation = switch (verb) {
          'get' => api.getJson('users/me'),
          'post' => api.postJson('events/7/signup'),
          'put' => api.putJson('events/7'),
          'patch' => api.patchJson('users/me'),
          'delete' => api.deleteJson('users/me'),
          _ => api.postMultipart(
            'users/me/avatar',
            fieldName: 'image',
            bytes: [1, 2],
            filename: 'test.png',
          ),
        };
        await expectLater(
          operation,
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'status', 403),
          ),
        );
        expect(notices, [scope]);
      },
    );
  }
  for (final pair in [
    (403, '{"error":"forbidden"}'),
    (401, '{"error":"account deactivated"}'),
    (500, '{"error":"account deactivated"}'),
    (403, 'not JSON'),
    (403, '{"message":"account deactivated"}'),
  ]) {
    test('does not infer deactivation from ${pair.$1} ${pair.$2}', () async {
      var calls = 0;
      final api = ApiClient(
        baseUrl: Uri.parse('https://api.example.test'),
        idToken: () async => 'token',
        sessionScope: () => stableScope,
        onAccountDeactivated: (_) => calls++,
        client: MockClient((_) async => http.Response(pair.$2, pair.$1)),
      );
      addTearDown(api.close);
      await expectLater(api.getJson('users/me'), throwsA(isA<ApiException>()));
      expect(calls, 0);
    });
  }
  test('raw responses are observed too', () async {
    var calls = 0;
    final api = ApiClient(
      baseUrl: Uri.parse('https://api.example.test'),
      idToken: () async => 'token',
      sessionScope: () => stableScope,
      onAccountDeactivated: (_) => calls++,
      client: MockClient(
        (_) async => http.Response('{"error":"account deactivated"}', 403),
      ),
    );
    addTearDown(api.close);
    final response = await api.get('users/me');
    expect(response.statusCode, 403);
    expect(calls, 1);
  });
  test(
    'changing session while obtaining token stops an obsolete request',
    () async {
      var scope = Object();
      final token = Completer<String?>();
      var requests = 0;
      var reports = 0;
      final api = ApiClient(
        baseUrl: Uri.parse('https://api.example.test'),
        idToken: () => token.future,
        sessionScope: () => scope,
        onAccountDeactivated: (_) => reports++,
        client: MockClient((_) async {
          requests++;
          return http.Response('{"error":"account deactivated"}', 403);
        }),
      );
      addTearDown(api.close);
      final op = api.getJson('users/me');
      final check = expectLater(
        op,
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
      );
      scope = Object();
      token.complete('old-token');
      await check;
      expect(requests, 0);
      expect(reports, 0);
    },
  );
  test(
    'a captured bearer cannot be reassigned to a new session or client',
    () async {
      var scope = Object();
      var calls = 0;
      final api = ApiClient(
        baseUrl: Uri.parse('https://api.example.test'),
        idToken: () async => 'token-a',
        sessionScope: () => scope,
        client: MockClient((_) async {
          calls++;
          return http.Response('{}', 200);
        }),
      );
      addTearDown(api.close);
      final context = await api.captureContext();
      scope = Object();
      await expectLater(
        api.getJson('users/me', requestContext: context),
        throwsA(isA<ApiException>()),
      );
      await expectLater(
        api.getJson('users/me', headers: context.headers),
        throwsArgumentError,
      );
      final other = ApiClient(baseUrl: Uri.parse('https://other.example.test'));
      addTearDown(other.close);
      await expectLater(
        other.getJson('users/me', requestContext: context),
        throwsArgumentError,
      );
      expect(calls, 0);
    },
  );
  test(
    'anonymous requests cannot report an authenticated account deactivation',
    () async {
      var calls = 0;
      final api = ApiClient(
        baseUrl: Uri.parse('https://api.example.test'),
        onAccountDeactivated: (_) => calls++,
        client: MockClient(
          (_) async => http.Response('{"error":"account deactivated"}', 403),
        ),
      );
      addTearDown(api.close);
      await expectLater(api.getJson('events'), throwsA(isA<ApiException>()));
      expect(calls, 0);
    },
  );
}
