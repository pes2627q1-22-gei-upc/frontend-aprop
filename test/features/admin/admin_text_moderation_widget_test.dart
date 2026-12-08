import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/admin/data/admin_event_json_mapper.dart';
import 'package:aprop/features/admin/models/admin_event.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/presentation/screens/admin_alerts_screen.dart';
import 'package:aprop/features/admin/presentation/screens/admin_backlog_screen.dart';
import 'package:aprop/features/admin/presentation/widgets/admin_text_moderation_notice.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'admin_event_fakes.dart';
import 'admin_image_fakes.dart';
import 'admin_text_fakes.dart';
import 'admin_fakes.dart';

void main() {
  late FakeAdminEventsRepository repo;
  setUp(() {
    repo = FakeAdminEventsRepository()..current = textEvent();
  });
  Widget host(
    Widget child, {
    Locale locale = const Locale('ca'),
    ThemeMode mode = ThemeMode.light,
    double scale = 1,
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
    home: RepaintBoundary(
      key: const ValueKey('capture-text-329'),
      child: child,
    ),
  );
  Widget notice(AdminEvent event, {bool full = true}) => Scaffold(
    body: SingleChildScrollView(
      child: AdminTextModerationNotice(event: event, showUnflagged: full),
    ),
  );
  Widget alerts() => AdminAlertsScreen(
    repository: repo,
    scans: FakeImageScans(),
    analyzer: FakeImageAnalyzer(),
    moderatorId: moderator.id,
    onAccessRejected: (_) {},
    onChanged: () {},
  );
  Future<void> size(WidgetTester tester, Size value) async {
    tester.view.physicalSize = value;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'current warning shows original plain-text reason, score and date',
    (tester) async {
      const reason = '<script>alert("test")</script> & Motiu de prova';
      await tester.pumpWidget(host(notice(textEvent(reason: reason))));
      await tester.pumpAndSettle();
      expect(find.text(reason), findsOneWidget);
      expect(find.byType(SelectableText), findsOneWidget);
      expect(find.text('Puntuació de risc: 0,8 / 1'), findsOneWidget);
      expect(find.textContaining('Analitzat:'), findsOneWidget);
      expect(find.textContaining('Revisa el context'), findsOneWidget);
    },
  );
  testWidgets('old reason and risk are hidden until current text is checked', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(notice(textEvent(checked: false, reason: 'MOTIU ANTERIOR'))),
    );
    await tester.pumpAndSettle();
    expect(find.text('MOTIU ANTERIOR'), findsNothing);
    expect(find.textContaining('falta una anàlisi vigent'), findsOneWidget);
    expect(find.textContaining('Puntuació de risc:'), findsNothing);
    expect(find.textContaining('Analitzat:'), findsNothing);
  });
  testWidgets('missing reason has explicit fallback', (tester) async {
    await tester.pumpWidget(host(notice(textEvent(reason: '   '))));
    await tester.pumpAndSettle();
    expect(
      find.text('El servidor no ha proporcionat el motiu de l’alerta.'),
      findsOneWidget,
    );
  });
  testWidgets('unavailable, pending and checked-clear states stay distinct', (
    tester,
  ) async {
    final unknown = adminEventJson()..remove('text-warning');
    await tester.pumpWidget(host(notice(adminEventFromJson(unknown))));
    await tester.pumpAndSettle();
    expect(
      find.text('L’estat d’anàlisi del text no està disponible.'),
      findsOneWidget,
    );
    await tester.pumpWidget(
      host(notice(textEvent(warning: false, checked: false, score: null))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Text pendent d’anàlisi.'), findsOneWidget);
    await tester.pumpWidget(host(notice(textEvent(warning: false, score: 0))));
    await tester.pumpAndSettle();
    expect(find.text('Text analitzat sense alerta.'), findsOneWidget);
    expect(find.textContaining('Puntuació de risc: 0 / 1'), findsOneWidget);
  });
  testWidgets('compact lists do not add a notice for an image-only alert', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(notice(textEvent(warning: false, score: 0), full: false)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SelectableText), findsNothing);
    expect(find.text('Revisió automàtica del text'), findsNothing);
  });
  testWidgets(
    'priority list and detail share evidence without triggering moderation',
    (tester) async {
      await size(tester, const Size(1200, 1200));
      await tester.pumpWidget(host(alerts()));
      await tester.pumpAndSettle();
      expect(repo.filters.last.alerts, AdminAlertFilter.flagged);
      expect(find.textContaining('Motiu de prova:'), findsOneWidget);
      await tap(tester, find.text('Veure activitat'));
      expect(find.textContaining('Motiu de prova:'), findsOneWidget);
      expect(repo.detailCalls, 1);
      expect(repo.approveCalls, 0);
      expect(repo.withdrawCalls, 0);
      await tap(tester, find.byKey(const ValueKey('admin-backlog-back')));
      expect(find.textContaining('Motiu de prova:'), findsOneWidget);
    },
  );
  testWidgets(
    'backlog also exposes the reason and refresh removes resolved warning',
    (tester) async {
      await size(tester, const Size(1200, 1200));
      await tester.pumpWidget(
        host(
          AdminBacklogScreen(
            repository: repo,
            moderatorId: moderator.id,
            onAccessRejected: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Motiu de prova:'), findsOneWidget);
      repo.current = textEvent(warning: false, score: 0);
      await tap(tester, find.text('Actualitzar'));
      expect(find.textContaining('Motiu de prova:'), findsNothing);
      expect(repo.approveCalls, 0);
      expect(repo.withdrawCalls, 0);
    },
  );
  testWidgets(
    'detail reads latest evidence, leaving old list evidence behind it',
    (tester) async {
      await size(tester, const Size(1200, 1200));
      await tester.pumpWidget(host(alerts()));
      await tester.pumpAndSettle();
      repo.detailResponse = (_) async =>
          detailFixture(event: textEvent(warning: false, score: 0));
      await tap(tester, find.text('Veure activitat'));
      expect(find.text('Text analitzat sense alerta.'), findsOneWidget);
      expect(find.textContaining('Motiu de prova:'), findsNothing);
    },
  );
  testWidgets('loading and retry show no invented reason or stale safe state', (
    tester,
  ) async {
    final pending = Completer<AdminEventPage>();
    repo.listResponse = (_, _) => pending.future;
    await tester.pumpWidget(host(alerts()));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('Motiu de prova:'), findsNothing);
    pending.completeError(AdminModerationFailure.network);
    await tester.pumpAndSettle();
    expect(find.text('Tornar-ho a provar'), findsOneWidget);
    repo.listResponse = (_, _) async => AdminEventPage(
      events: [textEvent()],
      nextPage: null,
      pendingCount: 1,
      total: 1,
    );
    await tap(tester, find.text('Tornar-ho a provar'));
    expect(find.textContaining('Motiu de prova:'), findsOneWidget);
  });
  for (final language in ['ca', 'es', 'en']) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        '$language $mode long reason at 320px and 2x text is readable',
        (tester) async {
          await size(tester, const Size(320, 1000));
          await tester.pumpWidget(
            host(
              notice(
                textEvent(reason: List.filled(35, 'Motiu de prova.').join(' ')),
              ),
              locale: Locale(language),
              mode: mode,
              scale: 2,
            ),
          );
          await tester.pumpAndSettle();
          await tester.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, -800),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  if (Platform.environment['APROP_CAPTURE_329'] == '1') {
    setUpAll(() async {
      for (final entry in {
        'Roboto': Platform.environment['APROP_CAPTURE_FONT'],
        'MaterialIcons': Platform.environment['APROP_CAPTURE_ICONS'],
      }.entries) {
        if (entry.value == null) continue;
        final bytes = await File(entry.value!).readAsBytes();
        await (FontLoader(
          entry.key,
        )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
      }
    });
    testWidgets('render text alert fixtures', (tester) async {
      await size(tester, const Size(1280, 1400));
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await tester.pumpWidget(host(alerts(), mode: mode));
        await tester.pumpAndSettle();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('capture-text-329')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('../output/frontend/task-329-alerts-${mode.name}.png')
              .writeAsBytes(png!.buffer.asUint8List());
          image.dispose();
        });
      }
    });
  }
}
