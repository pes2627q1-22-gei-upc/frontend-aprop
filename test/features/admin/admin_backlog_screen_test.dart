import 'dart:async';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/admin/models/admin_event.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/presentation/screens/admin_backlog_screen.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'admin_event_fakes.dart';
import 'admin_fakes.dart';

void main() {
  late FakeAdminEventsRepository repository;
  setUp(() => repository = FakeAdminEventsRepository());

  Widget app({
    Locale locale = const Locale('ca'),
    double scale = 1,
    ThemeMode mode = ThemeMode.light,
    void Function(AdminModerationFailure)? rejected,
  }) => MaterialApp(
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: mode,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: AdminBacklogScreen(
      repository: repository,
      moderatorId: moderator.id,
      onAccessRejected: rejected ?? (_) {},
    ),
  );

  Future<void> size(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tap(tester, 'admin-event-42');
  }

  testWidgets('search and detail navigation preserve filters and loaded list', (
    tester,
  ) async {
    await size(tester, const Size(1200, 1000));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('admin-backlog-query')),
      'Teatre',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(repository.filters.last.query, 'Teatre');
    final calls = repository.pages.length;
    await tap(tester, 'admin-event-42');
    expect(find.text('Denúncies de l’activitat'), findsOneWidget);
    expect(find.text('laia@example.test'), findsOneWidget);
    expect(find.text('Motiu de prova.'), findsOneWidget);
    await tap(tester, 'admin-backlog-back');
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('admin-backlog-query')))
          .controller!
          .text,
      'Teatre',
    );
    expect(repository.pages, hasLength(calls));
  });

  testWidgets('loading, empty and retriable errors are presented', (
    tester,
  ) async {
    final pending = Completer<AdminEventPage>();
    repository.listResponse = (_, _) => pending.future;
    await tester.pumpWidget(app());
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(
      AdminEventPage(events: [], nextPage: null, pendingCount: 0, total: 0),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('No hi ha activitats amb aquests filtres.'),
      findsOneWidget,
    );
    repository.listResponse = (_, _) async =>
        throw AdminModerationFailure.network;
    await tester.tap(find.text('Actualitzar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin-backlog-error')), findsOneWidget);
    repository.listResponse = null;
    await tester.tap(find.text('Tornar-ho a provar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin-event-42')), findsOneWidget);
  });

  testWidgets('filters apply backend status and alert selection immediately', (
    tester,
  ) async {
    await size(tester, const Size(1200, 1000));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin-backlog-status')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Revisades').last);
    await tester.pumpAndSettle();
    expect(repository.filters.last.status, AdminReviewStatus.approved);
    await tester.tap(find.byKey(const ValueKey('admin-backlog-alerts')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sense alertes').last);
    await tester.pumpAndSettle();
    expect(repository.filters.last.alerts, AdminAlertFilter.unflagged);
  });

  testWidgets(
    'withdraw cancel and invalid reason send nothing; confirmation sends once',
    (tester) async {
      await size(tester, const Size(1200, 1000));
      await open(tester);
      await tap(tester, 'admin-withdraw');
      await tester.tap(find.text('Cancel·la'));
      await tester.pumpAndSettle();
      expect(repository.withdrawCalls, 0);
      await tap(tester, 'admin-withdraw');
      await tap(tester, 'admin-withdraw-confirm');
      expect(
        find.text('Escriu un motiu d’entre 1 i 1000 caràcters.'),
        findsOneWidget,
      );
      expect(repository.withdrawCalls, 0);
      await tester.enterText(
        find.byKey(const ValueKey('admin-withdraw-reason')),
        ' Motiu justificat ',
      );
      await tap(tester, 'admin-withdraw-confirm');
      expect(repository.submittedReason, 'Motiu justificat');
      expect(repository.withdrawCalls, 1);
      expect(find.text('Retirada per moderació'), findsOneWidget);
      expect(
        tester
            .widget<OutlinedButton>(
              find.byKey(const ValueKey('admin-withdraw')),
            )
            .onPressed,
        isNull,
      );
      await tap(tester, 'admin-backlog-back');
      expect(find.byKey(const ValueKey('admin-event-42')), findsNothing);
    },
  );

  testWidgets(
    'approval updates detail and removes the event from the pending list',
    (tester) async {
      await size(tester, const Size(1200, 1000));
      await open(tester);
      await tap(tester, 'admin-approve');
      expect(repository.approveCalls, 1);
      expect(find.text('Revisada'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('admin-approve')))
            .onPressed,
        isNull,
      );
      await tap(tester, 'admin-backlog-back');
      expect(find.byKey(const ValueKey('admin-event-42')), findsNothing);
    },
  );

  testWidgets(
    'own-event controls are disabled and access rejection is propagated',
    (tester) async {
      repository.current = eventFixture(creator: moderator.id);
      await open(tester);
      expect(
        find.text('No pots aprovar ni retirar una activitat creada per tu.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('admin-approve')))
            .onPressed,
        isNull,
      );
      await tester.pumpWidget(const SizedBox());
      repository.listResponse = (_, _) async =>
          throw AdminModerationFailure.forbidden;
      final failures = <AdminModerationFailure>[];
      await tester.pumpWidget(app(rejected: failures.add));
      await tester.pumpAndSettle();
      expect(failures, [AdminModerationFailure.forbidden]);
    },
  );

  for (final lang in ['ca', 'es', 'en']) {
    testWidgets('320px and large text are usable in $lang, light/dark', (
      tester,
    ) async {
      await size(tester, const Size(320, 844));
      await tester.pumpWidget(
        app(
          locale: Locale(lang),
          scale: 2,
          mode: lang == 'en' ? ThemeMode.dark : ThemeMode.light,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tap(tester, 'admin-event-42');
      expect(tester.takeException(), isNull);
      await tap(tester, 'admin-withdraw');
      expect(tester.takeException(), isNull);
    });
  }
}
