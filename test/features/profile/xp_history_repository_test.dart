import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/profile/data/demo_xp_history_repository.dart';
import 'package:aprop/features/profile/data/http_xp_history_repository.dart';
import 'package:aprop/features/profile/data/xp_history_json_mapper.dart';
import 'package:aprop/features/profile/models/xp_history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'backend_profile_fixture.dart';
import 'fake_xp_history_repository.dart';
import 'profile_test_data.dart';

Map<String, Object?> gain({String action = 'attendance', int points = 20}) => {
  'action': action,
  'points': points,
  'earned-at': '2026-12-05T00:00:00Z',
};

Map<String, Object?> historyJson({
  List<Object?>? items,
  int? total,
  int pageNum = 0,
  int pageSize = 20,
}) => {
  'items': items ?? [gain()],
  'total': total ?? items?.length ?? 1,
  'page-num': pageNum,
  'page-size': pageSize,
};

http.Response jsonResponse(Object? value, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(value)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  test(
    'Maps all public actions, dates and unknown future actions without IDs',
    () {
      final page = xpHistoryPageFromJson(
        historyJson(
          items: [
            for (final action in [
              'interest-test',
              'attendance',
              'rating',
              'event-creation',
              'other',
              'future-action',
            ])
              gain(action: action),
          ],
        ),
        pageNum: 0,
        pageSize: 20,
      );
      expect(page.items.map((g) => g.action), [
        XpAction.interestTest,
        XpAction.attendance,
        XpAction.rating,
        XpAction.eventCreation,
        XpAction.other,
        XpAction.other,
      ]);
      expect(page.items.first.points, 20);
      expect(page.items.first.earnedAt, DateTime.utc(2026, 12, 5));
      expect(() => page.items.clear(), throwsUnsupportedError);
    },
  );

  test('Identical gains are distinct records, not deduplicated by action/day/points', () {
    final page = xpHistoryPageFromJson(
      historyJson(items: [gain(), gain()]),
      pageNum: 0,
      pageSize: 20,
    );
    expect(page.items, hasLength(2));
  });

  test(
    'A successful empty response is distinct from missing or malformed data',
    () {
      expect(
        xpHistoryPageFromJson(
          historyJson(items: []),
          pageNum: 0,
          pageSize: 20,
        ).items,
        isEmpty,
      );
      for (final bad in <Object?>[
        null,
        [],
        {},
        {...historyJson(), 'items': null},
        {...historyJson(), 'page-num': 1},
        {...historyJson(), 'page-num': 0.0},
        {...historyJson(), 'page-size': 21},
        {...historyJson(), 'page-size': 20.0},
        {...historyJson(), 'total': -1},
        {...historyJson(), 'total': 1.0},
        historyJson(items: [null]),
        historyJson(items: [gain()], total: 0),
        historyJson(items: [], total: 3),
        historyJson(items: List.filled(21, gain())),
      ]) {
        expect(
          () => xpHistoryPageFromJson(bad, pageNum: 0, pageSize: 20),
          throwsFormatException,
          reason: '$bad',
        );
      }
    },
  );

  test('Rejects invalid points, actions and earned-at dates', () {
    for (final patch in <Map<String, Object?>>[
      {'action': ''},
      {'action': null},
      {'action': 1},
      {'points': 0},
      {'points': -1},
      {'points': 1.5},
      {'points': null},
      {'earned-at': null},
      {'earned-at': '2026-12-05'},
      {'earned-at': '2026-12-05T00:00:00'},
      {'earned-at': '2026-02-30T00:00:00Z'},
      {'earned-at': '2026-12-05T25:00:00Z'},
      {'earned-at': '0000-01-01T00:00:00Z'},
    ]) {
      expect(
        () => xpHistoryPageFromJson(
          historyJson(
            items: [
              {...gain(), ...patch},
            ],
          ),
          pageNum: 0,
          pageSize: 20,
        ),
        throwsFormatException,
        reason: '$patch',
      );
    }
  });

  test(
    'Requests the authenticated history with zero-based pages and fixed bearer',
    () async {
      final requests = <http.Request>[];
      var tokens = 0;
      final client = ApiClient(
        idToken: () async => 'token-${++tokens}',
        client: MockClient((request) async {
          requests.add(request);
          expect(request.headers['Authorization'], 'Bearer token-1');
          expect(request.headers.containsKey('X-User-ID'), isFalse);
          if (request.url.path == '/users/me') {
            return jsonResponse(backendProfile());
          }
          expect(request.url.path, '/users/me/xp-history');
          expect(request.url.queryParameters, {
            'pageNum': '2',
            'pageSize': '10',
          });
          return jsonResponse(historyJson(pageNum: 2, pageSize: 10, total: 21));
        }),
      );
      addTearDown(client.close);
      final page = await HttpXpHistoryRepository(apiClient: client)
          .getHistory(userId: profileUser.id, pageNum: 2, pageSize: 10);
      expect(page.pageNum, 2);
      expect(page.total, 21);
      expect(requests, hasLength(2));
    },
  );

  test('Rejects invalid pagination before making a request', () async {
    var calls = 0;
    final client = ApiClient(
      idToken: () async => 'token',
      client: MockClient((_) async {
        calls++;
        return jsonResponse({});
      }),
    );
    addTearDown(client.close);
    final repo = HttpXpHistoryRepository(apiClient: client);
    for (final (page, size) in [(-1, 20), (0, 0), (0, 101), (2147483647, 2)]) {
      await expectLater(
        repo.getHistory(userId: profileUser.id, pageNum: page, pageSize: size),
        throwsArgumentError,
      );
    }
    expect(calls, 0);
  });

  test('Missing bearer and a different signed-in account cannot read another history', () async {
    for (final token in <String?>[null, 'token']) {
      var historyCalls = 0;
      final client = ApiClient(
        idToken: () async => token,
        client: MockClient((request) async {
          if (request.url.path.endsWith('xp-history')) historyCalls++;
          return jsonResponse(backendProfile(account: 'another-account'));
        }),
      );
      addTearDown(client.close);
      await expectLater(
        HttpXpHistoryRepository(apiClient: client)
            .getHistory(userId: profileUser.id),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
      );
      expect(historyCalls, 0);
    }
  });

  for (final status in [401, 403, 500]) {
    test('HTTP $status is an error, never an empty history', () async {
      final client = ApiClient(
        idToken: () async => 'token',
        client: MockClient(
          (request) async => request.url.path == '/users/me'
              ? jsonResponse(backendProfile())
              : jsonResponse({'error': 'failure'}, status),
        ),
      );
      addTearDown(client.close);
      await expectLater(
        HttpXpHistoryRepository(apiClient: client)
            .getHistory(userId: profileUser.id),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'status', status),
        ),
      );
    });
  }

  test(
    'Demo history is paginated, immutable, ordered and isolated by account',
    () async {
      final old = historyEntry(date: DateTime.utc(2026, 12, 1));
      final recent = historyEntry(date: DateTime.utc(2026, 12, 5));
      final source = [old, recent];
      final repo = DemoXpHistoryRepository(entries: {'a': source});
      source.clear();
      final first = await repo.getHistory(userId: 'a', pageSize: 1);
      expect(first.total, 2);
      expect(first.items, [recent]);
      expect(
        (await repo.getHistory(userId: 'a', pageNum: 1, pageSize: 1)).items,
        [old],
      );
      expect((await repo.getHistory(userId: 'b')).items, isEmpty);
      expect(() => first.items.clear(), throwsUnsupportedError);
    },
  );
}
