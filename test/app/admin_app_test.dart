import 'dart:async';
import 'dart:convert';

import 'package:aprop/app/admin/admin_app.dart';
import 'package:aprop/app/admin/admin_bootstrap.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/core/theme/theme_mode_controller.dart';
import 'package:aprop/features/admin/data/http_admin_access_repository.dart';
import 'package:aprop/features/admin/models/admin_failure.dart';
import 'package:aprop/features/admin/models/admin_identity.dart';
import 'package:aprop/features/admin/models/admin_moderator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../features/admin/admin_fakes.dart';

void main() {
  late FakeAdminAuthRepository auth;
  late FakeAdminAccessRepository access;

  setUp(() {
    auth = FakeAdminAuthRepository();
    access = FakeAdminAccessRepository();
  });
  tearDown(() => auth.changes.close());

  AdminApp app({
    Locale locale = const Locale('ca'),
    ThemeMode mode = ThemeMode.light,
  }) {
    final language = LocaleController(initial: locale);
    final theme = ThemeModeController(initial: mode);
    addTearDown(language.dispose);
    addTearDown(theme.dispose);
    return AdminApp(
      authRepository: auth,
      accessRepository: access,
      localeController: language,
      themeModeController: theme,
    );
  }

  Future<void> desktop(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets(
    'login waits for a verified moderator, menu works, and logout removes it',
    (tester) async {
      await desktop(tester);
      final pending = Completer<AdminModerator>();
      access.response = () => pending.future;
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('Alertes'), findsNothing);
      expect(find.text('Crea un compte'), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('admin-email')),
        'mod@example.test',
      );
      await tester.enterText(
        find.byKey(const ValueKey('admin-password')),
        'test',
      );
      await tester.tap(find.byKey(const ValueKey('admin-sign-in')));
      await tester.pump();
      await tester.pump();
      expect(find.text('Comprovant l’accés'), findsOneWidget);
      expect(find.byKey(const ValueKey('admin-nav-alerts')), findsNothing);
      pending.complete(moderator);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('admin-section-alerts')),
        findsOneWidget,
      );
      for (final section in ['backlog', 'users', 'reports', 'alerts']) {
        await tester.tap(find.byKey(ValueKey('admin-nav-$section')));
        await tester.pumpAndSettle();
        expect(find.byKey(ValueKey('admin-section-$section')), findsOneWidget);
        expect(find.text('Funcionalitat pendent'), findsOneWidget);
      }
      await tester.tap(find.byKey(const ValueKey('admin-sign-out')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('admin-email')), findsOneWidget);
      expect(find.byKey(const ValueKey('admin-nav-alerts')), findsNothing);
    },
  );

  testWidgets(
    'revalidation preserves the chosen section only for the same moderator',
    (tester) async {
      await desktop(tester);
      auth.identity = moderatorIdentity;
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-nav-users')));
      await tester.pumpAndSettle();
      auth.emit(moderatorIdentity);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('admin-section-users')), findsOneWidget);
      access.response = () async => const AdminModerator(
        id: '22222222-2222-4333-8444-555555555555',
        username: 'other',
        name: '',
        email: 'other@example.test',
      );
      auth.emit(const AdminIdentity(uid: 'other', email: 'other@example.test'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('admin-section-alerts')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'HTTP 403 shows denied access; retry and account switching remain available',
    (tester) async {
      auth.identity = moderatorIdentity;
      access.response = () async => throw AdminFailure.forbidden;
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('403 · Accés denegat'), findsOneWidget);
      expect(find.byKey(const ValueKey('admin-nav-users')), findsNothing);
      access.response = null;
      await tester.tap(find.text('Tornar-ho a provar'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('admin-section-alerts')),
        findsOneWidget,
      );
    },
  );

  testWidgets('errors do not expose the menu and can recover', (tester) async {
    auth.identity = moderatorIdentity;
    access.response = () async => throw AdminFailure.network;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('No hem pogut verificar l’accés'), findsOneWidget);
    expect(find.byKey(const ValueKey('admin-nav-alerts')), findsNothing);
    access.response = null;
    await tester.tap(find.text('Tornar-ho a provar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin-section-alerts')), findsOneWidget);
  });

  testWidgets('session loss and browser resume remove stale moderator access', (
    tester,
  ) async {
    auth.identity = moderatorIdentity;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin-section-alerts')), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.byKey(const ValueKey('admin-section-alerts')), findsNothing);
    access.response = () async => throw AdminFailure.forbidden;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('403 · Accés denegat'), findsOneWidget);
    auth.emit(null);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin-email')), findsOneWidget);
  });

  testWidgets(
    'real HTTP adapter only authorizes the current session; navigation sends no writes',
    (tester) async {
      await desktop(tester);
      final requests = <http.Request>[];
      var status = 200;
      final api = ApiClient(
        baseUrl: Uri.parse('https://api.example.test'),
        client: MockClient((request) async {
          requests.add(request);
          expect(request.method, 'GET');
          expect(request.url.path, '/admin/me');
          expect(
            request.headers['Authorization'],
            'Bearer test-token-firebase-moderator',
          );
          return http.Response(
            jsonEncode(
              status == 200
                  ? moderatorJson()
                  : {'error': 'admin role required'},
            ),
            status,
          );
        }),
      );
      addTearDown(api.close);
      final language = LocaleController();
      final theme = ThemeModeController();
      addTearDown(language.dispose);
      addTearDown(theme.dispose);
      await tester.pumpWidget(
        AdminApp(
          authRepository: auth,
          accessRepository: HttpAdminAccessRepository(
            apiClient: api,
            idToken: auth.currentIdToken,
          ),
          localeController: language,
          themeModeController: theme,
        ),
      );
      await tester.pumpAndSettle();
      expect(requests, isEmpty);
      await tester.tap(find.byKey(const ValueKey('admin-google-sign-in')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('admin-section-alerts')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('admin-nav-reports')));
      await tester.pumpAndSettle();
      expect(requests, hasLength(1));
      status = 403;
      auth.emit(moderatorIdentity);
      await tester.pumpAndSettle();
      expect(find.text('403 · Accés denegat'), findsOneWidget);
      expect(find.byKey(const ValueKey('admin-section-reports')), findsNothing);
      expect(requests, hasLength(2));
    },
  );

  for (final language in ['ca', 'es', 'en']) {
    for (final dark in [false, true]) {
      testWidgets(
        '$language ${dark ? "dark" : "light"} at 320px with large text: login, 403 and responsive menu',
        (tester) async {
          tester.view.physicalSize = const Size(320, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(
            app(
              locale: Locale(language),
              mode: dark ? ThemeMode.dark : ThemeMode.light,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          access.response = () async => throw AdminFailure.forbidden;
          auth.emit(moderatorIdentity);
          await tester.pumpAndSettle();
          expect(find.textContaining('403'), findsOneWidget);
          expect(tester.takeException(), isNull);
          access.response = null;
          auth.emit(moderatorIdentity);
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('admin-section-alerts')),
            findsOneWidget,
          );
          await tester.tap(find.byType(DrawerButton));
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('admin-nav-reports')),
            240,
            scrollable: find
                .descendant(
                  of: find.byType(Drawer),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await tester.tap(find.byKey(const ValueKey('admin-nav-reports')));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('admin-section-reports')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'failed bootstrap shows a retry; retry cannot bypass authorization',
    (tester) async {
      var attempts = 0;
      var closed = 0;
      final language = LocaleController();
      final theme = ThemeModeController();
      addTearDown(language.dispose);
      addTearDown(theme.dispose);
      await tester.pumpWidget(
        AdminBootstrap(
          load: () async {
            if (++attempts == 1) {
              throw StateError('private initialization error');
            }
            return AdminDependencies(
              authRepository: auth,
              accessRepository: access,
              localeController: language,
              themeModeController: theme,
              close: () => closed++,
            );
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No s’ha pogut iniciar el panell'), findsOneWidget);
      await tester.tap(find.text('Tornar-ho a provar'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('admin-email')), findsOneWidget);
      expect(access.calls, 0);
      await tester.pumpWidget(const SizedBox());
      expect(closed, 1);
    },
  );
}
