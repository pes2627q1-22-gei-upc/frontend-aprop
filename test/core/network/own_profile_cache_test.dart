import 'dart:async';
import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const profile = {
    'id': 'user-1',
    'firebase-uid': 'firebase-1',
    'name': 'Laia',
  };

  ApiClient client(
    MockClientHandler handler, {
    DateTime Function()? clock,
    Object? Function()? sessionScope,
    Future<String?> Function()? idToken,
  }) {
    return ApiClient(
      baseUrl: Uri.parse('https://api.test/'),
      idToken: idToken ?? () async => 'token',
      clock: clock,
      sessionScope: sessionScope,
      client: MockClient(handler),
    );
  }

  http.Response jsonBody(Object? body, {int status = 200}) {
    return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
  }

  test('Concurrent reads share one GET and reuse the snapshot', () async {
    final gate = Completer<void>();
    var gets = 0;
    final api = client((request) async {
      expect(request.url.path, '/users/me');
      gets++;
      await gate.future;
      return jsonBody(profile);
    });
    final context = await api.captureContext();

    final first = api.getOwnProfile(requestContext: context);
    final second = api.getOwnProfile(requestContext: context);
    await Future<void>.delayed(Duration.zero);
    expect(gets, 1);
    gate.complete();

    final firstProfile = await first;
    final secondProfile = await second;
    expect(firstProfile, isA<Map<String, Object?>>());
    expect(secondProfile, same(firstProfile));
    expect(
      await api.getOwnProfile(requestContext: context),
      same(firstProfile),
    );
    expect(gets, 1);
  });

  test('The snapshot expires and a profile write drops it', () async {
    var now = DateTime(2026, 12, 12);
    final paths = <String>[];
    final api = client((request) async {
      paths.add('${request.method} ${request.url.path}');
      return jsonBody(profile);
    }, clock: () => now);
    final context = await api.captureContext();

    await api.getOwnProfile(requestContext: context);
    await api.postJson(
      'events/1/signup',
      requestContext: context,
      body: const {},
    );
    await api.getOwnProfile(requestContext: context);
    now = now.add(const Duration(seconds: 31));
    await api.getOwnProfile(requestContext: context);
    await api.patchJson(
      'users/me',
      requestContext: context,
      body: const {'language': 'ca'},
    );
    await api.getOwnProfile(requestContext: context);

    expect(paths, [
      'GET /users/me',
      'POST /events/1/signup',
      'GET /users/me',
      'PATCH /users/me',
      'GET /users/me',
    ]);
  });

  test('A slower response cannot replace a newer profile', () async {
    final gates = <Completer<void>>[];
    var calls = 0;
    final api = client((request) async {
      final index = calls++;
      final gate = Completer<void>();
      gates.add(gate);
      await gate.future;
      return jsonBody({'id': 'user-$index'});
    });
    final context = await api.captureContext();

    final first = api.getOwnProfile(requestContext: context);
    await Future<void>.delayed(Duration.zero);
    final second = api.getOwnProfile(
      requestContext: context,
      forceRefresh: true,
    );
    await Future<void>.delayed(Duration.zero);
    expect(calls, 2);

    gates[1].complete();
    final fresh = await second;
    gates[0].complete();
    await first;

    expect(await api.getOwnProfile(requestContext: context), fresh);
    expect((fresh as Map)['id'], 'user-1');
    expect(calls, 2);
  });

  test('A new session does not reuse the previous profile', () async {
    var gets = 0;
    var scope = Object();
    final api = client((request) async {
      gets++;
      return jsonBody(profile);
    }, sessionScope: () => scope);

    final firstContext = await api.captureContext();
    await api.getOwnProfile(requestContext: firstContext);
    scope = Object();
    final secondContext = await api.captureContext();
    await api.getOwnProfile(requestContext: secondContext);

    expect(gets, 2);
  });
}
