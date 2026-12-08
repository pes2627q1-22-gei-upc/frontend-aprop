import 'dart:convert';
import 'dart:async';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/admin/data/admin_event_json_mapper.dart';
import 'package:aprop/features/admin/data/http_admin_events_repository.dart';
import 'package:aprop/features/admin/models/admin_event.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/presentation/view_models/admin_backlog_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'admin_event_fakes.dart';
import 'admin_text_fakes.dart';

void main() {
  test(
    'maps text evidence in list, detail and confirmed mutation responses',
    () async {
      final requests = <http.Request>[];
      final api = ApiClient(
        baseUrl: Uri.parse('https://api.example.test/api'),
        client: MockClient((request) async {
          requests.add(request);
          Object body;
          if (request.method == 'POST') {
            body = textEventJson()..['review-status'] = 'Approved';
          } else if (request.url.path.endsWith('/unofficial')) {
            expect(request.url.queryParameters['flagged'], 'true');
            expect(request.url.queryParameters['status'], 'Pending');
            expect(request.headers['Authorization'], 'Bearer test-token');
            body = {
              'events': [textEventJson()],
              'total': 1,
              'pending-count': 1,
              'page-num': 0,
              'page-size': 20,
            };
          } else {
            body = adminDetailJson(event: textEventJson());
          }
          return http.Response(
            jsonEncode(body),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(api.close);
      final repo = HttpAdminEventsRepository(
        apiClient: api,
        idToken: () async => 'test-token',
      );
      final page = await repo.getEvents(
        const AdminEventFilter(alerts: AdminAlertFilter.flagged),
      );
      final detail = await repo.getEvent(42);
      final approved = await repo.approve(42);
      for (final event in [page.events.single, detail.event, approved]) {
        expect(event.textWarning, true);
        expect(event.textWarningReason, contains('Motiu de prova'));
        expect(event.textRiskScore, 0.8);
        expect(event.textCheckedAt, DateTime.utc(2026, 12, 8, 10));
        expect(event.hasCurrentTextAnalysis, true);
      }
      expect(requests.map((r) => r.method), ['GET', 'GET', 'POST']);
      expect(requests.last.url.path, '/api/admin/events/42/approve');
    },
  );
  test('the flag is server-owned; no client threshold decides warning', () {
    expect(textEvent(warning: false, score: 1).textWarning, false);
    expect(textEvent(warning: true, score: 0).textWarning, true);
  });
  test('older payloads remain readable without inventing evidence', () {
    final event = adminEventFromJson(adminEventJson(flagged: true));
    expect(event.textWarningReason, null);
    expect(event.textRiskScore, null);
    expect(event.textCheckedAt, null);
    expect(event.hasCurrentTextAnalysis, false);
  });
  test('editing may retain the prior flag/reason/score but invalidates analysis date', () {
    final event = textEvent(checked: false);
    expect(event.textWarning, true);
    expect(event.textWarningReason, isNotEmpty);
    expect(event.textRiskScore, 0.8);
    expect(event.hasCurrentTextAnalysis, false);
  });
  for (final score in [-0.01, 1.01, double.nan, double.infinity, '0.8']) {
    test('reject malformed risk score $score', () {
      expect(
        () => adminEventFromJson(textEventJson()..['text-risk-score'] = score),
        throwsFormatException,
      );
    });
  }
  test('reject malformed reason or analysis timestamp and incomplete current evidence', () {
    for (final changes in [
      {'text-warning-reason': 7},
      {'text-checked-at': 'not a timestamp'},
      {'text-checked-at': '2026-12-08'},
      {'text-risk-score': null},
    ]) {
      expect(
        () => adminEventFromJson({...textEventJson(), ...changes}),
        throwsFormatException,
      );
    }
    final missingFlag = textEventJson()..remove('text-warning');
    expect(() => adminEventFromJson(missingFlag), throwsFormatException);
  });
  test('null score is valid while unchecked; empty reason is not a fabricated detail', () {
    expect(textEvent(checked: false, score: null).textRiskScore, null);
    expect(textEvent(reason: '').textWarningReason, '');
  });
  test(
    'malformed current metadata is typed as invalid response by repository',
    () async {
      final api = ApiClient(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode(
              adminDetailJson(event: textEventJson()..['text-risk-score'] = -1),
            ),
            200,
            headers: {'content-type': 'application/json'},
          ),
        ),
      );
      addTearDown(api.close);
      final repo = HttpAdminEventsRepository(
        apiClient: api,
        idToken: () async => 'test',
      );
      await expectLater(
        repo.getEvent(42),
        throwsA(AdminModerationFailure.invalidResponse),
      );
    },
  );
  test('priority pagination preserves server order and does not create review writes', () async {
    final requests = <http.Request>[];
    final api = ApiClient(
      client: MockClient((r) async {
        requests.add(r);
        final page = int.parse(r.url.queryParameters['pageNum']!);
        return http.Response(
          jsonEncode({
            'events': page == 0
                ? [for (var i = 1; i <= 20; i++) textEventJson(id: i)]
                : [textEventJson(id: 21)],
            'total': 21,
            'pending-count': 21,
            'page-num': page,
            'page-size': 20,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    addTearDown(api.close);
    final vm = AdminBacklogViewModel(
      repository: HttpAdminEventsRepository(
        apiClient: api,
        idToken: () async => 'test',
      ),
    );
    addTearDown(vm.dispose);
    await vm.apply(const AdminEventFilter(alerts: AdminAlertFilter.flagged));
    await vm.loadMore();
    expect(vm.events.map((e) => e.id), List.generate(21, (i) => i + 1));
    expect(vm.events.every((e) => e.hasCurrentTextAnalysis), true);
    expect(
      requests.every(
        (r) => r.method == 'GET' && r.url.queryParameters['flagged'] == 'true',
      ),
      true,
    );
  });
  test(
    'late evidence cannot repopulate list after verified session ends',
    () async {
      final pending = Completer<AdminEventPage>();
      var current = true;
      final repo = FakeAdminEventsRepository()
        ..listResponse = (_, _) => pending.future;
      final vm = AdminBacklogViewModel(
        repository: repo,
        isSessionCurrent: () => current,
      );
      addTearDown(vm.dispose);
      final load = vm.apply(
        const AdminEventFilter(alerts: AdminAlertFilter.flagged),
      );
      current = false;
      pending.complete(
        AdminEventPage(
          events: [textEvent()],
          nextPage: null,
          pendingCount: 1,
          total: 1,
        ),
      );
      await load;
      expect(vm.events, isEmpty);
    },
  );
}
