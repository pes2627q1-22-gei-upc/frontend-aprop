import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/admin/models/admin_event.dart';
import 'package:aprop/features/admin/models/admin_image_scan.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/presentation/screens/admin_alerts_screen.dart';
import 'package:aprop/features/admin/presentation/widgets/admin_event_presentation.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'admin_event_fakes.dart';
import 'admin_image_fakes.dart';
import 'admin_fakes.dart';

void main() {
  late FakeAdminEventsRepository events;
  late FakeImageAnalyzer analyzer;
  late FakeImageScans scans;
  var current = true;
  var changes = 0;
  setUp(() {
    events = FakeAdminEventsRepository();
    analyzer = FakeImageAnalyzer();
    scans = FakeImageScans();
    current = true;
    changes = 0;
    events.listResponse = (filter, page) async => AdminEventPage(
      events: [imageEvent(warning: true)],
      nextPage: null,
      pendingCount: 1,
      total: 1,
    );
    events.current = imageEvent(warning: true);
  });
  Widget app({
    Locale locale = const Locale('ca'),
    ThemeMode mode = ThemeMode.light,
    double scale = 1,
    ValueChanged<AdminModerationFailure>? rejected,
    Widget? child,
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
      key: const ValueKey('capture'),
      child:
          child ??
          AdminAlertsScreen(
            repository: events,
            scans: scans,
            analyzer: analyzer,
            moderatorId: moderator.id,
            onAccessRejected: rejected ?? (_) {},
            isSessionCurrent: () => current,
            onChanged: () => changes++,
          ),
    ),
  );
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> size(WidgetTester tester, Size value) async {
    tester.view.physicalSize = value;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets(
    'priority queue, unscanned discovery and detail retain selection',
    (tester) async {
      await size(tester, const Size(1200, 1100));
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(events.filters.last.alerts, AdminAlertFilter.flagged);
      await tap(tester, find.byKey(const ValueKey('admin-alerts-unscanned')));
      expect(events.filters.last.imageScanned, false);
      await tap(tester, find.text('Veure activitat'));
      expect(find.text('Denúncies de l’activitat'), findsOneWidget);
      await tap(tester, find.byKey(const ValueKey('admin-backlog-back')));
      expect(
        tester
            .widget<ChoiceChip>(
              find.byKey(const ValueKey('admin-alerts-unscanned')),
            )
            .selected,
        true,
      );
    },
  );
  testWidgets(
    'local scan progresses to saved flag only after backend confirms',
    (tester) async {
      await size(tester, const Size(1200, 1100));
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      final control = find.byKey(const ValueKey('admin-scan-42'));
      await tester.ensureVisible(control);
      await tester.tap(control);
      await tester.pump();
      expect(find.text('Analitzant al navegador…'), findsOneWidget);
      expect(scans.calls, 0);
      final saved = Completer<AdminEvent>();
      scans.response = () => saved.future;
      analyzer.tasks.single.completer.complete(scanPredictions);
      await tester.pump();
      expect(find.text('Desant resultat…'), findsOneWidget);
      expect(find.text('Resultat confirmat pel servidor.'), findsNothing);
      saved.complete(imageEvent(scanned: true, warning: true));
      await tester.pumpAndSettle();
      expect(find.text('Resultat confirmat pel servidor.'), findsOneWidget);
      expect(changes, 1);
    },
  );
  testWidgets('cancel and page disposal cannot send late scan', (tester) async {
    await size(tester, const Size(1200, 1100));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin-scan-42')));
    await tester.pump();
    await tester.tap(find.text('Cancel·la'));
    await tester.pumpAndSettle();
    expect(analyzer.tasks.single.cancelled, true);
    analyzer.tasks.single.completer.complete(scanPredictions);
    await tester.pumpAndSettle();
    expect(scans.calls, 0);
    await tester.tap(find.byKey(const ValueKey('admin-scan-42')));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    analyzer.tasks.last.completer.complete(scanPredictions);
    await tester.pump();
    expect(scans.calls, 0);
    expect(analyzer.tasks.last.cancelled, true);
  });
  testWidgets('model errors show retry, never saved success', (tester) async {
    await size(tester, const Size(1200, 1100));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin-scan-42')));
    await tester.pump();
    analyzer.tasks.single.completer.completeError(
      AdminImageAnalysisFailure.imageUnavailable,
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('admin-image-analysis-error')),
      findsOneWidget,
    );
    expect(scans.calls, 0);
    expect(find.text('Resultat confirmat pel servidor.'), findsNothing);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('admin-scan-42')))
          .onPressed,
      isNotNull,
    );
  });
  testWidgets('verified access rejection escalates to session gate', (
    tester,
  ) async {
    AdminModerationFailure? failure;
    events.listResponse = (_, _) async =>
        throw AdminModerationFailure.forbidden;
    await tester.pumpWidget(app(rejected: (f) => failure = f));
    await tester.pumpAndSettle();
    expect(failure, AdminModerationFailure.forbidden);
  });
  for (final accessFailure in [
    AdminModerationFailure.forbidden,
    AdminModerationFailure.sessionExpired,
  ]) {
    testWidgets('a page network error cannot mask scan $accessFailure', (
      tester,
    ) async {
      await size(tester, const Size(1200, 1100));
      AdminModerationFailure? rejected;
      events.listResponse = (_, page) async {
        if (page == 1) throw AdminModerationFailure.network;
        return AdminEventPage(
          events: [imageEvent(warning: true)],
          nextPage: 1,
          pendingCount: 2,
          total: 2,
        );
      };
      await tester.pumpWidget(app(rejected: (f) => rejected = f));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Carregar més activitats'));
      scans.response = () async => throw accessFailure;
      await tester.ensureVisible(find.byKey(const ValueKey('admin-scan-42')));
      await tester.tap(find.byKey(const ValueKey('admin-scan-42')));
      await tester.pump();
      analyzer.tasks.single.completer.complete(scanPredictions);
      await tester.pumpAndSettle();
      expect(rejected, accessFailure);
    });
  }
  testWidgets('loading, empty, network error and reload', (tester) async {
    final pending = Completer<AdminEventPage>();
    events.listResponse = (_, _) => pending.future;
    await tester.pumpWidget(app());
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(
      AdminEventPage(events: [], nextPage: null, pendingCount: 0, total: 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('No hi ha activitats en aquesta cua.'), findsOneWidget);
    events.listResponse = (_, _) async => throw AdminModerationFailure.network;
    await tap(tester, find.text('Actualitzar'));
    expect(find.text('Tornar-ho a provar'), findsOneWidget);
    events.listResponse = (_, _) async =>
        AdminEventPage(events: [], nextPage: null, pendingCount: 0, total: 0);
    await tap(tester, find.text('Tornar-ho a provar'));
    expect(find.text('No hi ha activitats en aquesta cua.'), findsOneWidget);
  });
  testWidgets('blur is reversible and resets for a new cover or new scan', (
    tester,
  ) async {
    Widget image(String url, Object version) => app(
      child: SingleChildScrollView(
        child: AdminEventImage(url: url, height: 180, version: version),
      ),
    );
    await tester.pumpWidget(image('https://images.example.test/1', 1));
    await tester.pumpAndSettle();
    expect(find.byType(ImageFiltered), findsOneWidget);
    await tap(tester, find.text('Mostrar imatge'));
    expect(find.byType(ImageFiltered), findsNothing);
    await tap(tester, find.text('Ocultar imatge'));
    expect(find.byType(ImageFiltered), findsOneWidget);
    await tap(tester, find.text('Mostrar imatge'));
    await tester.pumpWidget(image('https://images.example.test/1', 2));
    await tester.pumpAndSettle();
    expect(find.byType(ImageFiltered), findsOneWidget);
    await tap(tester, find.text('Mostrar imatge'));
    await tester.pumpWidget(image('https://images.example.test/2', 2));
    await tester.pumpAndSettle();
    expect(find.byType(ImageFiltered), findsOneWidget);
  });
  for (final locale in ['ca', 'es', 'en']) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('$locale $mode at 320px and double text, no overflow', (
        tester,
      ) async {
        await size(tester, const Size(320, 1000));
        await tester.pumpWidget(
          app(locale: Locale(locale), mode: mode, scale: 2),
        );
        await tester.pumpAndSettle();
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -800),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
  if (Platform.environment['APROP_CAPTURE_331'] == '1') {
    setUpAll(() async {
      final font = Platform.environment['APROP_CAPTURE_FONT'];
      final icons = Platform.environment['APROP_CAPTURE_ICONS'];
      for (final entry in {'Roboto': font, 'MaterialIcons': icons}.entries) {
        if (entry.value == null) continue;
        final bytes = await File(entry.value!).readAsBytes();
        await (FontLoader(
          entry.key,
        )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
      }
    });
    testWidgets('render actual Flutter admin fixtures', (tester) async {
      events.listResponse = (_, _) async => AdminEventPage(
        events: [imageEvent(scanned: true, warning: true)],
        nextPage: null,
        pendingCount: 1,
        total: 1,
      );
      await size(tester, const Size(1280, 1200));
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await tester.pumpWidget(app(mode: mode));
        await tester.pumpAndSettle();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('capture')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('../output/frontend/task-331-alerts-${mode.name}.png')
              .writeAsBytes(png!.buffer.asUint8List());
          image.dispose();
        });
      }
    });
  }
}
