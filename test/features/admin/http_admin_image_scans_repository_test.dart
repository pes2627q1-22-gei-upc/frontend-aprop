import 'dart:async';
import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/admin/data/admin_event_json_mapper.dart';
import 'package:aprop/features/admin/data/http_admin_events_repository.dart';
import 'package:aprop/features/admin/data/http_admin_image_scans_repository.dart';
import 'package:aprop/features/admin/models/admin_event.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/repositories/admin_events_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'admin_image_fakes.dart';

void main() {
  ApiClient api(Future<http.Response> Function(http.Request) handler) {
    final value = ApiClient(
      baseUrl: Uri.parse('https://api.example.test/api'),
      client: MockClient(handler),
    );
    addTearDown(value.close);
    return value;
  }

  test(
    'posts exact current URL and canonical predictions, trusts server verdict',
    () async {
      const url = 'https://images.example.test/cover.png';
      final repo = HttpAdminImageScansRepository(
        apiClient: api((r) async {
          expect(r.method, 'POST');
          expect(r.url.path, '/api/admin/events/42/image-scan');
          expect(r.headers['Authorization'], 'Bearer test-token');
          final body = jsonDecode(r.body) as Map;
          expect(body['image'], url);
          expect((body['predictions'] as List).length, 5);
          expect(body['predictions'][0], {
            'class-name': 'Drawing',
            'probability': 0.01,
          });
          return http.Response(
            jsonEncode(imageEventJson(scanned: true, warning: true)),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
        idToken: () async => 'test-token',
      );
      expect((await repo.save(42, url, scanPredictions)).imageWarning, true);
    },
  );
  test('invalid input does not request token or POST', () async {
    var calls = 0;
    final repo = HttpAdminImageScansRepository(
      apiClient: api((_) async {
        calls++;
        return http.Response('{}', 200);
      }),
      idToken: () async {
        calls++;
        return 'token';
      },
    );
    await expectLater(
      repo.save(42, 'url', []),
      throwsA(AdminModerationFailure.invalidInput),
    );
    expect(calls, 0);
  });
  test('old token acquisition cannot submit after logout', () async {
    final token = Completer<String?>();
    var current = true;
    var calls = 0;
    final repo = HttpAdminImageScansRepository(
      apiClient: api((_) async {
        calls++;
        return http.Response('{}', 200);
      }),
      idToken: () => token.future,
    );
    final future = repo.save(
      42,
      'url',
      scanPredictions,
      isCurrent: () => current,
    );
    current = false;
    token.complete('old');
    await expectLater(future, throwsA(isA<AdminRequestCancelled>()));
    expect(calls, 0);
  });
  for (final entry in {
    401: AdminModerationFailure.sessionExpired,
    403: AdminModerationFailure.forbidden,
    409: AdminModerationFailure.conflict,
    503: AdminModerationFailure.unavailable,
  }.entries) {
    test('HTTP ${entry.key} retains typed error', () async {
      final repo = HttpAdminImageScansRepository(
        apiClient: api(
          (_) async => http.Response('{"error":"test"}', entry.key),
        ),
        idToken: () async => 'token',
      );
      await expectLater(
        repo.save(42, 'url', scanPredictions),
        throwsA(entry.value),
      );
    });
  }
  test('unconfirmed and wrong-image responses rejected', () async {
    for (final json in [
      imageEventJson(),
      imageEventJson(scanned: true, image: 'https://other.test/x'),
      imageEventJson(scanned: true, id: 99),
    ]) {
      final repo = HttpAdminImageScansRepository(
        apiClient: api((_) async => http.Response(jsonEncode(json), 200)),
        idToken: () async => 'token',
      );
      await expectLater(
        repo.save(42, 'https://images.example.test/cover.png', scanPredictions),
        throwsA(AdminModerationFailure.invalidResponse),
      );
    }
  });
  test(
    'unscanned queue query is sent and an old server cannot claim it works',
    () async {
      var calls = 0;
      final repo = HttpAdminEventsRepository(
        apiClient: api((r) async {
          expect(r.url.queryParameters['image-scanned'], 'false');
          expect(r.url.queryParameters['status'], 'Pending');
          return http.Response(
            jsonEncode({
              'events': [imageEventJson(scanned: calls++ == 0 ? false : null)],
              'page-num': 0,
              'page-size': 20,
              'pending-count': 1,
              'total': 1,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
        idToken: () async => 'token',
      );
      expect(
        (await repo.getEvents(const AdminEventFilter(imageScanned: false)))
            .events
            .length,
        1,
      );
      await expectLater(
        repo.getEvents(const AdminEventFilter(imageScanned: false)),
        throwsA(AdminModerationFailure.alertsUnavailable),
      );
    },
  );
  test('scan metadata preserves unknown, scanned and invalid states', () {
    expect(
      adminEventFromJson(imageEventJson(scanned: null)).imageScanned,
      null,
    );
    expect(adminEventFromJson(imageEventJson()).imageScanned, false);
    expect(
      adminEventFromJson(imageEventJson(scanned: true)).imageScannedAt,
      isNotNull,
    );
    for (final field in [
      'image-risk-score',
      'image-scanned-at',
      'image-warning-label',
    ]) {
      final json = imageEventJson(scanned: true)..[field] = null;
      expect(() => adminEventFromJson(json), throwsFormatException);
    }
    expect(
      () => adminEventFromJson(
        imageEventJson(scanned: true)..['image-risk-score'] = 2,
      ),
      throwsFormatException,
    );
  });
}
