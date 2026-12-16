import 'dart:async';
import 'dart:convert';

import 'package:aprop/app/admin/admin_app.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/core/theme/theme_mode_controller.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/admin/data/http_admin_events_repository.dart';
import 'package:aprop/features/admin/data/http_admin_users_repository.dart';
import 'package:aprop/features/admin/models/admin_identity.dart';
import 'package:aprop/features/admin/models/admin_moderator.dart';
import 'package:aprop/features/admin/models/admin_failure.dart';
import 'package:aprop/features/admin/presentation/screens/admin_user_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../features/admin/admin_event_fakes.dart';
import '../features/admin/admin_fakes.dart';
import '../features/admin/admin_user_fakes.dart';

void main() {
  Future<void> size(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> pump(
    WidgetTester tester,
    FakeAdminAuthRepository auth,
    FakeAdminAccessRepository access,
    HttpAdminUsersRepository users, {
    HttpAdminEventsRepository? events,
  }) async {
    final locale = LocaleController();
    final theme = ThemeModeController();
    addTearDown(locale.dispose);
    addTearDown(theme.dispose);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      AdminApp(
        authRepository: auth,
        accessRepository: access,
        usersRepository: users,
        eventsRepository: events,
        localeController: locale,
        themeModeController: theme,
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final ambiguous in [false, true]) {
    testWidgets(
      'deactivation/reactivation reload users and backlog (ambiguous response: $ambiguous)',
      (tester) async {
        await size(tester);
        final auth = FakeAdminAuthRepository()..identity = moderatorIdentity;
        var deactivated = false;
        final writes = <String>[];
        var eventReads = 0;
        final api = ApiClient(
          baseUrl: Uri.parse('https://api.example.test'),
          client: MockClient((request) async {
            expect(request.headers['Authorization'], 'Bearer verified-token');
            Object body;
            final path = request.url.path;
            if (request.method == 'POST') {
              writes.add(path);
              deactivated = path.endsWith('/deactivate');
              if (deactivated) {
                expect(jsonDecode(request.body), {
                  'reason': 'Motiu justificat',
                });
              }
              body = ambiguous && deactivated
                  ? {'saved': true}
                  : mutationJson(deactivate: deactivated);
            } else if (path == '/admin/users') {
              body = {
                'users': [
                  adminUserJson(state: deactivated ? 'Deactivated' : 'Active'),
                ],
                'total': 1,
                'page-num': 0,
                'page-size': 20,
              };
            } else if (path == '/admin/users/$creatorId') {
              body = adminUserDetailJson(
                state: deactivated ? 'Deactivated' : 'Active',
              );
            } else if (path == '/admin/events/unofficial') {
              eventReads++;
              body = {
                'events': deactivated ? [] : [adminEventJson()],
                'total': deactivated ? 0 : 1,
                'pending-count': deactivated ? 0 : 1,
                'page-num': 0,
                'page-size': 20,
              };
            } else if (path == '/admin/events/42') {
              body = adminDetailJson();
            } else {
              fail('Unexpected ${request.method} $path');
            }
            return http.Response(
              jsonEncode(body),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }),
        );
        addTearDown(api.close);
        final users = HttpAdminUsersRepository(
          apiClient: api,
          idToken: () async => 'verified-token',
        );
        final events = HttpAdminEventsRepository(
          apiClient: api,
          idToken: () async => 'verified-token',
        );
        await pump(
          tester,
          auth,
          FakeAdminAccessRepository(),
          users,
          events: events,
        );
        await tap(tester, 'admin-nav-backlog');
        await tap(tester, 'admin-event-42');
        await tap(tester, 'admin-nav-users');
        await tester.enterText(
          find.byKey(const ValueKey('admin-users-query')),
          'Laia',
        );
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        await tap(tester, 'admin-user-$creatorId');
        await tap(tester, 'admin-deactivate');
        await tester.enterText(
          find.byKey(const ValueKey('admin-user-reason')),
          ' Motiu justificat ',
        );
        await tap(tester, 'admin-user-confirm');
        if (ambiguous) {
          expect(
            find.byKey(const ValueKey('admin-user-error')),
            findsOneWidget,
          );
          final retry = find.text('Actualitzar');
          await tester.ensureVisible(retry);
          await tester.tap(retry);
          await tester.pumpAndSettle();
        }
        expect(find.byKey(const ValueKey('admin-reactivate')), findsOneWidget);
        expect(writes, ['/admin/users/$creatorId/deactivate']);
        await tap(tester, 'admin-nav-backlog');
        expect(find.text('Denúncies de l’activitat'), findsNothing);
        expect(find.byKey(const ValueKey('admin-event-42')), findsNothing);
        expect(eventReads, 2);
        await tap(tester, 'admin-nav-users');
        expect(find.byKey(const ValueKey('admin-reactivate')), findsOneWidget);
        await tap(tester, 'admin-reactivate');
        await tap(tester, 'admin-user-confirm');
        expect(writes, [
          '/admin/users/$creatorId/deactivate',
          '/admin/users/$creatorId/reactivate',
        ]);
        await tap(tester, 'admin-users-back');
        expect(
          tester
              .widget<TextField>(
                find.byKey(const ValueKey('admin-users-query')),
              )
              .controller!
              .text,
          'Laia',
        );
        await tap(tester, 'admin-nav-backlog');
        expect(find.byKey(const ValueKey('admin-event-42')), findsOneWidget);
        expect(eventReads, 3);
      },
    );
  }
  for (final scenario in [
    'logout',
    'account-switch',
    'same-account-recheck',
    'expired-token',
  ]) {
    testWidgets(
      '$scenario while obtaining token cannot deactivate under old session',
      (tester) async {
        await size(tester);
        final auth = FakeAdminAuthRepository()..identity = moderatorIdentity;
        final access = FakeAdminAccessRepository();
        var writes = 0;
        var delay = false;
        final token = Completer<String?>();
        final api = ApiClient(
          baseUrl: Uri.parse('https://api.example.test'),
          client: MockClient((request) async {
            if (request.method == 'POST') writes++;
            return http.Response(
              jsonEncode(
                request.url.path == '/admin/users'
                    ? {
                        'users': [adminUserJson()],
                        'total': 1,
                        'page-num': 0,
                        'page-size': 20,
                      }
                    : adminUserDetailJson(),
              ),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }),
        );
        addTearDown(api.close);
        final repo = HttpAdminUsersRepository(
          apiClient: api,
          idToken: () async => delay ? token.future : 'verified-token',
        );
        await pump(tester, auth, access, repo);
        await tap(tester, 'admin-nav-users');
        await tap(tester, 'admin-user-$creatorId');
        await tap(tester, 'admin-deactivate');
        await tester.enterText(
          find.byKey(const ValueKey('admin-user-reason')),
          'Motiu',
        );
        delay = true;
        await tester.tap(find.byKey(const ValueKey('admin-user-confirm')));
        await tester.pump();
        if (scenario == 'logout') {
          auth.emit(null);
        }
        if (scenario == 'account-switch') {
          access.response = () async => const AdminModerator(
            id: 'bbbbbbbb-1111-4222-8333-cccccccccccc',
            username: 'other',
            name: 'Other moderator',
            email: 'other@example.test',
          );
          auth.emit(
            const AdminIdentity(
              uid: 'second-account',
              email: 'other@example.test',
            ),
          );
        }
        if (scenario == 'same-account-recheck') {
          auth.emit(moderatorIdentity);
        }
        if (scenario == 'expired-token') {
          token.completeError(AdminFailure.sessionExpired);
        } else {
          await tester.pump();
          token.complete('old-token');
        }
        await tester.pumpAndSettle();
        expect(writes, 0);
        expect(find.byKey(const ValueKey('admin-deactivate')), findsNothing);
        expect(find.byType(AdminUserDetailsScreen), findsNothing);
        if (scenario != 'same-account-recheck') {
          expect(find.text('laia@example.test'), findsNothing);
        } else {
          expect(
            find.byKey(const ValueKey('admin-users-query')),
            findsOneWidget,
          );
        }
      },
    );
  }
  testWidgets(
    '403 removes privileged users screen without an authorization loop',
    (tester) async {
      await size(tester);
      final auth = FakeAdminAuthRepository()..identity = moderatorIdentity;
      final access = FakeAdminAccessRepository();
      final api = ApiClient(
        baseUrl: Uri.parse('https://api.example.test'),
        client: MockClient(
          (_) async => http.Response('{"error":"role removed"}', 403),
        ),
      );
      addTearDown(api.close);
      await pump(
        tester,
        auth,
        access,
        HttpAdminUsersRepository(apiClient: api, idToken: () async => 'token'),
      );
      await tap(tester, 'admin-nav-users');
      expect(find.text('403 · Accés denegat'), findsOneWidget);
      expect(find.byKey(const ValueKey('admin-users-query')), findsNothing);
      expect(access.calls, 1);
    },
  );
}
