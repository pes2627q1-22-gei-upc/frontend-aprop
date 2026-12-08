import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/admin/data/http_admin_reports_repository.dart';

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/admin/models/admin_report.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/presentation/screens/admin_reports_screen.dart';
import 'package:aprop/features/admin/presentation/screens/admin_report_details_screen.dart';
import 'package:aprop/features/admin/presentation/screens/admin_shell_screen.dart';
import 'package:aprop/features/admin/presentation/screens/admin_session_screen.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'admin_fakes.dart';
import 'admin_event_fakes.dart';
import 'admin_user_fakes.dart';
import 'admin_report_fakes.dart';

void main() {
  setUpAll(() async {
    for (final entry in {
      'Roboto': Platform.environment['APROP_CAPTURE_FONT'],
      'MaterialIcons': Platform.environment['APROP_CAPTURE_ICONS'],
    }.entries) {
      if (entry.value case final path?) {
        final font = FontLoader(entry.key)
          ..addFont(
            Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
          );
        await font.load();
      }
    }
  });
  late FakeAdminReportsRepository repo;
  late FakeAdminEventsRepository events;
  late FakeAdminUsersRepository users;
  var changes = 0;
  var rejected = 0;
  var active = true;
  var session = true;
  setUp(() {
    repo = FakeAdminReportsRepository();
    events = FakeAdminEventsRepository();
    users = FakeAdminUsersRepository();
    changes = 0;
    rejected = 0;
    active = true;
    session = true;
  });
  Widget reports({int revision = 0}) => AdminReportsScreen(
    repository: repo,
    moderatorId: moderator.id,
    onAccessRejected: (_) => rejected++,
    onModerationChanged: () => changes++,
    isSessionCurrent: () => session,
    isActive: active,
    refreshVersion: revision,
    eventsRepository: events,
    usersRepository: users,
  );
  Widget app(
    Widget child, {
    String locale = 'ca',
    bool dark = false,
    double scale = 1,
  }) => MaterialApp(
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: Locale(locale),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: RepaintBoundary(key: const ValueKey('reports-capture'), child: child),
  );
  Future<void> size(WidgetTester tester, {double width = 1200}) async {
    tester.view.physicalSize = Size(width, 1000);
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

  Future<void> open(WidgetTester tester) async => tap(tester, 'admin-report-8');
  Future<void> confirm(WidgetTester tester, {bool accept = true}) async {
    await tap(tester, accept ? 'admin-report-accept' : 'admin-report-reject');
    await tester.enterText(
      find.byKey(const ValueKey('admin-report-resolution')),
      'Motiu de resolució',
    );
    await tap(tester, 'admin-report-confirm');
  }

  testWidgets(
    'List, type/state filters and empty state use actual query selection',
    (tester) async {
      await size(tester);
      repo.onPage = (filter, page) async => AdminReportPage(
        reports: filter.type == AdminReportType.user ? [] : [repo.report],
        total: filter.type == AdminReportType.user ? 0 : 1,
        nextPage: null,
      );
      await tester.pumpWidget(app(reports()));
      await tester.pumpAndSettle();
      expect(find.text('Denúncies en total: 1'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('admin-report-type-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usuaris').last);
      await tester.pumpAndSettle();
      expect(repo.filters.last.type, AdminReportType.user);
      expect(
        find.text('No hi ha denúncies amb aquests filtres.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('admin-report-state-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Acceptada').last);
      await tester.pumpAndSettle();
      expect(repo.filters.last.state, AdminReportState.accepted);
    },
  );
  testWidgets('Loading/error/retry are distinct from an empty inbox', (
    tester,
  ) async {
    final pending = Completer<AdminReportPage>();
    repo.onPage = (_, _) => pending.future;
    await size(tester);
    await tester.pumpWidget(app(reports()));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    pending.completeError(AdminModerationFailure.network);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin-report-error')), findsOneWidget);
    expect(find.text('No hi ha denúncies amb aquests filtres.'), findsNothing);
    repo.onPage = null;
    await tap(tester, 'admin-reports-refresh');
    expect(find.byKey(const ValueKey('admin-report-8')), findsOneWidget);
  });
  testWidgets('Opening and returning preserves list/filter state', (
    tester,
  ) async {
    await size(tester);
    await tester.pumpWidget(app(reports()));
    await tester.pumpAndSettle();
    await open(tester);
    expect(find.byType(AdminReportDetailsScreen), findsOneWidget);
    expect(find.text('Motiu de la denúncia.'), findsOneWidget);
    await tap(tester, 'admin-report-back');
    expect(repo.pages.length, 1);
    expect(find.byKey(const ValueKey('admin-report-8')), findsOneWidget);
  });
  testWidgets(
    'Accept explains withdrawal and only confirms after required valid reason',
    (tester) async {
      await size(tester);
      await tester.pumpWidget(app(reports()));
      await tester.pumpAndSettle();
      await open(tester);
      await tap(tester, 'admin-report-accept');
      expect(
        find.text('Acceptar la denúncia deixarà aquesta activitat retirada.'),
        findsOneWidget,
      );
      await tap(tester, 'admin-report-confirm');
      expect(repo.decisions, isEmpty);
      expect(
        find.text('Escriu un motiu d’entre 1 i 1000 caràcters.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('admin-report-resolution')),
        'x' * 1001,
      );
      await tap(tester, 'admin-report-confirm');
      expect(repo.decisions, isEmpty);
      await tester.enterText(
        find.byKey(const ValueKey('admin-report-resolution')),
        'Motiu de resolució',
      );
      await tap(tester, 'admin-report-confirm');
      expect(repo.decisions, [AdminReportDecision.accept]);
      expect(find.text('Acceptada'), findsOneWidget);
      expect(changes, 1);
      expect(find.byKey(const ValueKey('admin-report-accept')), findsNothing);
    },
  );
  testWidgets(
    'Reject cancels safely and never performs a target moderation request',
    (tester) async {
      await size(tester);
      await tester.pumpWidget(app(reports()));
      await tester.pumpAndSettle();
      await open(tester);
      await tap(tester, 'admin-report-reject');
      await tester.tap(find.text('Cancel·la'));
      await tester.pumpAndSettle();
      expect(repo.decisions, isEmpty);
      await confirm(tester, accept: false);
      expect(repo.decisions, [AdminReportDecision.reject]);
      expect(events.withdrawCalls, 0);
      expect(users.deactivateCalls, 0);
    },
  );
  testWidgets('Own report and resolved history are read-only', (tester) async {
    await size(tester);
    repo.report = reportFixture(owner: moderator.id);
    await tester.pumpWidget(app(reports()));
    await tester.pumpAndSettle();
    await open(tester);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('admin-report-accept')),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.byKey(const ValueKey('admin-report-reject')),
          )
          .onPressed,
      isNull,
    );
    expect(repo.decisions, isEmpty);
  });
  testWidgets(
    'Ambiguous result invalidates shared state even when leaving before readback',
    (tester) async {
      await size(tester);
      repo.onResolve = (_, _, _) async {
        repo.report = reportFixture(state: 'Accepted');
        throw AdminModerationFailure.network;
      };
      await tester.pumpWidget(app(reports()));
      await tester.pumpAndSettle();
      await open(tester);
      await confirm(tester);
      expect(changes, 1);
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('admin-report-accept')),
            )
            .onPressed,
        isNull,
      );
      await tap(tester, 'admin-report-back');
      await open(tester);
      expect(find.text('Acceptada'), findsOneWidget);
      expect(repo.decisions.length, 1);
    },
  );
  testWidgets(
    'External refresh during POST retains detail and refreshes after confirmation',
    (tester) async {
      await size(tester);
      var revision = 0;
      late StateSetter rebuild;
      final pending = Completer<AdminReportResult>();
      repo.onResolve = (_, _, _) => pending.future;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, set) {
              rebuild = set;
              return reports(revision: revision);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await open(tester);
      await tap(tester, 'admin-report-accept');
      await tester.enterText(
        find.byKey(const ValueKey('admin-report-resolution')),
        'Motiu de resolució',
      );
      await tester.tap(find.byKey(const ValueKey('admin-report-confirm')));
      await tester.pump();
      rebuild(() => revision++);
      await tester.pump();
      expect(find.byType(AdminReportDetailsScreen), findsOneWidget);
      expect(repo.decisions.length, 1);
      repo.report = reportFixture(state: 'Accepted');
      pending.complete(AdminReportResult(report: repo.report));
      await tester.pumpAndSettle();
      expect(find.text('Acceptada'), findsOneWidget);
      expect(repo.decisions.length, 1);
      expect(changes, 1);
      expect(repo.reads, 2);
    },
  );
  testWidgets('Report confirmation retained after section change cannot send', (
    tester,
  ) async {
    await size(tester);
    late StateSetter rebuild;
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (context, set) {
            rebuild = set;
            return reports();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await open(tester);
    await tap(tester, 'admin-report-accept');
    rebuild(() => active = false);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('admin-report-resolution')),
      'Reason',
    );
    await tap(tester, 'admin-report-confirm');
    expect(repo.decisions, isEmpty);
  });
  for (final user in [false, true]) {
    testWidgets(
      'Linked ${user ? 'user' : 'event'} confirmation cannot act from an inactive section',
      (tester) async {
        await size(tester);
        if (user) repo.report = reportFixture(type: 'User');
        late StateSetter rebuild;
        await tester.pumpWidget(
          app(
            StatefulBuilder(
              builder: (context, set) {
                rebuild = set;
                return reports();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        await open(tester);
        await tap(tester, 'admin-report-open-target');
        await tap(tester, user ? 'admin-deactivate' : 'admin-withdraw');
        rebuild(() => active = false);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(
            ValueKey(user ? 'admin-user-reason' : 'admin-withdraw-reason'),
          ),
          'Reason',
        );
        await tap(
          tester,
          user ? 'admin-user-confirm' : 'admin-withdraw-confirm',
        );
        expect(users.deactivateCalls, 0);
        expect(events.withdrawCalls, 0);
      },
    );
  }
  testWidgets(
    'Linked target detail refreshes after moderation from another section',
    (tester) async {
      await size(tester);
      repo.report = reportFixture(type: 'User');
      var revision = 0;
      late StateSetter rebuild;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, set) {
              rebuild = set;
              return reports(revision: revision);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await open(tester);
      await tap(tester, 'admin-report-open-target');
      final reads = users.detailCalls;
      users.current = userFixture(state: 'Deactivated');
      rebuild(() => revision++);
      await tester.pumpAndSettle();
      expect(users.detailCalls, greaterThan(reads));
      expect(find.text('Desactivat'), findsOneWidget);
      expect(find.byKey(const ValueKey('admin-deactivate')), findsNothing);
    },
  );
  testWidgets(
    'Partial Firebase sync is displayed as a confirmed moderation with a warning',
    (tester) async {
      await size(tester);
      repo.report = reportFixture(type: 'User');
      repo.onResolve = (_, _, _) async => AdminReportResult(
        report: reportFixture(type: 'User', state: 'Accepted'),
        firebaseSynced: false,
      );
      await tester.pumpWidget(app(reports()));
      await tester.pumpAndSettle();
      await open(tester);
      await confirm(tester);
      expect(find.text('Acceptada'), findsOneWidget);
      expect(find.textContaining('no s’ha pogut sincronitzar'), findsOneWidget);
      expect(repo.decisions.length, 1);
    },
  );
  testWidgets('Role rejection reaches the admin gate', (tester) async {
    await size(tester);
    repo.onRead = (_) async => throw AdminModerationFailure.forbidden;
    await tester.pumpWidget(app(reports()));
    await tester.pumpAndSettle();
    await open(tester);
    expect(rejected, 1);
  });
  for (final locale in ['ca', 'es', 'en']) {
    testWidgets(
      '$locale reports fit small screens and doubled text in dark mode',
      (tester) async {
        await size(tester, width: 320);
        await tester.pumpWidget(
          app(reports(), locale: locale, dark: true, scale: 2),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await open(tester);
        await tap(tester, 'admin-report-reject');
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'Admin shell integrates reports and invalidates Users and Backlog after resolution',
    (tester) async {
      await size(tester);
      await tester.pumpWidget(
        app(
          AdminShellScreen(
            moderator: moderator,
            onSignOut: () {},
            initialSection: AdminSection.reports,
            reportsRepository: repo,
            usersRepository: users,
            eventsRepository: events,
            isSessionCurrent: () => true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tap(tester, 'admin-nav-users');
      final userCalls = users.pages.length;
      await tap(tester, 'admin-nav-backlog');
      final eventCalls = events.pages.length;
      await tap(tester, 'admin-nav-reports');
      await open(tester);
      await confirm(tester);
      expect(users.pages.length, greaterThan(userCalls));
      expect(events.pages.length, greaterThan(eventCalls));
      await tap(tester, 'admin-nav-users');
      expect(find.byType(AdminReportDetailsScreen), findsNothing);
      await tap(tester, 'admin-nav-reports');
      expect(find.byType(AdminReportDetailsScreen), findsOneWidget);
    },
  );
  testWidgets(
    'Reports UI performs the real GET/resolve contract without extra target POSTs',
    (tester) async {
      await size(tester);
      var resolved = false;
      final requests = <http.Request>[];
      final client = ApiClient(
        baseUrl: Uri.parse('https://api.example.test'),
        client: MockClient((request) async {
          requests.add(request);
          expect(request.headers['Authorization'], 'Bearer moderator-token');
          Object? body;
          if (request.method == 'POST') {
            expect(request.url.path, '/admin/reports/8/resolve');
            expect(jsonDecode(request.body), {
              'decision': 'accept',
              'resolution': 'Motiu de resolució',
            });
            resolved = true;
            body = resolutionJson();
          } else if (request.url.path == '/admin/reports/8') {
            body = reportJson();
          } else {
            expect(request.url.path, '/admin/reports');
            body = reportPageJson(reports: resolved ? [] : [reportJson()]);
          }
          return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
        }),
      );
      addTearDown(client.close);
      await tester.pumpWidget(
        app(
          AdminReportsScreen(
            repository: HttpAdminReportsRepository(
              apiClient: client,
              idToken: () async => 'moderator-token',
            ),
            moderatorId: moderator.id,
            onAccessRejected: (_) => rejected++,
            onModerationChanged: () => changes++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await open(tester);
      await confirm(tester);
      expect(find.text('Acceptada'), findsOneWidget);
      expect(requests.where((r) => r.method == 'POST').length, 1);
      await tap(tester, 'admin-report-back');
      expect(
        find.text('No hi ha denúncies amb aquests filtres.'),
        findsOneWidget,
      );
      expect(changes, 1);
      expect(rejected, 0);
    },
  );
  testWidgets('Logout clears a pending report confirmation and its reason', (
    tester,
  ) async {
    await size(tester);
    final auth = FakeAdminAuthRepository()..identity = moderatorIdentity;
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      app(
        AdminSessionScreen(
          authRepository: auth,
          accessRepository: FakeAdminAccessRepository(),
          reportsRepository: repo,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'admin-nav-reports');
    await open(tester);
    await tap(tester, 'admin-report-accept');
    await tester.enterText(
      find.byKey(const ValueKey('admin-report-resolution')),
      'Private moderation reason',
    );
    auth.emit(null);
    await tester.pumpAndSettle();
    expect(find.byType(AdminReportDetailsScreen), findsNothing);
    expect(find.text('Private moderation reason'), findsNothing);
    expect(repo.decisions, isEmpty);
  });
  testWidgets('Capture actual reports list, detail and confirmation', (
    tester,
  ) async {
    final directory = Platform.environment['APROP_ADMIN_REPORT_CAPTURE']!;
    await size(tester);
    Future<void> capture(String name) async {
      await tester.pumpAndSettle();
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('reports-capture')),
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1.5);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('$directory/task-324-$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    for (final dark in [false, true]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(app(reports(), dark: dark));
      await tester.pumpAndSettle();
      final theme = dark ? 'dark' : 'light';
      await capture('list-$theme');
      await open(tester);
      await capture('detail-$theme');
      await tap(tester, 'admin-report-accept');
      await capture('confirm-$theme');
    }
  }, skip: Platform.environment['APROP_ADMIN_REPORT_CAPTURE'] == null);
}
