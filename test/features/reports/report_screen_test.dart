import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/reports/presentation/screens/report_screen.dart';
import 'package:aprop/features/reports/repositories/report_repository.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'report_test_data.dart';

void main() {
  setUpAll(() async {
    for (final entry in {
      'Roboto': Platform.environment['APROP_CAPTURE_FONT'],
      'MaterialIcons': Platform.environment['APROP_CAPTURE_ICONS'],
    }.entries) {
      if (entry.value case final path?) {
        final loader = FontLoader(entry.key)
          ..addFont(
            Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
          );
        await loader.load();
      }
    }
  });
  late FakeReportRepository repo;
  setUp(() => repo = FakeReportRepository());
  Future<void> pump(
    WidgetTester tester, {
    String language = 'ca',
    bool dark = false,
    double scale = 1,
    double width = 390,
    bool keyboard = false,
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    if (keyboard) {
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
    }
    await tester.pumpWidget(
      MaterialApp(
        theme: dark ? AppTheme.dark : AppTheme.light,
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => RepaintBoundary(
                    key: const ValueKey('report-capture'),
                    child: ReportScreen(
                      target: userTarget(),
                      repository: repo,
                      accountId: 'a',
                    ),
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  final field = find.byKey(const ValueKey('report-reason'));
  final submit = find.byKey(const ValueKey('report-submit'));
  testWidgets(
    'Empty and too long reasons disable send, cancellation never writes',
    (tester) async {
      await pump(tester);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.enterText(field, '  ');
      await tester.pump();
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.enterText(field, 'x' * 1001);
      await tester.pump();
      expect(
        find.text('El motiu no pot superar els 1000 caràcters.'),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(repo.submissions, isEmpty);
    },
  );
  testWidgets(
    'Sending stays busy, blocks duplicate taps/back and returns only on confirmation',
    (tester) async {
      repo.pending = Completer<void>();
      await pump(tester);
      await tester.enterText(field, 'Motiu');
      await tester.pump();
      await tester.tap(submit);
      await tester.pump();
      expect(find.text('Enviant denúncia…'), findsOneWidget);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(ReportScreen), findsOneWidget);
      expect(repo.submissions.length, 1);
      repo.pending!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ReportScreen), findsNothing);
    },
  );
  testWidgets('Failure retains draft; explicit retry confirms it', (
    tester,
  ) async {
    repo.error = const ReportFailure(ReportFailureKind.uncertain);
    await pump(tester);
    await tester.enterText(field, 'Motiu');
    await tester.pump();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.byType(ReportScreen), findsOneWidget);
    expect(find.textContaining('No hem pogut confirmar'), findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, 'Motiu');
    repo.error = null;
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(repo.submissions.length, 2);
    expect(find.byType(ReportScreen), findsNothing);
  });
  testWidgets(
    'Already pending stays visible without claiming a new success or permitting another write',
    (tester) async {
      repo.error = const ReportFailure(ReportFailureKind.alreadyPending);
      await pump(tester);
      await tester.enterText(field, 'Motiu');
      await tester.pump();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.textContaining('Ja tens una denúncia'), findsOneWidget);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      expect(find.byType(ReportScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(repo.submissions.length, 1);
    },
  );
  for (final lang in ['ca', 'es', 'en']) {
    testWidgets(
      '$lang form supports 320px, doubled text and keyboard in dark mode',
      (tester) async {
        await pump(
          tester,
          language: lang,
          dark: true,
          scale: 2,
          width: 320,
          keyboard: true,
        );
        await tester.enterText(field, 'Motiu');
        await tester.pump();
        await tester.pump();
        await tester.ensureVisible(submit);
        expect(tester.takeException(), isNull);
        expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
      },
    );
  }
  testWidgets('Discarding form during POST suppresses late navigation', (
    tester,
  ) async {
    repo.pending = Completer<void>();
    await pump(tester);
    await tester.enterText(field, 'Motiu');
    await tester.pump();
    await tester.tap(submit);
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MaterialApp(home: Text('Signed out')));
    repo.pending!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Signed out'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Form capture with actual Flutter widgets', (tester) async {
    final directory = Platform.environment['APROP_REPORT_CAPTURE'];
    if (directory == null) return;
    for (final dark in [false, true]) {
      await pump(tester, dark: dark);
      await tester.enterText(
        field,
        'Aquesta activitat conté informació enganyosa. Demano que es revisi.',
      );
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('report-capture')),
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('$directory/task-174-form-${dark ? 'dark' : 'light'}.png')
            .writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
    }
  });
}
