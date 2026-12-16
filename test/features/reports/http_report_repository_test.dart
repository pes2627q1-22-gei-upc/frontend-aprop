import 'dart:async';
import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/reports/data/http_report_repository.dart';
import 'package:aprop/features/reports/models/report_target.dart';
import 'package:aprop/features/reports/repositories/report_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'report_test_data.dart';

http.Response response(Object? value, [int code = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(value)), code);
Map<String, Object?> receipt(
  ReportTarget target, {
  String reason = 'Motiu',
}) => {
  'id': 42,
  'type': target.kind == ReportTargetKind.user ? 'User' : 'Event',
  'state': 'Pending',
  'reason': reason,
  'ex-officio': false,
  target.kind == ReportTargetKind.user ? 'reported-user' : 'reported-event': {
    'id': target.kind == ReportTargetKind.user
        ? target.id
        : int.parse(target.id),
  },
};
Matcher failure(ReportFailureKind kind) =>
    isA<ReportFailure>().having((e) => e.kind, 'kind', kind);
void main() {
  for (final target in [userTarget(), eventTarget()]) {
    test(
      'Authenticated ${target.kind.name} report uses exact body, response and no reporter ID',
      () async {
        final requests = <http.Request>[];
        final api = ApiClient(
          baseUrl: Uri.parse('https://api.example.test'),
          idToken: () async => 'token',
          client: MockClient((r) async {
            requests.add(r);
            if (r.method == 'GET') {
              return response({'id': reporterId, 'firebase-uid': 'account-a'});
            }
            expect(
              r.url.path,
              target.kind == ReportTargetKind.user
                  ? '/reports/users'
                  : '/reports/events',
            );
            expect(r.headers['Authorization'], 'Bearer token');
            expect(jsonDecode(r.body), {
              target.kind == ReportTargetKind.user ? 'user-id' : 'event-id':
                  target.kind == ReportTargetKind.user ? reportedId : 12,
              'reason': 'Motiu',
            });
            return response(receipt(target), 201);
          }),
        );
        await HttpReportRepository(
          apiClient: api,
        ).submit(accountId: 'account-a', target: target, reason: '  Motiu  ');
        expect(requests.map((r) => r.method), ['GET', 'POST']);
      },
    );
  }
  for (final entry in {
    400: ReportFailureKind.notAllowed,
    401: ReportFailureKind.unauthenticated,
    403: ReportFailureKind.notAllowed,
    404: ReportFailureKind.notFound,
    409: ReportFailureKind.alreadyPending,
    422: ReportFailureKind.notAllowed,
    500: ReportFailureKind.uncertain,
  }.entries) {
    test(
      'HTTP ${entry.key} produces ${entry.value.name} without automatic retry',
      () async {
        var writes = 0;
        final api = ApiClient(
          idToken: () async => 'token',
          client: MockClient((r) async {
            if (r.method == 'GET') {
              return response({'id': reporterId, 'firebase-uid': 'account-a'});
            }
            writes++;
            return response({'error': 'rejected'}, entry.key);
          }),
        );
        await expectLater(
          HttpReportRepository(apiClient: api).submit(
            accountId: 'account-a',
            target: userTarget(),
            reason: 'Motiu',
          ),
          throwsA(failure(entry.value)),
        );
        expect(writes, 1);
      },
    );
  }
  test('Reason validation fails before requesting a token', () async {
    var tokens = 0;
    final repo = HttpReportRepository(
      apiClient: ApiClient(
        idToken: () async {
          tokens++;
          return 'token';
        },
      ),
    );
    for (final value in ['  ', 'a' * 1001]) {
      await expectLater(
        repo.submit(accountId: 'a', target: userTarget(), reason: value),
        throwsA(failure(ReportFailureKind.invalidReason)),
      );
    }
    expect(tokens, 0);
  });
  for (final mutation in [
    'id',
    'type',
    'state',
    'target',
    'reason',
    'ex-officio',
    'json',
    'status',
  ]) {
    test('Unexpected $mutation never confirms a report or retries', () async {
      final target = userTarget();
      var writes = 0;
      final body = receipt(target);
      switch (mutation) {
        case 'id':
          body['id'] = 0;
        case 'type':
          body['type'] = 'Event';
        case 'state':
          body['state'] = 'Accepted';
        case 'target':
          body['reported-user'] = {'id': reporterId};
        case 'reason':
          body['reason'] = 'Different';
        case 'ex-officio':
          body['ex-officio'] = true;
      }
      final repo = HttpReportRepository(
        apiClient: ApiClient(
          idToken: () async => 'token',
          client: MockClient((r) async {
            if (r.method == 'GET') {
              return response({'id': reporterId, 'firebase-uid': 'a'});
            }
            writes++;
            return mutation == 'json'
                ? http.Response('invalid', 201)
                : response(body, mutation == 'status' ? 200 : 201);
          }),
        ),
      );
      await expectLater(
        repo.submit(accountId: 'a', target: target, reason: 'Motiu'),
        throwsA(failure(ReportFailureKind.uncertain)),
      );
      expect(writes, 1);
    });
  }
  test('Server reason error remains a validation error', () async {
    final repo = HttpReportRepository(
      apiClient: ApiClient(
        idToken: () async => 'token',
        client: MockClient(
          (r) async => r.method == 'GET'
              ? response({'id': reporterId, 'firebase-uid': 'a'})
              : response({'error': 'invalid reason: too long'}, 400),
        ),
      ),
    );
    await expectLater(
      repo.submit(accountId: 'a', target: userTarget(), reason: 'Motiu'),
      throwsA(failure(ReportFailureKind.invalidReason)),
    );
  });
  test('Mismatched account and self-report never POST', () async {
    var writes = 0;
    final repo = HttpReportRepository(
      apiClient: ApiClient(
        idToken: () async => 'token',
        client: MockClient((r) async {
          if (r.method != 'GET') writes++;
          return response({'id': reportedId, 'firebase-uid': 'a'});
        }),
      ),
    );
    await expectLater(
      repo.submit(accountId: 'b', target: userTarget(), reason: 'Motiu'),
      throwsA(failure(ReportFailureKind.unauthenticated)),
    );
    await expectLater(
      repo.submit(accountId: 'a', target: userTarget(), reason: 'Motiu'),
      throwsA(failure(ReportFailureKind.notAllowed)),
    );
    expect(writes, 0);
  });
  test('Changing session while reading profile prevents old POST', () async {
    Object scope = Object();
    final pending = Completer<http.Response>();
    var writes = 0;
    final api = ApiClient(
      sessionScope: () => scope,
      idToken: () async => 'token',
      client: MockClient((r) {
        if (r.method == 'GET') return pending.future;
        writes++;
        return Future.value(response(receipt(userTarget()), 201));
      }),
    );
    final task = HttpReportRepository(apiClient: api)
        .submit(accountId: 'a', target: userTarget(), reason: 'Motiu');
    final assertion = expectLater(
      task,
      throwsA(failure(ReportFailureKind.unauthenticated)),
    );
    await Future<void>.delayed(Duration.zero);
    scope = Object();
    pending.complete(response({'id': reporterId, 'firebase-uid': 'a'}));
    await assertion;
    expect(writes, 0);
  });
  test('Late POST from a former session does not confirm success or deactivate new account', () async {
    Object scope = Object();
    final pending = Completer<http.Response>();
    var deactivations = 0;
    final api = ApiClient(
      sessionScope: () => scope,
      onAccountDeactivated: (_) => deactivations++,
      idToken: () async => 'token',
      client: MockClient(
        (r) async => r.method == 'GET'
            ? response({'id': reporterId, 'firebase-uid': 'a'})
            : pending.future,
      ),
    );
    final task = HttpReportRepository(apiClient: api)
        .submit(accountId: 'a', target: userTarget(), reason: 'Motiu');
    final assertion = expectLater(
      task,
      throwsA(failure(ReportFailureKind.unauthenticated)),
    );
    await Future<void>.delayed(Duration.zero);
    scope = Object();
    pending.complete(response({'error': 'account deactivated'}, 403));
    await assertion;
    expect(deactivations, 0);
  });
  test(
    'Deactivated current account still reaches the shared session gate',
    () async {
      final scope = Object();
      Object? rejected;
      final api = ApiClient(
        sessionScope: () => scope,
        onAccountDeactivated: (s) => rejected = s,
        idToken: () async => 'token',
        client: MockClient(
          (r) async => r.method == 'GET'
              ? response({'id': reporterId, 'firebase-uid': 'a'})
              : response({'error': 'account deactivated'}, 403),
        ),
      );
      await expectLater(
        HttpReportRepository(apiClient: api)
            .submit(accountId: 'a', target: userTarget(), reason: 'Motiu'),
        throwsA(failure(ReportFailureKind.notAllowed)),
      );
      expect(rejected, same(scope));
    },
  );
}
