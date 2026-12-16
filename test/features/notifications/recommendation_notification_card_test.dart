import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/notifications/models/app_notification.dart';
import 'package:aprop/features/notifications/presentation/widgets/notification_card.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../activities/backend_event_fixture.dart';

void main() {
  final activity = activityFromJson({
    ...backendEvent(7),
    'schedule': '19.00 h',
  });
  final notice = AppNotification.activity(
    id: 'recommendation',
    type: NotificationType.recommendation,
    receivedAt: DateTime(2026, 12, 5, 12),
    activity: activity,
  );
  for (final (language, category) in [
    ('ca', 'Música +1'),
    ('es', 'Música +1'),
    ('en', 'Music +1'),
  ]) {
    for (final dark in [false, true]) {
      for (final large in [false, true]) {
        testWidgets(
          '#130 recommendation in $language, dark=$dark, large=$large',
          (tester) async {
            final oldLocale = LocaleController.active;
            LocaleController.active = Locale(language);
            addTearDown(() => LocaleController.active = oldLocale);
            final l10n = lookupAppLocalizations(Locale(language));
            tester.view.physicalSize = Size(large ? 320 : 390, 844);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            var opened = 0;
            final responses = <bool>[];
            await tester.pumpWidget(
              MaterialApp(
                locale: Locale(language),
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                theme: dark ? AppTheme.dark : AppTheme.light,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(large ? 2 : 1)),
                  child: child!,
                ),
                home: Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: NotificationCard(
                      notification: notice,
                      profileAvailable: true,
                      onOpen: () => opened++,
                      onRespond: responses.add,
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(
              find.text(l10n.notifMessageRecommendationFor(activity.title)),
              findsOneWidget,
            );
            expect(find.text(l10n.notifCategoryRecommendation), findsOneWidget);
            expect(find.text('$category · Girona'), findsOneWidget);
            expect(find.textContaining('19.00'), findsOneWidget);
            expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);
            expect(find.byIcon(Icons.chevron_right), findsOneWidget);
            expect(
              find.byKey(const ValueKey('notification-unread-recommendation')),
              findsOneWidget,
            );
            expect(find.text(l10n.enrollSignUp), findsNothing);
            expect(find.text(l10n.notifAccept), findsNothing);
            expect(find.text(l10n.notifDecline), findsNothing);
            final message = find.text(
              l10n.notifMessageRecommendationFor(activity.title),
            );
            await tester.ensureVisible(message);
            await tester.tap(message);
            expect(opened, 1);
            expect(responses, isEmpty);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
