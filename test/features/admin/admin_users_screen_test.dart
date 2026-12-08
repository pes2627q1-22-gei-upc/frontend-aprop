import 'dart:async';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/admin/models/admin_user.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/presentation/screens/admin_users_screen.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'admin_event_fakes.dart';
import 'admin_fakes.dart';
import 'admin_user_fakes.dart';

void main() {
  late FakeAdminUsersRepository repo;
  setUp(() => repo = FakeAdminUsersRepository());
  Widget app({
    Locale locale = const Locale('ca'),
    double scale = 1,
    ThemeMode mode = ThemeMode.light,
    void Function(AdminModerationFailure)? rejected,
    VoidCallback? changed,
  }) => MaterialApp(
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: mode,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: AdminUsersScreen(
      repository: repo,
      moderatorId: moderator.id,
      onAccessRejected: rejected ?? (_) {},
      onModerationChanged: changed ?? () {},
      eventsRepository: FakeAdminEventsRepository(),
    ),
  );
  Future<void> size(WidgetTester tester, Size value) async {
    tester.view.physicalSize = value;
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

  Future<void> open(WidgetTester tester, {VoidCallback? changed}) async {
    await size(tester, const Size(1200, 1000));
    await tester.pumpWidget(app(changed: changed));
    await tester.pumpAndSettle();
    await tap(tester, 'admin-user-$creatorId');
  }

  testWidgets('search and detail preserve filter and loaded list on return', (
    tester,
  ) async {
    await size(tester, const Size(1200, 1000));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('admin-users-query')),
      'Laia',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Amb denúncies pendents'));
    await tester.pumpAndSettle();
    final calls = repo.pages.length;
    await tap(tester, 'admin-user-$creatorId');
    expect(find.text('Motiu de prova.'), findsOneWidget);
    expect(find.byKey(const ValueKey('admin-deactivate')), findsOneWidget);
    await tap(tester, 'admin-users-back');
    expect(repo.filters.last.query, 'Laia');
    expect(repo.filters.last.onlyReported, true);
    expect(repo.pages, hasLength(calls));
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('admin-users-query')))
          .controller!
          .text,
      'Laia',
    );
  });
  testWidgets('loading, empty and retriable errors are distinct', (
    tester,
  ) async {
    final pending = Completer<AdminUserPage>();
    repo.listResponse = (_, _) => pending.future;
    await tester.pumpWidget(app());
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.completeError(AdminModerationFailure.network);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin-user-error')), findsOneWidget);
    expect(find.text('No hi ha usuaris amb aquests filtres.'), findsNothing);
    repo.listResponse = (_, _) async =>
        AdminUserPage(users: [], total: 0, nextPage: null);
    await tester.tap(find.text('Actualitzar').last);
    await tester.pumpAndSettle();
    expect(find.text('No hi ha usuaris amb aquests filtres.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
  testWidgets(
    'deactivate requires valid reason and confirmation; reactivation also confirms',
    (tester) async {
      var changes = 0;
      await open(tester, changed: () => changes++);
      await tap(tester, 'admin-deactivate');
      await tester.tap(find.text('Cancel·la'));
      await tester.pumpAndSettle();
      expect(repo.deactivateCalls, 0);
      await tap(tester, 'admin-deactivate');
      await tap(tester, 'admin-user-confirm');
      expect(repo.deactivateCalls, 0);
      expect(
        find.text('Escriu un motiu d’entre 1 i 1000 caràcters.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('admin-user-reason')),
        ' Motiu correcte ',
      );
      await tap(tester, 'admin-user-confirm');
      expect(repo.deactivateCalls, 1);
      expect(repo.submittedReason, 'Motiu correcte');
      expect(changes, 1);
      expect(find.byKey(const ValueKey('admin-reactivate')), findsOneWidget);
      await tap(tester, 'admin-reactivate');
      await tester.tap(find.text('Cancel·la'));
      await tester.pumpAndSettle();
      expect(repo.reactivateCalls, 0);
      await tap(tester, 'admin-reactivate');
      await tap(tester, 'admin-user-confirm');
      expect(repo.reactivateCalls, 1);
      expect(changes, 2);
      expect(find.byKey(const ValueKey('admin-deactivate')), findsOneWidget);
    },
  );
  testWidgets(
    'confirmed database change displays unsynchronized Firebase warning',
    (tester) async {
      repo.actionResponse = () async {
        repo.current = userFixture(state: 'Deactivated');
        return AdminUserActionResult(
          user: repo.current,
          affectedEvents: 2,
          firebaseSynced: false,
        );
      };
      await open(tester);
      await tap(tester, 'admin-deactivate');
      await tester.enterText(
        find.byKey(const ValueKey('admin-user-reason')),
        'Motiu',
      );
      await tap(tester, 'admin-user-confirm');
      expect(find.textContaining('no s’ha pogut sincronitzar'), findsOneWidget);
      expect(repo.deactivateCalls, 1);
    },
  );
  testWidgets('self and other moderator action stays disabled', (tester) async {
    for (final user in [
      userFixture(id: moderator.id),
      userFixture(isAdmin: true),
    ]) {
      repo.current = user;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tap(tester, 'admin-user-${user.id}');
      expect(
        tester
            .widget<OutlinedButton>(
              find.byKey(const ValueKey('admin-deactivate')),
            )
            .onPressed,
        isNull,
      );
    }
    expect(repo.deactivateCalls, 0);
  });
  testWidgets('user event opens full admin detail and returns to same user', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'admin-user-event-42');
    expect(find.text('Denúncies de l’activitat'), findsOneWidget);
    await tap(tester, 'admin-backlog-back');
    expect(find.byKey(const ValueKey('admin-deactivate')), findsOneWidget);
    expect(repo.detailCalls, 2);
  });
  testWidgets('role rejection propagates to session gate', (tester) async {
    AdminModerationFailure? rejection;
    repo.listResponse = (_, _) async => throw AdminModerationFailure.forbidden;
    await tester.pumpWidget(app(rejected: (f) => rejection = f));
    await tester.pumpAndSettle();
    expect(rejection, AdminModerationFailure.forbidden);
  });
  for (final lang in ['ca', 'es', 'en']) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        '$lang $mode at 320px and 2x text does not overflow list/detail/dialog',
        (tester) async {
          await size(tester, const Size(320, 844));
          await tester.pumpWidget(
            app(locale: Locale(lang), mode: mode, scale: 2),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tap(tester, 'admin-user-$creatorId');
          expect(tester.takeException(), isNull);
          await tap(tester, 'admin-deactivate');
          expect(tester.takeException(), isNull);
          expect(
            find.byKey(const ValueKey('admin-user-reason')),
            findsOneWidget,
          );
        },
      );
    }
  }
  testWidgets('missing user shows retry without actions', (tester) async {
    repo.detailResponse = (_) async => throw AdminModerationFailure.notFound;
    await open(tester);
    expect(find.text('Aquest usuari ja no està disponible.'), findsOneWidget);
    expect(find.byKey(const ValueKey('admin-deactivate')), findsNothing);
  });
  testWidgets('large related history is labelled as partial', (tester) async {
    final original = userFixture();
    repo.current = AdminUser(
      person: original.person,
      state: original.state,
      isAdmin: false,
      registeredAt: original.registeredAt,
      pendingReports: 1,
      acceptedReports: 0,
      unofficialEvents: 60,
    );
    await open(tester);
    expect(find.textContaining('com a màxim 50'), findsOneWidget);
  });
}
