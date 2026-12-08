import 'dart:async';
import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/admin/data/admin_user_json_mapper.dart';
import 'package:aprop/features/admin/data/http_admin_users_repository.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/models/admin_user.dart';
import 'package:aprop/features/admin/repositories/admin_events_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'admin_event_fakes.dart';
import 'admin_fakes.dart';
import 'admin_user_fakes.dart';

void main() {
  late ApiClient api;
  late HttpAdminUsersRepository repository;
  final requests = <http.Request>[];
  Object? body;
  int status = 200;
  void setup({Future<String?> Function()? token}) {
    api = ApiClient(
      baseUrl: Uri.parse('https://api.example.test'),
      client: MockClient((r) async {
        requests.add(r);
        return http.Response(
          jsonEncode(body),
          status,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    repository = HttpAdminUsersRepository(
      apiClient: api,
      idToken: token ?? () async => 'moderator-token',
    );
    addTearDown(api.close);
  }

  setUp(() {
    requests.clear();
    status = 200;
  });
  test('list sends encoded filters, server UUID and verified bearer', () async {
    body = {
      'users': [adminUserJson()],
      'total': 21,
      'page-num': 0,
      'page-size': 20,
    };
    setup();
    final page = await repository.getUsers(
      const AdminUserFilter(
        query: ' Laia & art ',
        state: AdminAccountState.active,
        onlyReported: true,
      ),
    );
    expect(requests.single.url.path, '/admin/users');
    expect(requests.single.url.queryParameters, {
      'pageNum': '0',
      'pageSize': '20',
      'state': 'Active',
      'reported': 'true',
      'q': 'Laia & art',
    });
    expect(requests.single.headers['Authorization'], 'Bearer moderator-token');
    expect(page.users.single.id, creatorId);
    expect(page.nextPage, 1);
  });
  test('detail decodes user and event reports with related targets', () async {
    final detail = adminUserDetailJson();
    (detail['reports'] as List).add({
      ...adminReportJson(),
      'id': 12,
      'reported-event': {
        'id': 42,
        'title': 'Teatre',
        'creator': adminPersonJson(),
      },
    });
    body = detail;
    setup();
    final result = await repository.getUser(creatorId);
    expect(result.events.single.creator.id, creatorId);
    expect(result.reports.map((r) => r.isEvent), [false, true]);
    expect(result.reports.last.eventTitle, 'Teatre');
  });
  test('deactivation trims reason, accepts 1000 Unicode scalars and preserves partial Firebase success', () async {
    body = mutationJson(synced: false);
    setup();
    final reason = List.filled(1000, '🎭').join();
    final result = await repository.deactivate(creatorId, reason: ' $reason ');
    expect(jsonDecode(requests.single.body), {'reason': reason});
    expect(requests.single.url.path, '/admin/users/$creatorId/deactivate');
    expect(result.user.state, AdminAccountState.deactivated);
    expect(result.firebaseSynced, false);
    expect(result.affectedEvents, 2);
  });
  test('reactivation uses its endpoint and confirms active state', () async {
    body = mutationJson(deactivate: false);
    setup();
    final result = await repository.reactivate(creatorId);
    expect(requests.single.url.path, '/admin/users/$creatorId/reactivate');
    expect(result.user.state, AdminAccountState.active);
    expect(result.affectedEvents, 2);
  });
  test('invalid IDs, query, page and reasons never send a request', () async {
    setup();
    for (final id in ['../users', '00000000-0000-0000-0000-000000000000']) {
      await expectLater(
        repository.getUser(id),
        throwsA(AdminModerationFailure.invalidInput),
      );
    }
    for (final reason in ['  ', List.filled(1001, '🎭').join()]) {
      await expectLater(
        repository.deactivate(creatorId, reason: reason),
        throwsA(AdminModerationFailure.invalidInput),
      );
    }
    await expectLater(
      repository.getUsers(AdminUserFilter(query: 'a' * 101)),
      throwsA(AdminModerationFailure.invalidInput),
    );
    await expectLater(
      repository.getUsers(const AdminUserFilter(), page: -1),
      throwsA(AdminModerationFailure.invalidInput),
    );
    expect(requests, isEmpty);
  });
  test(
    'invalid mutation confirmation is rejected without another POST',
    () async {
      for (final invalid in [
        {...mutationJson(), 'user': adminUserJson()},
        {
          ...mutationJson(),
          'user': adminUserJson(id: moderator.id, state: 'Deactivated'),
        },
        {...mutationJson(), 'firebase-synced': null},
        {...mutationJson(), 'report-id': 0},
        {...mutationJson(), 'withdrawn-events': -1},
      ]) {
        body = invalid;
        setup();
        await expectLater(
          repository.deactivate(creatorId, reason: 'Motiu'),
          throwsA(AdminModerationFailure.invalidResponse),
        );
      }
      expect(requests, hasLength(5));
    },
  );
  for (final pair in [
    (401, 'expired', AdminModerationFailure.sessionExpired),
    (403, 'role removed', AdminModerationFailure.forbidden),
    (
      403,
      'moderators cannot deactivate nor reactivate themselves',
      AdminModerationFailure.selfModeration,
    ),
    (
      403,
      'moderators cannot deactivate other moderators',
      AdminModerationFailure.protectedModerator,
    ),
    (404, 'user not found', AdminModerationFailure.notFound),
    (409, 'user is already deactivated', AdminModerationFailure.conflict),
    (400, 'invalid reason', AdminModerationFailure.invalidInput),
    (503, 'unavailable', AdminModerationFailure.unavailable),
  ]) {
    test('maps ${pair.$1} ${pair.$2}', () async {
      status = pair.$1;
      body = {'error': pair.$2};
      setup();
      await expectLater(
        repository.deactivate(creatorId, reason: 'Motiu'),
        throwsA(pair.$3),
      );
      expect(requests, hasLength(1));
    });
  }
  test('expired or missing token never sends privileged data', () async {
    setup(token: () async => null);
    await expectLater(
      repository.getUser(creatorId),
      throwsA(AdminModerationFailure.sessionExpired),
    );
    expect(requests, isEmpty);
  });
  test(
    'losing originating session while fetching token prevents POST',
    () async {
      final token = Completer<String?>();
      var current = true;
      setup(token: () => token.future);
      final future = repository.deactivate(
        creatorId,
        reason: 'Motiu',
        isCurrent: () => current,
      );
      final check = expectLater(future, throwsA(isA<AdminRequestCancelled>()));
      current = false;
      token.complete('old-token');
      await check;
      expect(requests, isEmpty);
    },
  );
  test('already stale session does not request token', () async {
    var calls = 0;
    setup(
      token: () async {
        calls++;
        return 'token';
      },
    );
    await expectLater(
      repository.reactivate(creatorId, isCurrent: () => false),
      throwsA(isA<AdminRequestCancelled>()),
    );
    expect(calls, 0);
    expect(requests, isEmpty);
  });
  test('unknown states, negative counts, wrong targets and duplicate users fail closed', () {
    expect(
      () => adminUserFromJson({...adminUserJson(), 'account-state': 'Unknown'}),
      throwsFormatException,
    );
    expect(
      () => adminUserFromJson({...adminUserJson(), 'pending-reports': -1}),
      throwsFormatException,
    );
    expect(
      () => adminUserDetailFromJson({
        ...adminUserDetailJson(),
        'events': [adminEventJson(creator: moderator.id)],
      }),
      throwsFormatException,
    );
    expect(
      () => adminUserDetailFromJson({
        ...adminUserDetailJson(),
        'reports': [
          {
            ...adminReportJson(),
            'type': 'User',
            'reported-user': adminPersonJson(id: moderator.id),
          },
        ],
      }),
      throwsFormatException,
    );
    expect(
      () => adminUserPageFromJson(
        {
          'users': [adminUserJson(), adminUserJson()],
          'total': 2,
          'page-num': 0,
          'page-size': 20,
        },
        page: 0,
        pageSize: 20,
      ),
      throwsFormatException,
    );
    expect(
      () => adminUserPageFromJson(
        {'users': [], 'total': 2, 'page-num': 0, 'page-size': 20},
        page: 0,
        pageSize: 20,
      ),
      throwsFormatException,
    );
  });
}
