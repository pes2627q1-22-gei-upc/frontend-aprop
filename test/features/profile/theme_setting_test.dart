import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/core/theme/theme_mode_controller.dart';
import 'package:aprop/core/widgets/aprop_logo.dart';
import 'package:aprop/features/auth/data/demo_auth_repository.dart';
import 'package:aprop/features/profile/presentation/screens/profile_settings_screen.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_profile_repositories.dart';
import 'profile_test_data.dart';

Brightness _appBrightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => LocaleController.active = LocaleController.defaultLocale);

  testWidgets('the app follows the phone until a theme is chosen', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final controller = ThemeModeController();

    await tester.pumpWidget(
      APropApp(
        authRepository: DemoAuthRepository(),
        themeModeController: controller,
      ),
    );
    await tester.pumpAndSettle();
    expect(_appBrightness(tester), Brightness.dark);

    await controller.setMode(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(_appBrightness(tester), Brightness.light);
  });

  group('theme selector in Settings', () {
    late ThemeModeController controller;

    Future<void> pumpSettings(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      controller = ThemeModeController();
      await tester.pumpWidget(
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: controller.mode,
            locale: const Locale('ca'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates:
                GlobalMaterialLocalizations.delegates +
                const [AppLocalizations.delegate],
            home: ProfileSettingsScreen(
              user: profileUser,
              repository: FakeProfileSettingsRepository(),
              themeModeController: controller,
              onBack: () {},
              onSignOut: () async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    SegmentedButton<String> themeButton(WidgetTester tester) =>
        tester.widget<SegmentedButton<String>>(
          find.descendant(
            of: find.byKey(const ValueKey('settings-theme')),
            matching: find.byType(SegmentedButton<String>),
          ),
        );

    testWidgets('offers Automatic, Light and Dark, with Automatic first', (
      tester,
    ) async {
      await pumpSettings(tester);
      final row = find.byKey(const ValueKey('settings-theme'));
      for (final label in ['Automàtic', 'Clar', 'Fosc']) {
        expect(
          find.descendant(of: row, matching: find.text(label)),
          findsOneWidget,
        );
      }
      expect(themeButton(tester).selected, {'system'});
      expect(themeButton(tester).onSelectionChanged, isNotNull);
    });

    testWidgets('choosing Dark repaints the app at once and is remembered', (
      tester,
    ) async {
      await pumpSettings(tester);
      expect(_appBrightness(tester), Brightness.light);

      await tester.tap(find.text('Fosc'));
      await tester.pumpAndSettle();

      expect(controller.mode, ThemeMode.dark);
      expect(_appBrightness(tester), Brightness.dark);
      expect(themeButton(tester).selected, {'dark'});
      final stored = await SharedPreferences.getInstance();
      expect(stored.getString('ui-theme'), 'dark');

      await tester.tap(find.text('Clar'));
      await tester.pumpAndSettle();
      expect(_appBrightness(tester), Brightness.light);
      expect(stored.getString('ui-theme'), 'light');
    });

    testWidgets('without a controller the selector is shown disabled', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: ProfileSettingsScreen(
            user: profileUser,
            repository: FakeProfileSettingsRepository(),
            onBack: () {},
            onSignOut: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(themeButton(tester).onSelectionChanged, isNull);
    });
  });

  testWidgets('in dark mode the logo sits on a light backdrop', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: APropLogo(height: 40)),
      ),
    );
    final backdrop = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(APropLogo),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(
      (backdrop.decoration as BoxDecoration).color,
      AppTheme.dark.colorScheme.inverseSurface,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: APropLogo(height: 40)),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(APropLogo),
        matching: find.byType(DecoratedBox),
      ),
      findsNothing,
    );
  });
}
