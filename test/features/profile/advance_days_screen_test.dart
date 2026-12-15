import 'dart:async';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/profile/models/notification_preferences.dart';
import 'package:aprop/features/profile/presentation/screens/profile_settings_screen.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_profile_repositories.dart';
import 'profile_test_data.dart';

final _value = find.byKey(const ValueKey('advance-days-value'));
final _increase = find.byKey(const ValueKey('advance-days-increase'));
final _decrease = find.byKey(const ValueKey('advance-days-decrease'));

Future<void> _pump(
  WidgetTester tester,
  FakeProfileSettingsRepository repository, {
  String locale = 'ca',
  double scale = 1,
}) async {
  tester.view.physicalSize = Size(scale == 1 ? 390 : 320, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: ProfileSettingsScreen(
        user: profileUser,
        repository: repository,
        onBack: () {},
        onSignOut: () async {},
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    _value,
    180,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(_value);
  await tester.pumpAndSettle();
  // Move the row away from the AppBar so taps are not hidden under it.
  await tester.drag(find.byType(Scrollable).first, const Offset(0, 200));
  await tester.pumpAndSettle();
}

String _text(WidgetTester tester) => tester.widget<Text>(_value).data!;

void main() {
  const labels = {
    'ca': ['3 dies', '4 dies', '1 dia'],
    'es': ['3 días', '4 días', '1 día'],
    'en': ['3 days', '4 days', '1 day'],
  };
  for (final locale in labels.keys) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('Changes the days and shows them: $locale ×$scale', (
        tester,
      ) async {
        final repository = FakeProfileSettingsRepository();
        await _pump(tester, repository, locale: locale, scale: scale);
        expect(_text(tester), labels[locale]![0]);
        expect(tester.getSize(_increase).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(_decrease).width, greaterThanOrEqualTo(48));
        await tester.tap(_increase);
        await tester.pumpAndSettle();
        expect(_text(tester), labels[locale]![1]);
        expect(repository.advanceDaysUpdates.map((u) => u.days), [4]);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('The minus button stops at the minimum', (tester) async {
    final repository = FakeProfileSettingsRepository();
    repository.notifications = repository.notifications.withAdvanceDays(
      NotificationPreferences.minAdvanceDays,
    );
    await _pump(tester, repository);
    expect(tester.widget<IconButton>(_decrease).onPressed, isNull);
    expect(tester.widget<IconButton>(_increase).onPressed, isNotNull);
    expect(_text(tester), '1 dia');
  });

  testWidgets('The plus button stops at the maximum', (tester) async {
    final repository = FakeProfileSettingsRepository();
    repository.notifications = repository.notifications.withAdvanceDays(
      NotificationPreferences.maxAdvanceDays,
    );
    await _pump(tester, repository);
    expect(tester.widget<IconButton>(_increase).onPressed, isNull);
    expect(tester.widget<IconButton>(_decrease).onPressed, isNotNull);
  });

  for (final (initial, target, button) in [
    (0, 1, _increase),
    (60, 30, _decrease),
  ]) {
    testWidgets('An existing value of $initial can be changed to $target', (
      tester,
    ) async {
      final repository = FakeProfileSettingsRepository();
      repository.notifications = NotificationPreferences(
        repository.notifications.values,
        advanceDays: initial,
      );
      await _pump(tester, repository);
      expect(_text(tester), '$initial dies');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(repository.advanceDaysUpdates.single.days, target);
      expect(_text(tester), target == 1 ? '1 dia' : '$target dies');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('A failed save keeps the value and retries inline', (
    tester,
  ) async {
    final repository = FakeProfileSettingsRepository();
    await _pump(tester, repository);
    final l10n = AppLocalizations.of(tester.element(_value))!;
    final pending = Completer<NotificationPreferences>();
    repository.onUpdateAdvanceDays = (_, _) => pending.future;
    await tester.tap(_increase);
    await tester.pump();
    expect(find.text(l10n.settingsSavingChange), findsOneWidget);
    expect(tester.widget<IconButton>(_increase).onPressed, isNull);
    expect(_text(tester), '3 dies');
    pending.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    final retry = find.byKey(const ValueKey('retry-advance-days'));
    await tester.ensureVisible(retry);
    expect(find.text(l10n.settingsSaveError), findsOneWidget);
    expect(_text(tester), '3 dies');
    repository.onUpdateAdvanceDays = null;
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(_text(tester), '4 dies');
    expect(retry, findsNothing);
  });

  testWidgets('Not offered when the server value is unknown', (tester) async {
    final repository = FakeProfileSettingsRepository();
    repository.notifications = NotificationPreferences(
      repository.notifications.values,
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ca'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: ProfileSettingsScreen(
          user: profileUser,
          repository: repository,
          onBack: () {},
          onSignOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_value, findsNothing);
  });
}
