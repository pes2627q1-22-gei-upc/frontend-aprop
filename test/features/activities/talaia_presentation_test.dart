import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/activities/presentation/screens/activity_details_screen.dart';
import 'package:aprop/features/activities/presentation/view_models/enrollment_view_model.dart';
import 'package:aprop/features/activities/presentation/widgets/activity_card.dart';
import 'package:aprop/features/agenda/presentation/widgets/agenda_plan_card.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_activity_repository.dart';
import 'fake_enrollment_repository.dart';
import 'talaia_event_fixture.dart';

void main() {
  final activity = activityFromJson(talaiaEvent());
  const translations = [
    ('ca', 'Extern', 'Font: Talaia', 'Astronomia'),
    ('es', 'Externo', 'Fuente: Talaia', 'Astronomía'),
    ('en', 'External', 'Source: Talaia', 'Astronomy'),
  ];
  for (final (language, badge, source, category) in translations) {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('List and Agenda: $language dark=$dark scale=$scale', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          var opened = 0;
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(language),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: dark ? AppTheme.dark : AppTheme.light,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: ListView(
                  children: [
                    ActivityCard(activity: activity, onTap: () => opened++),
                    AgendaPlanCard(activity: activity, onTap: () => opened++),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final list = find.byType(ActivityCard);
          expect(
            find.descendant(of: list, matching: find.text(badge)),
            findsOneWidget,
          );
          expect(
            find.descendant(of: list, matching: find.text(source)),
            findsOneWidget,
          );
          expect(
            find.descendant(of: list, matching: find.text(category)),
            findsOneWidget,
          );
          expect(
            find.descendant(of: list, matching: find.text('Barcelona')),
            findsOneWidget,
          );
          await tester.tap(
            find.descendant(of: list, matching: find.text(activity.title)),
          );
          expect(opened, 1);
          await tester.scrollUntilVisible(
            find.byType(AgendaPlanCard),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          final agenda = find.byType(AgendaPlanCard);
          expect(
            find.descendant(of: agenda, matching: find.text(badge)),
            findsOneWidget,
          );
          expect(
            find.descendant(of: agenda, matching: find.text(source)),
            findsOneWidget,
          );
          expect(
            find.descendant(of: agenda, matching: find.text('Barcelona')),
            findsOneWidget,
          );
          expect(find.textContaining('Generalitat'), findsNothing);
          expect(find.textContaining('Publicat per'), findsNothing);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets(
    'Details identify Talaia and retain the original UTC peak description',
    (tester) async {
      final enrollments = FakeEnrollmentRepository()..emit('test-user', {});
      final vm = EnrollmentViewModel(
        userId: 'test-user',
        repository: enrollments,
      )..load();
      addTearDown(() async {
        vm.dispose();
        await enrollments.dispose();
      });
      final repository = FakeActivityRepository()
        ..findActivity = (_) async => activity;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ActivityDetailsScreen(
            activityId: activity.id,
            repository: repository,
            enrollmentViewModel: vm,
            clock: () => DateTime(2026, 11, 1),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Extern'), findsOneWidget);
      expect(find.text('Font: Talaia'), findsOneWidget);
      expect(
        find.textContaining('Moment màxim: 14 de novembre 2026, 21:30 UTC'),
        findsOneWidget,
      );
      expect(find.textContaining('Generalitat'), findsNothing);
      expect(find.text('Editar activitat'), findsNothing);
      expect(find.text('Cancel·lar l’activitat'), findsNothing);
      expect(find.text('M’hi apunto'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
