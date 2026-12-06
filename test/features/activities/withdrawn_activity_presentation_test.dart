import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/activities/presentation/screens/activity_details_screen.dart';
import 'package:aprop/features/activities/presentation/view_models/enrollment_view_model.dart';
import 'package:aprop/features/activities/presentation/widgets/enrollment_action.dart';
import 'package:aprop/features/agenda/presentation/widgets/agenda_plan_card.dart';
import 'package:aprop/features/notifications/models/app_notification.dart';
import 'package:aprop/features/notifications/presentation/widgets/notification_card.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_activity_repository.dart';
import 'fake_enrollment_repository.dart';
import 'withdrawn_event_fixture.dart';

void main() {
  final activity = activityFromJson(withdrawnEvent());
  for (final language in ['ca', 'es', 'en']) {
    for (final dark in [false, true]) {
      for (final large in [false, true]) {
        testWidgets(
          'Withdrawn Agenda and notice in $language dark=$dark large=$large',
          (tester) async {
            final old = LocaleController.active;
            LocaleController.active = Locale(language);
            addTearDown(() => LocaleController.active = old);
            final l10n = lookupAppLocalizations(Locale(language));
            tester.view.physicalSize = Size(large ? 320 : 390, 844);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            final repo = FakeEnrollmentRepository()..emit('u', {'7'});
            final vm = EnrollmentViewModel(userId: 'u', repository: repo)
              ..load();
            addTearDown(() async {
              vm.dispose();
              await repo.dispose();
            });
            final notice = AppNotification.activity(
              id: 'n',
              type: NotificationType.ratingReminder,
              receivedAt: DateTime(2026, 12, 5),
              activity: activity,
            );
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
                  body: ListView(
                    children: [
                      AgendaPlanCard(activity: activity, onTap: () {}),
                      NotificationCard(
                        notification: notice,
                        onOpen: () {},
                        onRespond: (_) {},
                        profileAvailable: false,
                      ),
                      EnrollmentAction(
                        viewModel: vm,
                        activityId: '7',
                        activityTitle: activity.title,
                        state: activity.state,
                      ),
                    ],
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            for (final type in [
              AgendaPlanCard,
              NotificationCard,
              EnrollmentAction,
            ]) {
              await tester.scrollUntilVisible(
                find.byType(type),
                200,
                scrollable: find.byType(Scrollable).first,
              );
              expect(
                find.descendant(
                  of: find.byType(type),
                  matching: find.text(l10n.activityWithdrawnBadge),
                ),
                findsOneWidget,
              );
            }
            expect(find.text(l10n.activityCancelledBadge), findsNothing);
            expect(
              find.byKey(const ValueKey('notification-rate-n')),
              findsNothing,
            );
            expect(find.text(l10n.enrollSignUp), findsNothing);
            expect(find.text(l10n.enrollLeave), findsNothing);
            expect(repo.enrolledRequests, isEmpty);
            expect(repo.unenrolledRequests, isEmpty);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
  testWidgets(
    'Withdrawn detail has context and no editing, cancellation, signup or chat',
    (tester) async {
      final repository = FakeActivityRepository()
        ..findActivity = (_) async => activity;
      final enrolled = FakeEnrollmentRepository()..emit('u', {'7'});
      final vm = EnrollmentViewModel(userId: 'u', repository: enrolled)..load();
      addTearDown(() async {
        vm.dispose();
        await enrolled.dispose();
      });
      var edited = 0;
      var cancelled = 0;
      var chatted = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ActivityDetailsScreen(
            activityId: '7',
            repository: repository,
            enrollmentViewModel: vm,
            canEdit: (_) => true,
            onEdit: (_) async {
              edited++;
              return true;
            },
            onCancel: (_) async {
              cancelled++;
              return true;
            },
            onOpenChat: (_) => chatted++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Retirat'), findsOneWidget);
      expect(find.text('M’hi apunto'), findsNothing);
      expect(find.byTooltip('Edita l’activitat'), findsNothing);
      expect(find.text(currentL10n.activityWithdrawnInfo), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(currentL10n.actChat),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final chat = find.widgetWithText(OutlinedButton, currentL10n.actChat);
      expect(tester.widget<OutlinedButton>(chat).onPressed, isNull);
      expect(find.byKey(const ValueKey('activity-cancel')), findsNothing);
      expect(edited + cancelled + chatted, 0);
      expect(vm.isEnrolled('7'), isTrue);
      expect(vm.isWithdrawn('7'), isTrue);
    },
  );
}
