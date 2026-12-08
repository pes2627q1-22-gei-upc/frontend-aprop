import 'dart:convert';
import 'dart:async';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/admin/data/http_admin_events_repository.dart';
import 'package:aprop/features/admin/models/admin_event.dart';
import 'package:aprop/features/admin/models/admin_failure.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/repositories/admin_events_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'admin_event_fakes.dart';

void main() {
  test(
    'a cancelled query or session cannot send a POST after token refresh',
    () async {
      final token = Completer<String?>();
      var current = true;
      var requests = 0;
      final api = ApiClient(
        client: MockClient((_) async {
          requests++;
          return http.Response('{}', 200);
        }),
      );
      addTearDown(api.close);
      final repository = HttpAdminEventsRepository(
        apiClient: api,
        idToken: () => token.future,
      );
      final pending = repository.withdraw(
        42,
        reason: 'Motiu',
        isCurrent: () => current,
      );
      current = false;
      token.complete('previous-session-token');
      await expectLater(pending, throwsA(isA<AdminRequestCancelled>()));
      expect(requests, 0);
    },
  );
  test('token refresh failures preserve authentication semantics without sending HTTP', () async {
    var calls = 0;
    final api = ApiClient(
      client: MockClient((_) async {
        calls++;
        return http.Response('{}', 200);
      }),
    );
    addTearDown(api.close);
    for (final failure in [
      AdminFailure.sessionExpired,
      AdminFailure.invalidCredentials,
    ]) {
      final repository = HttpAdminEventsRepository(
        apiClient: api,
        idToken: () async => throw failure,
      );
      await expectLater(
        repository.approve(42),
        throwsA(AdminModerationFailure.sessionExpired),
      );
    }
    expect(calls, 0);
  });
  HttpAdminEventsRepository repo(
    Future<http.Response> Function(http.Request) handler, {
    String? token = 'test-token',
  }) {
    final api = ApiClient(
      baseUrl: Uri.parse('https://api.example.test/api'),
      client: MockClient(handler),
    );
    addTearDown(api.close);
    return HttpAdminEventsRepository(
      apiClient: api,
      idToken: () async => token,
    );
  }

  http.Response ok(Object? value) => http.Response(
    jsonEncode(value),
    200,
    headers: {'content-type': 'application/json'},
  );
  Map<String, Object?> page(List<Object?> events, {int page = 0, int? total}) =>
      {
        'events': events,
        'total': total ?? events.length,
        'pending-count': 7,
        'page-num': page,
        'page-size': 20,
      };

  test('real query parameters, bearer, page cursor and creator data', () async {
    final repository = repo((request) async {
      expect(request.url.path, '/api/admin/events/unofficial');
      expect(request.headers['Authorization'], 'Bearer test-token');
      expect(request.url.queryParameters, {
        'status': 'Approved',
        'pageNum': '1',
        'pageSize': '20',
        'q': 'Laia',
        'flagged': 'true',
      });
      return ok(page([adminEventJson(flagged: true)], page: 1, total: 21));
    });
    final result = await repository.getEvents(
      const AdminEventFilter(
        status: AdminReviewStatus.approved,
        query: ' Laia ',
        alerts: AdminAlertFilter.flagged,
      ),
      page: 1,
    );
    expect(result.nextPage, isNull);
    expect(result.pendingCount, 7);
    expect(result.events.single.creator.email, 'laia@example.test');
  });

  test('without-alert filter preserves server cursor and never sends flagged=false', () async {
    final repository = repo((request) async {
      expect(request.url.queryParameters.containsKey('flagged'), isFalse);
      return ok(
        page([
          for (var i = 0; i < 20; i++) adminEventJson(id: i + 1, flagged: true),
        ], total: 21),
      );
    });
    final result = await repository.getEvents(
      const AdminEventFilter(alerts: AdminAlertFilter.unflagged),
    );
    expect(result.events, isEmpty);
    expect(result.nextPage, 1);
    expect(result.total, isNull);
  });

  test(
    'without-alert filter retains only confirmed unflagged events',
    () async {
      final repository = repo(
        (_) async =>
            ok(page([adminEventJson(), adminEventJson(id: 43, flagged: true)])),
      );
      final result = await repository.getEvents(
        const AdminEventFilter(
          status: null,
          alerts: AdminAlertFilter.unflagged,
        ),
      );
      expect(result.events.map((e) => e.id), [42]);
    },
  );

  test('missing alert contract is not treated as absence of alerts', () async {
    final event = adminEventJson()
      ..remove('text-warning')
      ..remove('image-warning');
    final repository = repo((_) async => ok(page([event])));
    expect(
      (await repository.getEvents(const AdminEventFilter()))
          .events
          .single
          .alertsKnown,
      isFalse,
    );
    await expectLater(
      repository.getEvents(
        const AdminEventFilter(alerts: AdminAlertFilter.unflagged),
      ),
      throwsA(AdminModerationFailure.alertsUnavailable),
    );
  });

  test('detail parses nullable reporter and review metadata, including Go nanoseconds', () async {
    final event = adminEventJson()
      ..['date-created'] = '2026-12-06T09:00:00.123456789Z';
    final report = adminReportJson()..['reporter'] = null;
    final repository = repo((request) async {
      expect(request.url.path, '/api/admin/events/42');
      return ok(adminDetailJson(event: event, reports: [report]));
    });
    final detail = await repository.getEvent(42);
    expect(detail.reports.single.reporter, isNull);
    expect(detail.event.createdAt.microsecond, 456);
  });

  test('approve and withdraw use exact routes and confirmed states', () async {
    final repository = repo((request) async {
      expect(request.method, 'POST');
      if (request.url.path.endsWith('/approve')) {
        expect(request.body, isEmpty);
        return ok(adminEventJson(status: 'Approved'));
      }
      expect(request.url.path, '/api/admin/events/42/withdraw');
      expect(jsonDecode(request.body), {'reason': 'Contingut inadequat'});
      return ok({
        'event': adminEventJson(status: 'Withdrawn', state: 'Withdrawn'),
        'report-id': 6,
        'accepted-reports': 1,
        'notified-users': 3,
      });
    });
    expect(
      (await repository.approve(42)).reviewStatus,
      AdminReviewStatus.approved,
    );
    expect(
      (await repository.withdraw(
        42,
        reason: '  Contingut inadequat  ',
      )).isWithdrawn,
      isTrue,
    );
  });

  test('invalid input and missing token never send HTTP', () async {
    var calls = 0;
    final repository = repo((_) async {
      calls++;
      return ok({});
    });
    for (final reason in ['', ' ', 'x' * 1001]) {
      await expectLater(
        repository.withdraw(42, reason: reason),
        throwsA(AdminModerationFailure.invalidInput),
      );
    }
    await expectLater(
      repository.getEvent(0),
      throwsA(AdminModerationFailure.invalidInput),
    );
    await expectLater(
      repository.getEvents(AdminEventFilter(query: 'a' * 101)),
      throwsA(AdminModerationFailure.invalidInput),
    );
    final signedOut = repo((_) async {
      calls++;
      return ok({});
    }, token: null);
    await expectLater(
      signedOut.approve(42),
      throwsA(AdminModerationFailure.sessionExpired),
    );
    expect(calls, 0);
  });

  for (final entry in {
    401: AdminModerationFailure.sessionExpired,
    403: AdminModerationFailure.forbidden,
    404: AdminModerationFailure.notFound,
    409: AdminModerationFailure.conflict,
    422: AdminModerationFailure.invalidInput,
    503: AdminModerationFailure.unavailable,
    500: AdminModerationFailure.unexpected,
  }.entries) {
    test('HTTP ${entry.key} maps to safe typed failure', () async {
      final repository = repo(
        (_) async =>
            http.Response('{"error":"private server detail"}', entry.key),
      );
      await expectLater(repository.getEvent(42), throwsA(entry.value));
    });
  }

  test('R14 own-event rejection does not revoke the admin session', () async {
    final repository = repo(
      (_) async => http.Response(
        '{"error":"moderators cannot review their own events"}',
        403,
      ),
    );
    await expectLater(
      repository.approve(42),
      throwsA(AdminModerationFailure.ownEvent),
    );
    expect(AdminModerationFailure.ownEvent.rejectsAccess, isFalse);
  });

  test(
    'malformed response and wrong mutation IDs never confirm success',
    () async {
      final repository = repo(
        (_) async => ok(adminEventJson(id: 99, status: 'Approved')),
      );
      await expectLater(
        repository.approve(42),
        throwsA(AdminModerationFailure.invalidResponse),
      );
      final wrongState = repo((_) async => ok(adminEventJson()));
      await expectLater(
        wrongState.approve(42),
        throwsA(AdminModerationFailure.invalidResponse),
      );
      final otherReport = repo(
        (_) async => ok(
          adminDetailJson(
            reports: [
              adminReportJson()..['reported-event'] = {'id': 99},
            ],
          ),
        ),
      );
      await expectLater(
        otherReport.getEvent(42),
        throwsA(AdminModerationFailure.invalidResponse),
      );
      final bad = repo((_) async => http.Response('<html>error</html>', 200));
      await expectLater(
        bad.getEvent(42),
        throwsA(AdminModerationFailure.invalidResponse),
      );
    },
  );

  test('invalid pages, duplicates and unknown states are rejected', () async {
    for (final body in [
      page([], total: 30),
      page([adminEventJson(), adminEventJson()]),
      page([adminEventJson(state: 'Surprise')]),
      page([adminEventJson()])..['page-num'] = 1,
      page([adminEventJson()..['text-warning'] = 'false']),
      page([adminEventJson()..['start-date'] = '2026-02-31T12:00:00Z']),
    ]) {
      final repository = repo((_) async => ok(body));
      await expectLater(
        repository.getEvents(const AdminEventFilter()),
        throwsA(AdminModerationFailure.invalidResponse),
      );
    }
  });
}
