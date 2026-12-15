import 'dart:async';
import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/profile/data/demo_profile_settings_repository.dart';
import 'package:aprop/features/profile/data/http_profile_settings_repository.dart';
import 'package:aprop/features/profile/data/notification_preferences_payload.dart';
import 'package:aprop/features/profile/models/notification_preferences.dart';
import 'package:aprop/features/profile/models/profile_settings.dart';
import 'package:aprop/features/profile/presentation/view_models/profile_settings_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'backend_profile_fixture.dart';
import 'fake_profile_repositories.dart';

const _catalogue = [
  {'id': 17, 'name': 'Social'},
  {'id': 29, 'name': 'Recordatori'},
];

http.Response _json(Object? value) => http.Response.bytes(
  utf8.encode(jsonEncode(value)),
  200,
  headers: {'content-type': 'application/json'},
);

Map<String, Object?> _settings(Object? before) => {
  'id': 42,
  'show-plans': true,
  'language': 'ca',
  'notification-before': before,
  'allowed-notif-types': [17, 29],
};

ApiClient _client(Future<http.Response> Function(http.Request) handler) =>
    ApiClient(idToken: () async => 'token', client: MockClient(handler));

void main() {
  group('parseAdvanceDays', () {
    test('accepts the documented and the real server formats', () {
      expect(parseAdvanceDays('3 days'), 3);
      expect(parseAdvanceDays('1 day'), 1);
      expect(parseAdvanceDays('0 mons 3 days 0 usecs'), 3);
      expect(parseAdvanceDays('0 mons 2 days 86400000000 usecs'), 3);
    });

    test('returns null instead of inventing a number', () {
      expect(parseAdvanceDays(null), isNull);
      expect(parseAdvanceDays(3), isNull);
      expect(parseAdvanceDays('soon'), isNull);
      expect(parseAdvanceDays('1 mons 0 days 0 usecs'), isNull);
      expect(parseAdvanceDays('0 mons 0 days 3600000000 usecs'), isNull);
    });
  });

  group('HttpProfileSettingsRepository', () {
    test('reads the days from the settings', () async {
      final client = _client(
        (request) async => _json(switch (request.url.path) {
          '/users/me' => backendProfile(),
          '/notificationtypes' => _catalogue,
          _ => _settings('0 mons 3 days 0 usecs'),
        }),
      );
      addTearDown(client.close);
      final result = await HttpProfileSettingsRepository(apiClient: client)
          .getNotificationPreferences('user-a');
      expect(result.advanceDays, 3);
    });

    test('writes only notification-before and confirms by read-back', () async {
      var before = '0 mons 3 days 0 usecs';
      final writes = <Object?>[];
      final client = _client((request) async {
        if (request.method == 'PATCH') {
          final body = jsonDecode(request.body) as Map<String, Object?>;
          writes.add(body);
          final days = (body['notification-before'] as String).split(' ').first;
          before = '0 mons $days days 0 usecs';
        }
        return _json(switch (request.url.path) {
          '/users/me' => backendProfile(),
          '/notificationtypes' => _catalogue,
          _ => _settings(before),
        });
      });
      addTearDown(client.close);
      final result = await HttpProfileSettingsRepository(apiClient: client)
          .updateAdvanceDays(userId: 'user-a', days: 7);
      expect(writes, [
        {'notification-before': '7 days'},
      ]);
      expect(result.advanceDays, 7);
      expect(result.valueOf(ProfilePreference.social), isTrue);
    });

    test('a 200 that did not persist is a failure', () async {
      final client = _client(
        (request) async => _json(switch (request.url.path) {
          '/users/me' => backendProfile(),
          '/notificationtypes' => _catalogue,
          _ => _settings('3 days'),
        }),
      );
      addTearDown(client.close);
      await expectLater(
        HttpProfileSettingsRepository(apiClient: client)
            .updateAdvanceDays(userId: 'user-a', days: 7),
        throwsFormatException,
      );
    });

    test('values outside the offered range are never sent', () async {
      var requests = 0;
      final client = _client((request) async {
        requests++;
        return _json(backendProfile());
      });
      addTearDown(client.close);
      final repo = HttpProfileSettingsRepository(apiClient: client);
      for (final days in [0, -1, 31]) {
        await expectLater(
          repo.updateAdvanceDays(userId: 'user-a', days: days),
          throwsRangeError,
        );
      }
      expect(requests, 0);
    });
  });

  test('The demo repository keeps the days per account', () async {
    final repo = DemoProfileSettingsRepository();
    expect((await repo.getNotificationPreferences('a')).advanceDays, 3);
    await repo.updateAdvanceDays(userId: 'a', days: 10);
    expect((await repo.getNotificationPreferences('a')).advanceDays, 10);
    expect((await repo.getNotificationPreferences('b')).advanceDays, 3);
  });

  group('ProfileSettingsViewModel', () {
    late FakeProfileSettingsRepository repository;
    late ProfileSettingsViewModel model;

    setUp(() async {
      repository = FakeProfileSettingsRepository();
      model = ProfileSettingsViewModel(
        userId: 'a',
        repository: repository,
        onSignOut: () async {},
      );
      addTearDown(model.dispose);
      await model.load();
    });

    test('saves the confirmed value', () async {
      expect(model.advanceDays, 3);
      await model.updateAdvanceDays(5);
      expect(model.advanceDays, 5);
      expect(repository.advanceDaysUpdates.map((u) => u.days), [5]);
      expect(model.advanceDaysError, isNull);
    });

    test('keeps the confirmed value while saving and on failure', () async {
      final pending = Completer<NotificationPreferences>();
      repository.onUpdateAdvanceDays = (_, _) => pending.future;
      final saving = model.updateAdvanceDays(4);
      expect(model.isSavingAdvanceDays, isTrue);
      expect(model.advanceDays, 3);
      await model.updateAdvanceDays(6); // Ignored: a write is running.
      expect(repository.advanceDaysUpdates, hasLength(1));
      pending.completeError(StateError('offline'));
      await saving;
      expect(model.advanceDays, 3);
      expect(model.advanceDaysError, isNotNull);
      expect(model.canRetryAdvanceDays, isTrue);

      repository.onUpdateAdvanceDays = null;
      await model.retryAdvanceDays();
      expect(model.advanceDays, 4);
      expect(model.advanceDaysError, isNull);
      expect(repository.advanceDaysUpdates.map((u) => u.days), [4, 4]);
    });

    test(
      'a refresh reconciles an unconfirmed write without retrying',
      () async {
        repository.onUpdateAdvanceDays = (_, _) async =>
            throw StateError('Confirmation lost');
        await model.updateAdvanceDays(4);
        expect(model.advanceDaysError, isNotNull);

        repository.notifications = repository.notifications.withAdvanceDays(4);
        await model.loadNotificationPreferences();
        expect(model.advanceDays, 4);
        expect(model.advanceDaysError, isNull);
        expect(model.canRetryAdvanceDays, isFalse);
        await model.retryAdvanceDays();
        expect(repository.advanceDaysUpdates, hasLength(1));
      },
    );

    test('a response that does not match the request is an error', () async {
      repository.onUpdateAdvanceDays = (_, _) async =>
          repository.notifications.withAdvanceDays(9);
      await model.updateAdvanceDays(5);
      expect(model.advanceDays, 3);
      expect(model.advanceDaysError, isNotNull);
    });

    test('ignores unchanged and out-of-range values', () async {
      await model.updateAdvanceDays(3);
      await model.updateAdvanceDays(0);
      await model.updateAdvanceDays(31);
      expect(repository.advanceDaysUpdates, isEmpty);
    });

    test('is not offered when the server value is not understood', () async {
      repository.notifications = NotificationPreferences({
        ProfilePreference.reminders: true,
      });
      await model.loadNotificationPreferences();
      expect(model.advanceDays, isNull);
      expect(model.canUpdateAdvanceDays(5), isFalse);
    });
  });
}
