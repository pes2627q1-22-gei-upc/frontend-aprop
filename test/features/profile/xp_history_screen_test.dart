import 'dart:async';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/profile/models/xp_history.dart';
import 'package:aprop/features/profile/presentation/screens/xp_history_screen.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'fake_xp_history_repository.dart';

Future<void> pumpHistory(
  WidgetTester tester,
  FakeXpHistoryRepository repository, {
  String userId = 'a',
  String locale = 'ca',
  double scale = 1,
  bool dark = false,
  bool settle = true,
}) async {
  tester.view.physicalSize = Size(scale == 1 ? 390 : 320, 844);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: dark ? AppTheme.dark : AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: XpHistoryScreen(userId: userId, repository: repository),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

AppLocalizations strings(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(XpHistoryScreen)))!;

void main() {
  for (final locale in ['ca', 'es', 'en']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'Localized history remains readable in ${scale == 1 ? 'light' : 'dark'} theme: $locale ×$scale',
        (tester) async {
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final repository = FakeXpHistoryRepository()
            ..result = historyPage(
              items: [
                historyEntry(action: XpAction.interestTest, points: 10),
                historyEntry(action: XpAction.attendance),
                historyEntry(action: XpAction.rating),
                historyEntry(action: XpAction.eventCreation, points: 30),
                historyEntry(action: XpAction.other, points: 5),
              ],
            );
          await pumpHistory(
            tester,
            repository,
            locale: locale,
            scale: scale,
            dark: scale > 1,
          );
          final l10n = strings(tester);
          expect(find.text(l10n.xpHistoryTitle), findsOneWidget);
          final semantics = tester.ensureSemantics();
          for (final (index, label, points) in [
            (0, l10n.xpHistoryInterestTest, 10),
            (1, l10n.xpHistoryAttendance, 20),
            (2, l10n.xpHistoryRating, 20),
            (3, l10n.xpHistoryEventCreation, 30),
            (4, l10n.xpHistoryOther, 5),
          ]) {
            final item = find.byKey(ValueKey('xp-history-entry-$index'));
            await tester.scrollUntilVisible(item, 180);
            await tester.ensureVisible(item);
            await tester.pumpAndSettle();
            expect(
              find.descendant(of: item, matching: find.text(label)),
              findsOneWidget,
            );
            expect(
              find.descendant(of: item, matching: find.text('+$points XP')),
              findsOneWidget,
            );
            final date = DateFormat.yMMMMd(locale)
                .format(DateTime.utc(2026, 12, 5));
            expect(
              find.descendant(of: item, matching: find.text(date)),
              findsOneWidget,
            );
            expect(tester.getSemantics(item).label, contains(label));
            expect(tester.getSemantics(item).label, contains('+$points XP'));
            expect(tester.takeException(), isNull);
          }
          semantics.dispose();
        },
      );
    }
  }

  testWidgets(
    'Shows loading, then a successful empty state without retry or fake records',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final pending = Completer<XpHistoryPage>();
      final repository = FakeXpHistoryRepository()
        ..onGet = (_) => pending.future;
      await pumpHistory(tester, repository, settle: false);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(strings(tester).xpHistoryEmpty), findsNothing);
      pending.complete(historyPage());
      await tester.pumpAndSettle();
      expect(find.text(strings(tester).xpHistoryEmpty), findsOneWidget);
      expect(find.text(strings(tester).xpHistoryEmptyDetail), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
    },
  );

  testWidgets('Initial error retries and becomes real content', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = FakeXpHistoryRepository()
      ..onGet = (_) async => throw StateError('offline');
    await pumpHistory(tester, repository);
    expect(find.text(strings(tester).xpHistoryLoadError), findsOneWidget);
    expect(find.text(strings(tester).xpHistoryEmpty), findsNothing);
    final retry = find.widgetWithText(FilledButton, strings(tester).retry);
    expect(tester.getSize(retry).height, greaterThanOrEqualTo(48));
    repository.onGet = (_) async => historyPage(items: [historyEntry()]);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(find.text('+20 XP'), findsOneWidget);
    expect(find.text(strings(tester).xpHistoryLoadError), findsNothing);
  });

  testWidgets(
    'Paging errors keep the list and retry appends the remaining record',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var fail = true;
      final repository = FakeXpHistoryRepository()
        ..onGet = (r) async {
          if (r.pageNum == 0) {
            return historyPage(
              items: List.generate(20, (_) => historyEntry()),
              total: 21,
            );
          }
          if (fail) throw StateError('offline');
          return historyPage(
            items: [historyEntry(points: 30)],
            total: 21,
            pageNum: 1,
          );
        };
      await pumpHistory(tester, repository);
      final more = find.byKey(const ValueKey('xp-history-load-more'));
      await tester.scrollUntilVisible(more, 400);
      expect(tester.getSize(more).height, greaterThanOrEqualTo(48));
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(find.text(strings(tester).xpHistoryMoreError), findsOneWidget);
      fail = false;
      await tester.ensureVisible(more);
      await tester.tap(more);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('xp-history-entry-20')),
        180,
      );
      expect(find.text('+30 XP'), findsOneWidget);
      expect(find.text(strings(tester).xpHistoryMoreError), findsNothing);
      expect(more, findsNothing);
      expect(repository.requests.map((r) => r.pageNum), [0, 1, 1]);
    },
  );

  testWidgets(
    'Refreshing can show an error while preserving the previous records',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = FakeXpHistoryRepository()
        ..result = historyPage(items: [historyEntry()]);
      await pumpHistory(tester, repository);
      repository.onGet = (_) async => throw StateError('offline');
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.text('+20 XP'), findsOneWidget);
      expect(find.text(strings(tester).xpHistoryLoadError), findsOneWidget);
    },
  );

  testWidgets(
    'Replacing the account discards the old history and its pending response',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final pending = Completer<XpHistoryPage>();
      final repository = FakeXpHistoryRepository()
        ..onGet = (r) => r.userId == 'old'
            ? pending.future
            : Future.value(historyPage(items: [historyEntry(points: 30)]));
      await pumpHistory(tester, repository, userId: 'old', settle: false);
      await pumpHistory(tester, repository, userId: 'new');
      pending.complete(historyPage(items: [historyEntry(points: 10)]));
      await tester.pumpAndSettle();
      expect(find.text('+30 XP'), findsOneWidget);
      expect(find.text('+10 XP'), findsNothing);
      expect(repository.requests.map((r) => r.userId), ['old', 'new']);
      expect(tester.takeException(), isNull);
    },
  );
}
