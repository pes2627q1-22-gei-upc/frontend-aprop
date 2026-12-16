import 'dart:async';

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

class _DelayedThemeController extends ThemeModeController {
  _DelayedThemeController(this.completed);
  final Future<void> completed;

  @override
  Future<void> setMode(ThemeMode mode) async {
    await super.setMode(mode);
    await completed;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => LocaleController.active = LocaleController.defaultLocale);

  for (final savingLanguage in [true, false]) {
    testWidgets(
      'Saving ${savingLanguage ? 'language' : 'theme'} leaves unrelated settings usable',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final pending = Completer<void>();
        addTearDown(() {
          if (!pending.isCompleted) pending.complete();
        });
        final repository = FakeProfileSettingsRepository();
        final locale = LocaleController();
        final theme = _DelayedThemeController(
          savingLanguage ? Future.value() : pending.future,
        );
        final started = Completer<void>();
        if (savingLanguage) {
          repository.onUpdateLanguage = (_) {
            if (!started.isCompleted) started.complete();
            return pending.future;
          };
        }
        var blockedUsersOpened = 0;
        var interestTestOpened = 0;
        var signOuts = 0;
        var back = 0;
        await tester.pumpWidget(
          ListenableBuilder(
            listenable: Listenable.merge([locale, theme]),
            builder: (context, _) => MaterialApp(
              locale: locale.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: theme.mode,
              home: ProfileSettingsScreen(
                user: profileUser,
                repository: repository,
                localeController: locale,
                themeModeController: theme,
                onBack: () => back++,
                onSignOut: () async => signOuts++,
                onDeleteAccount: () async {},
                onOpenBlockedUsers: () => blockedUsersOpened++,
                onOpenInterestTest: () => interestTestOpened++,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(savingLanguage ? 'English' : 'Fosc'));
        await tester.pumpAndSettle();
        if (savingLanguage) await started.future;
        expect(pending.isCompleted, isFalse);

        // The other local selector stays interactive too.
        final themeChoice = find.descendant(
          of: find.byKey(const ValueKey('settings-theme')),
          matching: find.byType(SegmentedButton<String>),
        );
        expect(
          tester
              .widget<SegmentedButton<String>>(themeChoice)
              .onSelectionChanged,
          isNotNull,
        );
        if (savingLanguage) {
          await tester.tap(find.text('Dark'));
        } else {
          await tester.tap(find.text('English'));
        }
        await tester.pumpAndSettle();
        expect(theme.mode, ThemeMode.dark);
        expect(locale.locale, const Locale('en'));

        Future<void> show(Finder target) async {
          await tester.scrollUntilVisible(
            target,
            180,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
        }

        final privacy = find.byKey(
          const ValueKey('profile-preference-showMyPlans'),
        );
        await show(privacy);
        expect(tester.widget<SwitchListTile>(privacy).onChanged, isNotNull);
        await tester.tap(privacy);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(privacy).value, isTrue);
        final blocked = find.byKey(const ValueKey('settings-blocked-users'));
        await show(blocked);
        await tester.tap(blocked);
        expect(blockedUsersOpened, 1);

        final reminder = find.byKey(
          const ValueKey('profile-preference-reminders'),
        );
        await show(reminder);
        await tester.tap(reminder);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(reminder).value, isFalse);
        final interest = find.byKey(const ValueKey('profile-interest-test'));
        await show(interest);
        await tester.tap(interest);
        expect(interestTestOpened, 1);
        final signOut = find.byKey(const ValueKey('profile-sign-out'));
        await show(signOut);
        await tester.tap(signOut);
        await tester.pumpAndSettle();
        expect(signOuts, 1);
        final delete = find.byKey(const ValueKey('profile-delete-account'));
        await show(delete);
        expect(tester.widget<ListTile>(delete).onTap, isNotNull);
        await tester.tap(find.byIcon(Icons.arrow_back));
        expect(back, 1);
        expect(pending.isCompleted, isFalse);
        pending.complete();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
}
