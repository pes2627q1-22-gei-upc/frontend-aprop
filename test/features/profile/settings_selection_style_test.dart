import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/core/theme/theme_mode_controller.dart';
import 'package:aprop/features/profile/presentation/screens/profile_settings_screen.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_profile_repositories.dart';
import 'profile_test_data.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => LocaleController.active = LocaleController.defaultLocale);

  Future<void> pumpSettings(
    WidgetTester tester, {
    required ThemeMode mode,
    double width = 390,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final theme = ThemeModeController(initial: mode);
    final locale = LocaleController();
    addTearDown(theme.dispose);
    addTearDown(locale.dispose);
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: Listenable.merge([theme, locale]),
        builder: (context, child) => MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.mode,
          locale: locale.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: ProfileSettingsScreen(
            user: profileUser,
            repository: FakeProfileSettingsRepository(),
            themeModeController: theme,
            localeController: locale,
            onBack: () {},
            onSignOut: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectSegmentColours(
    WidgetTester tester,
    String label,
    ThemeData theme, {
    required bool selected,
  }) {
    final button = find.widgetWithText(TextButton, label);
    final material = tester.widget<Material>(
      find.descendant(of: button, matching: find.byType(Material)).first,
    );
    final states = selected ? {WidgetState.selected} : <WidgetState>{};
    final style = theme.segmentedButtonTheme.style!;
    final foreground = DefaultTextStyle.of(tester.element(find.text(label)))
        .style
        .color!;
    expect(material.color, style.backgroundColor!.resolve(states));
    expect(foreground, style.foregroundColor!.resolve(states));
    final luminances = [
      material.color!.computeLuminance(),
      foreground.computeLuminance(),
    ]..sort();
    expect(
      (luminances.last + .05) / (luminances.first + .05),
      greaterThanOrEqualTo(4.5),
    );
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
  }

  for (final (mode, theme, selectedTheme, otherTheme) in [
    (ThemeMode.light, AppTheme.light, 'Clar', 'Fosc'),
    (ThemeMode.dark, AppTheme.dark, 'Fosc', 'Clar'),
  ]) {
    testWidgets('Settings uses the shared selected colours in ${mode.name}', (
      tester,
    ) async {
      await pumpSettings(tester, mode: mode);
      expectSegmentColours(tester, 'Català', theme, selected: true);
      expectSegmentColours(tester, 'Castellano', theme, selected: false);
      expectSegmentColours(tester, selectedTheme, theme, selected: true);
      expectSegmentColours(tester, otherTheme, theme, selected: false);
      expect(
        theme.segmentedButtonTheme.style!.backgroundColor!.resolve({
          WidgetState.selected,
        }),
        isNot(theme.segmentedButtonTheme.style!.backgroundColor!.resolve({})),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Selection styling follows language and theme changes', (
    tester,
  ) async {
    await pumpSettings(tester, mode: ThemeMode.dark);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expectSegmentColours(tester, 'English', AppTheme.dark, selected: true);
    expectSegmentColours(tester, 'Català', AppTheme.dark, selected: false);
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expectSegmentColours(tester, 'Light', AppTheme.light, selected: true);
    expectSegmentColours(tester, 'Dark', AppTheme.light, selected: false);
    expectSegmentColours(tester, 'English', AppTheme.light, selected: true);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Selectors fit a narrow screen with doubled text in dark mode', (
    tester,
  ) async {
    await pumpSettings(tester, mode: ThemeMode.dark, width: 320, scale: 2);
    expect(find.byType(SegmentedButton<String>), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
