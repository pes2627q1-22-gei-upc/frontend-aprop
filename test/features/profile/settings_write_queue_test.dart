import 'dart:async';
import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/profile/data/http_profile_settings_repository.dart';
import 'package:aprop/features/profile/models/profile_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'backend_profile_fixture.dart';

http.Response _json(Object? value, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(value)),
  status,
  headers: {'content-type': 'application/json'},
);

class _Server {
  final firstStarted = Completer<void>();
  final releaseFirst = Completer<void>();
  final writes = <Map<String, Object?>>[];
  var language = 'ca';
  var showPlans = false;
  var advanceDays = 3;
  var allowed = [17, 29, 919];
  var activeWrites = 0;
  var maxActiveWrites = 0;
  bool failFirst = false;
  Completer<void>? readBackStarted;
  Completer<void>? releaseReadBack;

  Future<http.Response> handle(http.Request request) async {
    if (request.url.path == '/notificationtypes') {
      return _json([
        {'id': 17, 'name': 'Social'},
        {'id': 29, 'name': 'Recordatori'},
      ]);
    }
    if (request.url.path == '/users/me/settings') {
      if (writes.isNotEmpty && readBackStarted != null) {
        readBackStarted!.complete();
        readBackStarted = null;
        await releaseReadBack!.future;
      }
      return _json({
        'id': 42,
        'show-plans': showPlans,
        'language': language,
        'notification-before': '$advanceDays days',
        'allowed-notif-types': allowed,
      });
    }
    if (request.url.path != '/users/me') {
      throw StateError('Unexpected request');
    }
    if (request.method == 'PATCH') {
      final change = jsonDecode(request.body) as Map<String, Object?>;
      writes.add(change);
      activeWrites++;
      if (activeWrites > maxActiveWrites) maxActiveWrites = activeWrites;
      // Like the backend, read and replace the whole settings snapshot.
      final nextLanguage = change['language'] as String? ?? language;
      final nextPrivacy = change['show-plans'] as bool? ?? showPlans;
      final nextAdvance = change['notification-before'] is String
          ? int.parse(
              (change['notification-before'] as String).split(' ').first,
            )
          : advanceDays;
      final nextAllowed =
          (change['allowed-notif-types'] as List?)?.cast<int>() ?? allowed;
      final first = writes.length == 1;
      if (first) {
        firstStarted.complete();
        await releaseFirst.future;
      }
      activeWrites--;
      if (first && failFirst) return _json({'error': 'offline'}, 503);
      language = nextLanguage;
      showPlans = nextPrivacy;
      advanceDays = nextAdvance;
      allowed = nextAllowed;
    }
    return _json({
      ...backendProfile(),
      'language': language,
      'show-plans': showPlans,
    });
  }
}

Future<void> _change(HttpProfileSettingsRepository repo, String kind) async {
  switch (kind) {
    case 'language':
      await repo.updateLanguage(userId: 'user-a', language: 'en');
    case 'privacy':
      await repo.updatePreference(
        userId: 'user-a',
        preference: ProfilePreference.showMyPlans,
        enabled: true,
      );
    case 'notifications':
      await repo.updateNotificationPreference(
        userId: 'user-a',
        preference: ProfilePreference.social,
        enabled: false,
      );
    case 'advance':
      await repo.updateAdvanceDays(userId: 'user-a', days: 7);
  }
}

void main() {
  for (final firstKind in ['language', 'privacy', 'notifications', 'advance']) {
    for (final secondKind in [
      'language',
      'privacy',
      'notifications',
      'advance',
    ]) {
      if (firstKind == secondKind) continue;
      test('$firstKind then $secondKind preserve both settings', () async {
        final server = _Server();
        final client = ApiClient(
          idToken: () async => 'test-token',
          client: MockClient(server.handle),
        );
        addTearDown(client.close);
        final repo = HttpProfileSettingsRepository(apiClient: client);
        final first = _change(repo, firstKind);
        await server.firstStarted.future;
        final second = _change(repo, secondKind);
        await Future<void>.delayed(Duration.zero);
        expect(server.writes, hasLength(1));
        server.releaseFirst.complete();
        await Future.wait([first, second]);

        final kinds = {firstKind, secondKind};
        expect(server.language, kinds.contains('language') ? 'en' : 'ca');
        expect(server.showPlans, kinds.contains('privacy'));
        expect(server.advanceDays, kinds.contains('advance') ? 7 : 3);
        expect(
          server.allowed,
          kinds.contains('notifications') ? [29, 919] : [17, 29, 919],
        );
        expect(server.maxActiveWrites, 1);
        expect(server.writes, hasLength(2));
      });
    }
  }

  test('A failed language write releases the queued privacy change', () async {
    final server = _Server()..failFirst = true;
    final client = ApiClient(
      idToken: () async => 'test-token',
      client: MockClient(server.handle),
    );
    addTearDown(client.close);
    final repo = HttpProfileSettingsRepository(apiClient: client);
    final first = expectLater(
      _change(repo, 'language'),
      throwsA(isA<ApiException>()),
    );
    await server.firstStarted.future;
    final second = _change(repo, 'privacy');
    server.releaseFirst.complete();
    await Future.wait([first, second]);
    expect(server.showPlans, isTrue);
    expect(server.language, 'ca');
    expect(server.maxActiveWrites, 1);
  });

  test(
    'Notification confirmation finishes before the next PATCH starts',
    () async {
      final server = _Server();
      server.releaseFirst.complete();
      final reading = Completer<void>();
      final release = Completer<void>();
      server
        ..readBackStarted = reading
        ..releaseReadBack = release;
      final client = ApiClient(
        idToken: () async => 'test-token',
        client: MockClient(server.handle),
      );
      addTearDown(client.close);
      final repo = HttpProfileSettingsRepository(apiClient: client);
      final notifications = _change(repo, 'notifications');
      await reading.future;
      final language = _change(repo, 'language');
      await Future<void>.delayed(Duration.zero);
      expect(server.writes, hasLength(1));
      release.complete();
      await Future.wait([notifications, language]);
      expect(server.language, 'en');
      expect(server.allowed, [29, 919]);
    },
  );

  test(
    'An invalid queued identity cannot release a still-running earlier turn',
    () async {
      final server = _Server();
      final client = ApiClient(
        idToken: () async => 'test-token',
        client: MockClient(server.handle),
      );
      addTearDown(client.close);
      final repo = HttpProfileSettingsRepository(apiClient: client);
      final first = _change(repo, 'language');
      await server.firstStarted.future;
      final invalid = expectLater(
        repo.updateLanguage(userId: 'other-user', language: 'es'),
        throwsA(isA<ApiException>()),
      );
      final third = _change(repo, 'privacy');
      await Future<void>.delayed(Duration.zero);
      expect(server.writes, hasLength(1));
      server.releaseFirst.complete();
      await Future.wait([first, invalid, third]);
      expect(server.writes, hasLength(2));
      expect(server.maxActiveWrites, 1);
      expect(server.language, 'en');
      expect(server.showPlans, isTrue);
    },
  );

  test(
    'Queued work never moves to a new session, even for the same account',
    () async {
      final server = _Server();
      Object scope = Object();
      final client = ApiClient(
        idToken: () async => 'test-token',
        sessionScope: () => scope,
        client: MockClient(server.handle),
      );
      addTearDown(client.close);
      final repo = HttpProfileSettingsRepository(apiClient: client);
      final first = expectLater(
        _change(repo, 'language'),
        throwsA(isA<ApiException>()),
      );
      await server.firstStarted.future;
      final second = expectLater(
        _change(repo, 'privacy'),
        throwsA(isA<ApiException>()),
      );
      await Future<void>.delayed(Duration.zero);
      scope = Object();
      server.releaseFirst.complete();
      await Future.wait([first, second]);
      expect(server.writes, hasLength(1));
      expect(server.showPlans, isFalse);

      await _change(repo, 'privacy');
      expect(server.showPlans, isTrue);
      expect(server.writes, hasLength(2));
    },
  );
}
