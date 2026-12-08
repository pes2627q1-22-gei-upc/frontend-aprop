import 'dart:async';
import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/admin/data/admin_report_json_mapper.dart';
import 'package:aprop/features/admin/data/http_admin_reports_repository.dart';
import 'package:aprop/features/admin/models/admin_report.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/repositories/admin_events_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'admin_fakes.dart';
import 'admin_event_fakes.dart';
import 'admin_report_fakes.dart';

http.Response jsonResponse(Object? value, [int code = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(value)), code);
HttpAdminReportsRepository repository(
  Future<http.Response> Function(http.Request) handler, {
  Future<String?> Function()? token,
}) => HttpAdminReportsRepository(
  apiClient: ApiClient(
    baseUrl: Uri.parse('https://api.example.test'),
    client: MockClient(handler),
  ),
  idToken: token ?? () async => 'token',
);
void main() {
  for (final type in ['User', 'Event']) {
    test('Parses real $type report and resolved snapshot', () {
      final pending = adminReportFromJson(reportJson(type: type));
      expect(
        pending.type,
        type == 'User' ? AdminReportType.user : AdminReportType.event,
      );
      expect(pending.canResolve(moderator.id), isTrue);
      expect(pending.reason, 'Motiu de la denúncia.');
      final resolved = adminReportFromJson(
        reportJson(type: type, state: 'Accepted'),
      );
      expect(resolved.canResolve(moderator.id), isFalse);
      expect(resolved.resolvedAt, isNotNull);
    });
    test('R14 $type and R15 resolve gates', () {
      expect(
        reportFixture(type: type, owner: moderator.id).canResolve(moderator.id),
        isFalse,
      );
      expect(
        reportFixture(type: type, state: 'Rejected').canResolve(moderator.id),
        isFalse,
      );
    });
  }
  test('Deleted people remain readable without inventing target IDs', () {
    final deleted = adminReportFromJson(
      reportJson(deletedReporter: true, deletedTarget: true),
    );
    expect(deleted.reporter, isNull);
    expect(deleted.targetId, isNull);
    expect(deleted.canResolve(moderator.id), isFalse);
    final json = reportJson();
    json['reported-event'] = {
      ...(json['reported-event'] as Map<String, Object?>),
      'creator': null,
    };
    expect(adminReportFromJson(json).canResolve(moderator.id), isFalse);
  });
  for (final key in ['type', 'state', 'ex-officio', 'date-created', 'id']) {
    test('Rejects malformed $key', () {
      final json = reportJson()..[key] = 'invalid';
      expect(() => adminReportFromJson(json), throwsFormatException);
    });
  }
  test('Rejects impossible resolution and mismatched target kinds', () {
    final json = reportJson()..['resolution'] = 'Already resolved';
    expect(() => adminReportFromJson(json), throwsFormatException);
    final resolved = reportJson(state: 'Accepted')..['date-resolved'] = null;
    expect(() => adminReportFromJson(resolved), throwsFormatException);
    final wrong = reportJson()..['reported-user'] = adminPersonJson();
    expect(() => adminReportFromJson(wrong), throwsFormatException);
  });
  test('Queries real backend filters, pagination and bearer', () async {
    final repo = repository((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/admin/reports');
      expect(request.url.queryParameters, {
        'state': 'Pending',
        'type': 'Event',
        'pageNum': '0',
        'pageSize': '20',
      });
      expect(request.headers['Authorization'], 'Bearer token');
      return jsonResponse(reportPageJson());
    });
    final page = await repo.getReports(
      const AdminReportFilter(type: AdminReportType.event),
    );
    expect(page.reports.single.id, 8);
  });
  test(
    'All filters omit state and type, never invent a free text query',
    () async {
      final repo = repository((request) async {
        expect(request.url.queryParameters, {'pageNum': '0', 'pageSize': '20'});
        return jsonResponse(reportPageJson());
      });
      await repo.getReports(const AdminReportFilter(state: null));
    },
  );
  for (final mutation in ['duplicate', 'total', 'page', 'filter', 'empty']) {
    test('Rejects invalid page $mutation', () {
      final json = reportPageJson();
      switch (mutation) {
        case 'duplicate':
          json['reports'] = [reportJson(), reportJson()];
          json['total'] = 2;
        case 'total':
          json['total'] = 0;
        case 'page':
          json['page-num'] = 1;
        case 'filter':
          json['reports'] = [reportJson(state: 'Accepted')];
        case 'empty':
          json['reports'] = <Object?>[];
      }
      expect(
        () => adminReportPageFromJson(
          json,
          page: 0,
          pageSize: 20,
          filter: const AdminReportFilter(),
        ),
        throwsFormatException,
      );
    });
  }
  for (final type in ['User', 'Event']) {
    for (final decision in AdminReportDecision.values) {
      test(
        'Confirmed $type ${decision.name} uses exact POST and resolution',
        () async {
          var writes = 0;
          final repo = repository((request) async {
            writes++;
            expect(request.method, 'POST');
            expect(request.url.path, '/admin/reports/8/resolve');
            expect(jsonDecode(request.body), {
              'decision': decision.name,
              'resolution': 'Motiu de resolució',
            });
            return jsonResponse(
              resolutionJson(
                type: type,
                decision: decision.name,
                synced: false,
              ),
            );
          });
          final result = await repo.resolve(
            reportFixture(type: type),
            moderatorId: moderator.id,
            decision: decision,
            resolution: '  Motiu de resolució  ',
          );
          expect(
            result.report.state,
            decision == AdminReportDecision.accept
                ? AdminReportState.accepted
                : AdminReportState.rejected,
          );
          expect(
            result.firebaseSynced,
            type == 'User' && decision == AdminReportDecision.accept
                ? false
                : null,
          );
          expect(writes, 1);
        },
      );
    }
  }
  test('Accepting an already moderated target can omit effects', () async {
    final repo = repository(
      (_) async => jsonResponse(resolutionJson(effects: false)),
    );
    expect(
      (await repo.resolve(
        reportFixture(),
        moderatorId: moderator.id,
        decision: AdminReportDecision.accept,
        resolution: 'Motiu de resolució',
      )).report.state,
      AdminReportState.accepted,
    );
  });
  for (final error in {
    401: AdminModerationFailure.sessionExpired,
    403: AdminModerationFailure.forbidden,
    404: AdminModerationFailure.notFound,
    409: AdminModerationFailure.conflict,
    500: AdminModerationFailure.unexpected,
  }.entries) {
    test('Maps HTTP ${error.key} without retry', () async {
      var calls = 0;
      final repo = repository((_) async {
        calls++;
        return jsonResponse({'error': 'denied'}, error.key);
      });
      await expectLater(repo.getReport(8), throwsA(error.value));
      expect(calls, 1);
    });
  }
  test('R14 403 is an action error, not loss of admin access', () async {
    final repo = repository(
      (_) async => jsonResponse({
        'error': 'moderators cannot resolve reports against themselves or their events',
      }, 403),
    );
    await expectLater(
      repo.getReport(8),
      throwsA(AdminModerationFailure.ownReport),
    );
    expect(AdminModerationFailure.ownReport.rejectsAccess, isFalse);
  });
  test('Protected moderator error keeps the admin session', () async {
    final repo = repository(
      (_) async => jsonResponse({
        'error': 'moderators cannot deactivate other moderators',
      }, 403),
    );
    await expectLater(
      repo.getReport(8),
      throwsA(AdminModerationFailure.protectedModerator),
    );
  });
  for (final mutation in [
    'id',
    'target',
    'actor',
    'state',
    'resolution',
    'effect',
    'status',
  ]) {
    test('Rejects unconfirmed $mutation without repeating POST', () async {
      final json = resolutionJson();
      final report = json['report'] as Map<String, Object?>;
      switch (mutation) {
        case 'id':
          report['id'] = 9;
        case 'target':
          (report['reported-event'] as Map)['id'] = 99;
        case 'actor':
          report['resolved-by'] = adminPersonJson();
        case 'state':
          report['state'] = 'Rejected';
        case 'resolution':
          report['resolution'] = 'Other';
        case 'effect':
          (json['withdrawal'] as Map)['report-id'] = 99;
      }
      var writes = 0;
      final repo = repository((_) async {
        writes++;
        return jsonResponse(json, mutation == 'status' ? 201 : 200);
      });
      await expectLater(
        repo.resolve(
          reportFixture(),
          moderatorId: moderator.id,
          decision: AdminReportDecision.accept,
          resolution: 'Motiu de resolució',
        ),
        throwsA(AdminModerationFailure.invalidResponse),
      );
      expect(writes, 1);
    });
  }
  test(
    'Invalid inputs and self-report cannot obtain a token or send writes',
    () async {
      var calls = 0;
      final repo = repository((_) async {
        calls++;
        return jsonResponse({});
      });
      await expectLater(
        repo.getReports(const AdminReportFilter(), page: -1),
        throwsA(AdminModerationFailure.invalidInput),
      );
      for (final value in ['  ', 'x' * 1001]) {
        await expectLater(
          repo.resolve(
            reportFixture(),
            moderatorId: moderator.id,
            decision: AdminReportDecision.reject,
            resolution: value,
          ),
          throwsA(AdminModerationFailure.invalidInput),
        );
      }
      await expectLater(
        repo.resolve(
          reportFixture(owner: moderator.id),
          moderatorId: moderator.id,
          decision: AdminReportDecision.reject,
          resolution: 'Reason',
        ),
        throwsA(AdminModerationFailure.invalidInput),
      );
      expect(calls, 0);
    },
  );
  test('Token wait cannot send a POST after session changes', () async {
    var current = true;
    var calls = 0;
    final token = Completer<String?>();
    final repo = repository((_) async {
      calls++;
      return jsonResponse({});
    }, token: () => token.future);
    final task = repo.resolve(
      reportFixture(),
      moderatorId: moderator.id,
      decision: AdminReportDecision.reject,
      resolution: 'Reason',
      isCurrent: () => current,
    );
    final assertion = expectLater(task, throwsA(isA<AdminRequestCancelled>()));
    current = false;
    token.complete('old');
    await assertion;
    expect(calls, 0);
  });
  test(
    'A report response is discarded if its admin session expires in transit',
    () async {
      var current = true;
      final pending = Completer<http.Response>();
      final repo = repository((_) => pending.future);
      final task = repo.getReport(8, isCurrent: () => current);
      final assertion = expectLater(
        task,
        throwsA(isA<AdminRequestCancelled>()),
      );
      await Future<void>.delayed(Duration.zero);
      current = false;
      pending.complete(jsonResponse(reportJson()));
      await assertion;
    },
  );
}
