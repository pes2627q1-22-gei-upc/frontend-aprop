import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/auth/presentation/screens/deactivated_account_screen.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final language in ['ca', 'es', 'en']) {
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        '$language $theme at 320px with 2x text preserves notice and actions',
        (tester) async {
          tester.view.physicalSize = const Size(320, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          var continues = 0;
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: theme,
              locale: Locale(language),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(2)),
                child: child!,
              ),
              home: DeactivatedAccountScreen(
                isClosing: false,
                signOutFailed: false,
                onRetry: () {},
                onContinue: () => continues++,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final button = find.byKey(const ValueKey('deactivated-return-login'));
          await tester.ensureVisible(button);
          await tester.tap(button);
          expect(continues, 1);
          expect(find.byType(NavigationBar), findsNothing);
        },
      );
    }
  }
  testWidgets('closing and failed cleanup never offer premature login', (
    tester,
  ) async {
    var retries = 0;
    Widget app(bool busy, bool failed) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('ca'),
      home: DeactivatedAccountScreen(
        isClosing: busy,
        signOutFailed: failed,
        onRetry: () => retries++,
        onContinue: null,
      ),
    );
    await tester.pumpWidget(app(true, false));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      find.byKey(const ValueKey('deactivated-return-login')),
      findsNothing,
    );
    await tester.pumpWidget(app(false, true));
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.text('Tornar a tancar la sessió'));
    expect(retries, 1);
  });
}
