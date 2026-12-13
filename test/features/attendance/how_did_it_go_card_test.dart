import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/agenda/presentation/screens/agenda_screen.dart';
import 'package:aprop/features/agenda/presentation/widgets/month_calendar.dart';
import 'package:aprop/features/attendance/presentation/view_models/attendance_view_model.dart';
import 'package:aprop/features/attendance/repositories/attendance_repository.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../activities/fake_activity_repository.dart';
import '../activities/fake_enrollment_repository.dart';
import '../agenda/agenda_test_data.dart';

/// Nobody has answered yet: every eligible plan is asked about.
class _NoAnswers implements AttendanceRepository {
  @override
  Future<bool?> getAttendance({
    required String userId,
    required String activityId,
  }) async => null;

  @override
  Future<void> setAttendance({
    required String userId,
    required String activityId,
    required bool? attended,
  }) async {}
}

Activity _plan(
  String id,
  DateTime startsAt, {
  String? title,
  DateTime? endsAt,
  bool isPermanent = false,
  String? schedule,
}) => Activity(
  id: id,
  title: title ?? 'Pla $id',
  category: 'Música',
  municipality: 'Barcelona',
  startsAt: startsAt,
  endsAt: endsAt,
  isPermanent: isPermanent,
  imageAsset: 'assets/images/jazz_al_parc.jpg',
  source: ActivitySource.culturalAgenda,
  schedule: schedule,
);

/// «Com va anar?» in the Agenda (#64, #367). «Today» is 26 September 2026, 9 h.
void main() {
  late FakeEnrollmentRepository enrollments;
  late FakeActivityRepository activities;
  late AttendanceViewModel attendance;

  setUp(() {
    enrollments = FakeEnrollmentRepository();
    activities = FakeActivityRepository();
    attendance = AttendanceViewModel(
      userId: agendaUserId,
      repository: _NoAnswers(),
    );
  });

  tearDown(() {
    attendance.dispose();
    enrollments.dispose();
  });

  Future<void> pumpAgenda(
    WidgetTester tester,
    List<Activity> plans, {
    Size size = const Size(390, 844),
    Locale locale = LocaleController.defaultLocale,
  }) async {
    final previousLocale = LocaleController.active;
    LocaleController.active = locale;
    addTearDown(() => LocaleController.active = previousLocale);
    final byId = {for (final plan in plans) plan.id: plan};
    activities.findActivity = (id) async => byId[id];
    enrollments.emit(agendaUserId, byId.keys.toSet());
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        key: ValueKey(locale.languageCode),
        theme: AppTheme.light,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          appBar: AppBar(title: const Text('Agenda')),
          bottomNavigationBar: NavigationBar(
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home), label: 'Inici'),
              NavigationDestination(icon: Icon(Icons.event), label: 'Agenda'),
            ],
          ),
          body: AgendaScreen(
            userId: agendaUserId,
            enrollmentRepository: enrollments,
            activityRepository: activities,
            onActivitySelected: (_) {},
            attendanceViewModel: attendance,
            now: agendaToday,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder question(String id) => find.byKey(ValueKey('how-did-it-go-$id'));

  testWidgets('No pregunta per un pla d’avui que encara no ha començat', (
    tester,
  ) async {
    await pumpAgenda(tester, [
      // The backend keeps only the day (DP-029).
      _plan('no-hour', DateTime(2026, 9, 26)),
      _plan('tonight', DateTime(2026, 9, 26), schedule: 'A les 20 h'),
      _plan('this-morning', DateTime(2026, 9, 26), schedule: '8.30 h'),
      _plan('yesterday', DateTime(2026, 9, 25)),
    ]);

    expect(question('this-morning'), findsOneWidget);
    expect(question('yesterday'), findsNothing);
    expect(question('tonight'), findsNothing);
    expect(question('no-hour'), findsNothing);

    await tester.tap(find.text('Veure’n 1 més'));
    await tester.pumpAndSettle();
    expect(question('yesterday'), findsOneWidget);
    expect(question('tonight'), findsNothing);
    expect(question('no-hour'), findsNothing);
  });

  testWidgets('Amb molts plans en mostra un i la resta, en demanar-los', (
    tester,
  ) async {
    await pumpAgenda(tester, [
      for (var day = 20; day <= 24; day++)
        _plan('day-$day', DateTime(2026, 9, day, 19)),
    ]);

    // Newest first, collapsed to a single question so the calendar stays in view.
    expect(question('day-24'), findsOneWidget);
    expect(question('day-23'), findsNothing);
    expect(question('day-22'), findsNothing);
    expect(question('day-21'), findsNothing);
    expect(question('day-20'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('how-did-it-go-count')),
        matching: find.text('5'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Veure’n 4 més'));
    await tester.pumpAndSettle();
    expect(question('day-23'), findsOneWidget);
    expect(question('day-22'), findsOneWidget);
    expect(question('day-21'), findsOneWidget);
    expect(question('day-20'), findsOneWidget);

    // Five questions do not fit: the button is further down.
    await tester.ensureVisible(find.text('Veure’n menys'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Veure’n menys'));
    await tester.pumpAndSettle();
    expect(question('day-23'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Amb un sol pla no hi ha «Veure’n més» ni comptador', (
    tester,
  ) async {
    await pumpAgenda(tester, [_plan('day-24', DateTime(2026, 9, 24, 19))]);

    expect(question('day-24'), findsOneWidget);
    expect(find.byKey(const ValueKey('how-did-it-go-more')), findsNothing);
    expect(find.byKey(const ValueKey('how-did-it-go-count')), findsNothing);
  });

  testWidgets(
    'En mòbil (390×844) el bloc és compacte i deixa el calendari visible',
    (tester) async {
      await pumpAgenda(tester, [
        _plan('day-24', DateTime(2026, 9, 24, 19)),
        _plan('day-23', DateTime(2026, 9, 23, 19)),
      ]);

      final cardRect = tester.getRect(
        find.byKey(const ValueKey('how-did-it-go')),
      );
      final calendarRect = tester.getRect(find.byType(MonthCalendar));
      final navTop = tester.getTopLeft(find.byType(NavigationBar)).dy;

      // One compact question plus a 48 px «Veure’n més», well under half the
      // content area (the old card was ~456 px and pushed the month off-screen).
      expect(cardRect.height, lessThanOrEqualTo(320));
      expect(calendarRect.top, lessThan(400));
      expect(calendarRect.bottom, lessThanOrEqualTo(navTop));
    },
  );

  testWidgets('La capçalera plega i desplega la targeta sencera', (
    tester,
  ) async {
    await pumpAgenda(tester, [
      _plan('day-24', DateTime(2026, 9, 24, 19)),
      _plan('day-23', DateTime(2026, 9, 23, 19)),
    ]);

    final openHeight = tester
        .getSize(find.byKey(const ValueKey('how-did-it-go')))
        .height;

    await tester.tap(find.byKey(const ValueKey('how-did-it-go-toggle')));
    await tester.pumpAndSettle();

    expect(find.text('Com va anar?'), findsOneWidget);
    expect(find.byKey(const ValueKey('how-did-it-go-count')), findsOneWidget);
    expect(question('day-24'), findsNothing);
    expect(find.byKey(const ValueKey('how-did-it-go-more')), findsNothing);
    final collapsedHeight = tester
        .getSize(find.byKey(const ValueKey('how-did-it-go')))
        .height;
    expect(collapsedHeight, lessThan(80));
    expect(collapsedHeight, lessThan(openHeight));

    await tester.tap(find.byKey(const ValueKey('how-did-it-go-toggle')));
    await tester.pumpAndSettle();
    expect(question('day-24'), findsOneWidget);
    expect(find.text('Veure’n 1 més'), findsOneWidget);
  });

  testWidgets(
    'Les exposicions en curs i permanents van al final: només surten soles o en desplegar',
    (tester) async {
      final ongoing = _plan(
        'ongoing-expo',
        DateTime(2026, 9, 1),
        title: 'Exposició oberta',
        endsAt: DateTime(2026, 10, 15),
      );
      final permanent = _plan(
        'permanent-museum',
        DateTime(2020, 1, 1),
        title: 'Museu permanent',
        isPermanent: true,
      );
      await pumpAgenda(tester, [
        ongoing,
        permanent,
        _plan(
          'ended-expo',
          DateTime(2026, 8, 1),
          title: 'Exposició acabada',
          endsAt: DateTime(2026, 9, 25),
        ),
      ]);

      expect(question('ended-expo'), findsOneWidget);
      expect(question('ongoing-expo'), findsNothing);
      expect(question('permanent-museum'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('how-did-it-go-more')));
      await tester.pumpAndSettle();
      expect(question('ongoing-expo'), findsOneWidget);
      expect(question('permanent-museum'), findsOneWidget);

      await pumpAgenda(tester, [ongoing]);
      expect(question('ongoing-expo'), findsOneWidget);
    },
  );

  testWidgets('Localitza el plegat en castellà i anglès sense desbordament', (
    tester,
  ) async {
    await pumpAgenda(tester, [
      _plan('day-24', DateTime(2026, 9, 24, 19)),
    ], locale: const Locale('es'));
    expect(find.byTooltip('Plegar «¿Qué tal fue?»'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('how-did-it-go-toggle')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Desplegar «¿Qué tal fue?»'), findsOneWidget);

    await pumpAgenda(tester, [
      _plan('day-24', DateTime(2026, 9, 24, 19)),
    ], locale: const Locale('en'));
    expect(find.byTooltip('Collapse “How did it go?”'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('how-did-it-go-toggle')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Expand “How did it go?”'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
