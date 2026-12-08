import 'dart:async';
import 'dart:convert';

import 'package:aprop/app/admin/admin_app.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/core/theme/theme_mode_controller.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/admin/data/http_admin_events_repository.dart';
import 'package:aprop/features/admin/models/admin_identity.dart';
import 'package:aprop/features/admin/models/admin_moderator.dart';
import 'package:aprop/features/admin/models/admin_failure.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../features/admin/admin_event_fakes.dart';
import '../features/admin/admin_fakes.dart';

void main() {
  for (final scenario in [
    'logout',
    'account-switch',
    'same-account-recheck',
    'expired-token',
  ]) {
    testWidgets(
      '$scenario while refreshing a token cannot moderate under a stale session',
      (tester) async {
        tester.view.physicalSize = const Size(1400, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final auth = FakeAdminAuthRepository()..identity = moderatorIdentity;
        final access = FakeAdminAccessRepository();
        final locale = LocaleController();
        final theme = ThemeModeController();
        addTearDown(auth.changes.close);
        addTearDown(locale.dispose);
        addTearDown(theme.dispose);
        var postCalls = 0;
        var delayToken = false;
        final pendingToken = Completer<String?>();
        final api = ApiClient(
          baseUrl: Uri.parse('https://api.example.test'),
          client: MockClient((request) async {
            if (request.method == 'POST') postCalls++;
            final body = request.url.path.endsWith('/unofficial')
                ? {
                    'events': [adminEventJson()],
                    'total': 1,
                    'pending-count': 1,
                    'page-num': 0,
                    'page-size': 20,
                  }
                : adminDetailJson();
            return http.Response(
              jsonEncode(body),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }),
        );
        addTearDown(api.close);
        final repository = HttpAdminEventsRepository(
          apiClient: api,
          idToken: () async {
            if (!delayToken) return 'first-session-token';
            return pendingToken.future;
          },
        );
        await tester.pumpWidget(
          AdminApp(
            authRepository: auth,
            accessRepository: access,
            eventsRepository: repository,
            localeController: locale,
            themeModeController: theme,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('admin-nav-backlog')));
        await tester.pumpAndSettle();
        final row = find.byKey(const ValueKey('admin-event-42'));
        expect(
          row,
          findsOneWidget,
          reason: tester
              .widgetList<Text>(find.byType(Text))
              .map((w) => w.data)
              .join(' | '),
        );
        await tester.ensureVisible(row);
        await tester.tap(row);
        await tester.pumpAndSettle();
        delayToken = true;
        final approve = find.byKey(const ValueKey('admin-approve'));
        await tester.ensureVisible(approve);
        await tester.tap(approve);
        await tester.pump();
        if (scenario == 'logout') {
          auth.emit(null);
        } else if (scenario == 'account-switch') {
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
          pendingToken.completeError(AdminFailure.sessionExpired);
        } else {
          await tester.pump();
          pendingToken.complete('first-session-token');
        }
        await tester.pumpAndSettle();
        expect(postCalls, 0);
        expect(find.text('laia@example.test'), findsNothing);
        expect(find.byKey(const ValueKey('admin-approve')), findsNothing);
        if (scenario == 'account-switch') {
          expect(find.text('Other moderator'), findsOneWidget);
        }
      },
    );
  }
  testWidgets(
    'verified shell preserves backlog detail across sections, logout clears it',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final auth = FakeAdminAuthRepository()..identity = moderatorIdentity;
      final access = FakeAdminAccessRepository();
      final events = FakeAdminEventsRepository();
      final locale = LocaleController();
      final theme = ThemeModeController();
      addTearDown(auth.changes.close);
      addTearDown(locale.dispose);
      addTearDown(theme.dispose);
      await tester.pumpWidget(
        AdminApp(
          authRepository: auth,
          accessRepository: access,
          eventsRepository: events,
          localeController: locale,
          themeModeController: theme,
        ),
      );
      await tester.pumpAndSettle();
      expect(events.pages, isEmpty);
      await tester.tap(find.byKey(const ValueKey('admin-nav-backlog')));
      await tester.pumpAndSettle();
      final row = find.byKey(const ValueKey('admin-event-42'));
      await tester.ensureVisible(row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-nav-users')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-nav-backlog')));
      await tester.pumpAndSettle();
      expect(find.text('Denúncies de l’activitat'), findsOneWidget);
      expect(events.detailCalls, 1);
      await tester.tap(find.byKey(const ValueKey('admin-sign-out')));
      await tester.pumpAndSettle();
      expect(find.text('Denúncies de l’activitat'), findsNothing);
      expect(find.byKey(const ValueKey('admin-sign-in')), findsOneWidget);
    },
  );

  testWidgets(
    'API role rejection gates privileged content without an authorization loop',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final auth = FakeAdminAuthRepository()..identity = moderatorIdentity;
      final access = FakeAdminAccessRepository();
      final events = FakeAdminEventsRepository()
        ..listResponse = (_, _) async => throw AdminModerationFailure.forbidden;
      final locale = LocaleController();
      final theme = ThemeModeController();
      addTearDown(auth.changes.close);
      addTearDown(locale.dispose);
      addTearDown(theme.dispose);
      await tester.pumpWidget(
        AdminApp(
          authRepository: auth,
          accessRepository: access,
          eventsRepository: events,
          localeController: locale,
          themeModeController: theme,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-nav-backlog')));
      await tester.pumpAndSettle();
      expect(find.text('403 · Accés denegat'), findsOneWidget);
      expect(find.byKey(const ValueKey('admin-nav-backlog')), findsNothing);
      expect(access.calls, 1);
    },
  );
}
