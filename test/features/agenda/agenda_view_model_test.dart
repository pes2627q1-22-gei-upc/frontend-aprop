import 'dart:async';

import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/agenda/presentation/view_models/agenda_view_model.dart';
import 'package:aprop/features/agenda/repositories/planned_day_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../activities/fake_activity_repository.dart';
import '../activities/fake_enrollment_repository.dart';
import 'agenda_test_data.dart';

class _FakePlannedDayRepository implements PlannedDayRepository {
  final Map<String, Map<String, DateTime>> _store = {};

  @override
  Future<Map<String, DateTime>> loadPlannedDays(String userId) async =>
      Map.unmodifiable(_store[userId] ?? const {});

  @override
  Future<void> savePlannedDay({
    required String userId,
    required String activityId,
    required DateTime day,
  }) async {
    _store.putIfAbsent(userId, () => {})[activityId] = DateTime(
      day.year,
      day.month,
      day.day,
    );
  }

  @override
  Future<void> clearPlannedDay({
    required String userId,
    required String activityId,
  }) async {
    _store[userId]?.remove(activityId);
  }
}

class _SlowPlannedDayRepository extends _FakePlannedDayRepository {
  final _loaded = Completer<Map<String, DateTime>>();

  void complete(Map<String, DateTime> days) => _loaded.complete(days);

  @override
  Future<Map<String, DateTime>> loadPlannedDays(String userId) =>
      _loaded.future;
}

void main() {
  late FakeEnrollmentRepository enrollments;
  late FakeActivityRepository activities;
  late AgendaViewModel viewModel;

  setUp(() {
    enrollments = FakeEnrollmentRepository();
    activities = agendaActivityRepository();
    viewModel = AgendaViewModel(
      userId: agendaUserId,
      enrollmentRepository: enrollments,
      activityRepository: activities,
      now: agendaToday,
    );
  });

  tearDown(() async {
    viewModel.dispose();
    await enrollments.dispose();
  });

  List<String> selectedIds() =>
      viewModel.selectedDayPlans.map((activity) => activity.id).toList();

  test('Starts on today and its month', () {
    expect(viewModel.today, DateTime(2026, 9, 26));
    expect(viewModel.selectedDay, DateTime(2026, 9, 26));
    expect(viewModel.visibleMonth, DateTime(2026, 9));
    expect(viewModel.hasLoaded, isFalse);
    expect(viewModel.hasAnyPlans, isFalse);
    expect(viewModel.upcomingPlanGroups, isEmpty);
    expect(viewModel.pastPlanGroups, isEmpty);
  });

  test('Loads own plans grouped by day and sorted by start time', () async {
    enrollments.emit(agendaUserId, {'jazz', 'cinema', 'theatre'});
    final load = viewModel.load();
    expect(viewModel.isLoading, isTrue);
    await load;
    await pumpEventQueue();

    expect(viewModel.isLoading, isFalse);
    expect(viewModel.hasLoaded, isTrue);
    expect(viewModel.hasAnyPlans, isTrue);
    expect(enrollments.watchedUsers, [agendaUserId]);
    expect(selectedIds(), ['cinema', 'jazz']);
    expect(viewModel.plansOn(DateTime(2026, 9, 27, 15)).map((a) => a.id), [
      'theatre',
    ]);
    expect(viewModel.plansOn(DateTime(2026, 9, 28)), isEmpty);
    expect(viewModel.hasPlansOn(DateTime(2026, 9, 26, 23)), isTrue);
    expect(viewModel.hasPlansOn(DateTime(2026, 9, 27)), isTrue);
    expect(viewModel.hasPlansOn(DateTime(2026, 9, 28)), isFalse);
  });

  test(
    'Splits upcoming plans chronologically and past plans newest-day first',
    () async {
      enrollments.emit(agendaUserId, {
        'next-year',
        'october',
        'jazz',
        'cinema',
        'theatre',
        'past-early',
        'past-recent',
      });
      await viewModel.load();
      await pumpEventQueue();

      expect(viewModel.upcomingPlanGroups.map((g) => g.day).toList(), [
        DateTime(2026, 9, 26),
        DateTime(2026, 9, 27),
        DateTime(2026, 10, 3),
        DateTime(2027, 1, 15),
      ]);
      expect(viewModel.upcomingPlans.map((a) => a.id).toList(), [
        'cinema',
        'jazz',
        'theatre',
        'october',
        'next-year',
      ]);

      expect(viewModel.pastPlanGroups.map((g) => g.day).toList(), [
        DateTime(2026, 9, 25),
        DateTime(2026, 9, 10),
      ]);
      expect(viewModel.pastPlans.map((a) => a.id).toList(), [
        'past-recent',
        'past-early',
      ]);
    },
  );

  test(
    'Keeps earlier-today plans in upcoming so same-day events stay visible',
    () async {
      final earlierToday = agendaActivity(
        'earlier-today',
        DateTime(2026, 9, 26, 7, 30),
        title: 'Matinal',
      );
      activities.findActivity = (id) async =>
          id == 'earlier-today' ? earlierToday : agendaCatalogue[id];
      enrollments.emit(agendaUserId, {'earlier-today', 'past-recent'});
      await viewModel.load();
      await pumpEventQueue();

      expect(viewModel.upcomingPlans.map((a) => a.id), ['earlier-today']);
      expect(viewModel.pastPlans.map((a) => a.id), ['past-recent']);
    },
  );

  test('Orders same-day midnight backend plans by schedule hour', () async {
    final evening = agendaActivity(
      'evening',
      DateTime(2026, 9, 26),
      schedule: 'A les 20 h',
    );
    final morning = agendaActivity(
      'morning',
      DateTime(2026, 9, 26),
      schedule: '10.30 h',
    );
    activities.findActivity = (id) async => switch (id) {
      'evening' => evening,
      'morning' => morning,
      _ => null,
    };
    enrollments.emit(agendaUserId, {'evening', 'morning'});
    await viewModel.load();
    await pumpEventQueue();

    expect(viewModel.plansOn(DateTime(2026, 9, 26)).map((a) => a.id), [
      'morning',
      'evening',
    ]);
  });

  test('Selecting a day updates its plans immediately', () async {
    enrollments.emit(agendaUserId, {'jazz', 'theatre'});
    await viewModel.load();
    await pumpEventQueue();
    var notifications = 0;
    viewModel.addListener(() => notifications++);

    viewModel.selectDay(DateTime(2026, 9, 27));
    expect(selectedIds(), ['theatre']);
    viewModel.selectDay(DateTime(2026, 9, 28));
    expect(viewModel.selectedDayPlans, isEmpty);
    viewModel.selectDay(DateTime(2026, 9, 28, 12));
    expect(notifications, 2);
  });

  test('Navigates between months across years', () {
    viewModel.showNextMonth();
    expect(viewModel.visibleMonth, DateTime(2026, 10));
    for (var i = 0; i < 3; i++) {
      viewModel.showNextMonth();
    }
    expect(viewModel.visibleMonth, DateTime(2027, 1));
    viewModel.showPreviousMonth();
    expect(viewModel.visibleMonth, DateTime(2026, 12));
    expect(viewModel.selectedDay, DateTime(2026, 9, 26));
  });

  test('Selecting a day of another month shows that month', () {
    viewModel.selectDay(DateTime(2026, 10, 3));
    expect(viewModel.visibleMonth, DateTime(2026, 10));
  });

  test(
    'New enrollments and removals update upcoming and past lists live',
    () async {
      await viewModel.load();
      await pumpEventQueue();
      expect(viewModel.selectedDayPlans, isEmpty);
      expect(viewModel.hasAnyPlans, isFalse);

      enrollments.emit(agendaUserId, {'jazz', 'past-recent'});
      await pumpEventQueue();
      expect(selectedIds(), ['jazz']);
      expect(viewModel.upcomingPlans.map((a) => a.id), ['jazz']);
      expect(viewModel.pastPlans.map((a) => a.id), ['past-recent']);
      expect(activities.requestedIds, ['jazz', 'past-recent']);

      enrollments.emit(agendaUserId, {'jazz', 'cinema', 'october'});
      await pumpEventQueue();
      expect(selectedIds(), ['cinema', 'jazz']);
      expect(viewModel.upcomingPlans.map((a) => a.id), [
        'cinema',
        'jazz',
        'october',
      ]);
      expect(viewModel.pastPlans, isEmpty);
      expect(activities.requestedIds, [
        'jazz',
        'past-recent',
        'cinema',
        'october',
      ]);
    },
  );

  test('Skips enrollments whose activity no longer exists', () async {
    enrollments.emit(agendaUserId, {'jazz', 'deleted'});
    await viewModel.load();
    await pumpEventQueue();
    expect(selectedIds(), ['jazz']);
    expect(viewModel.upcomingPlans.map((a) => a.id), ['jazz']);
    expect(viewModel.errorMessage, isNull);
  });

  test('A read failure shows an error and retry recovers', () async {
    enrollments.failReads = true;
    await viewModel.load();
    await pumpEventQueue();
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, contains('No hem pogut carregar'));

    enrollments.failReads = false;
    enrollments.emit(agendaUserId, {'jazz'});
    await viewModel.load();
    await pumpEventQueue();
    expect(viewModel.errorMessage, isNull);
    expect(selectedIds(), ['jazz']);
    expect(viewModel.upcomingPlans.map((a) => a.id), ['jazz']);
  });

  test('An activity lookup failure shows an error', () async {
    activities.findActivity = (id) async => throw StateError('Offline');
    enrollments.emit(agendaUserId, {'jazz'});
    await viewModel.load();
    await pumpEventQueue();
    expect(viewModel.errorMessage, isNotNull);
    expect(viewModel.hasLoaded, isFalse);
  });

  test('Repeated loads while loading are ignored', () async {
    final first = viewModel.load();
    final second = viewModel.load();
    await Future.wait([first, second]);
    await pumpEventQueue();
    expect(enrollments.watchedUsers, [agendaUserId]);
  });

  test('Ignores lookups that complete after dispose', () async {
    final lookup = Completer<void>();
    activities.findActivity = (id) async {
      await lookup.future;
      return agendaCatalogue[id];
    };
    enrollments.emit(agendaUserId, {'jazz'});
    final disposed = AgendaViewModel(
      userId: agendaUserId,
      enrollmentRepository: enrollments,
      activityRepository: activities,
      now: agendaToday,
    );
    var notifications = 0;
    disposed.addListener(() => notifications++);
    await disposed.load();
    await pumpEventQueue();
    final beforeDispose = notifications;

    disposed.dispose();
    lookup.complete();
    await pumpEventQueue();
    expect(notifications, beforeDispose);
  });

  test('A short multi-day plan shows on every day with its position', () async {
    final festival = Activity(
      id: 'fest',
      title: 'Festival',
      category: 'Música',
      municipality: 'Barcelona',
      startsAt: DateTime(2026, 9, 27, 18),
      endsAt: DateTime(2026, 9, 28, 23),
      imageAsset: 'assets/images/jazz_al_parc.jpg',
      source: ActivitySource.culturalAgenda,
    );
    activities.findActivity = (id) async => id == 'fest' ? festival : null;
    enrollments.emit(agendaUserId, {'fest'});
    await viewModel.load();
    await pumpEventQueue();

    expect(viewModel.hasPlansOn(DateTime(2026, 9, 27)), isTrue);
    expect(viewModel.hasPlansOn(DateTime(2026, 9, 28)), isTrue);
    expect(viewModel.dayPosition(festival, DateTime(2026, 9, 28)), (
      day: 2,
      of: 2,
    ));
    expect(viewModel.upcomingPlans.length, 2);
    expect(viewModel.startedPlans.length, lessThanOrEqualTo(1));
    expect(AgendaViewModel.isLongDuration(festival), isFalse);
    expect(viewModel.canChoosePlannedDay(festival), isFalse);
  });

  test('Ongoing long-duration exhibition defaults to today and can be moved to a chosen day', () async {
    final plannedDays = _FakePlannedDayRepository();
    final expo = Activity(
      id: 'expo',
      title: 'Exposició de tardor',
      category: 'Exposicions',
      municipality: 'Barcelona',
      startsAt: DateTime(2025, 11, 25),
      endsAt: DateTime(2026, 12, 31),
      imageAsset: 'assets/images/jazz_al_parc.jpg',
      source: ActivitySource.culturalAgenda,
    );
    activities.findActivity = (id) async => id == 'expo' ? expo : null;
    enrollments.emit(agendaUserId, {'expo'});

    final vm = AgendaViewModel(
      userId: agendaUserId,
      enrollmentRepository: enrollments,
      activityRepository: activities,
      plannedDayRepository: plannedDays,
      now: agendaToday,
    );
    addTearDown(vm.dispose);

    await vm.load();
    await pumpEventQueue();

    expect(AgendaViewModel.isLongDuration(expo), isTrue);
    expect(vm.canChoosePlannedDay(expo), isTrue);
    expect(vm.hasChosenPlannedDay(expo), isFalse);
    expect(vm.selectableDateRange(expo), (
      firstDate: DateTime(2026, 9, 26),
      lastDate: DateTime(2026, 12, 31),
    ));
    // Defaults to today so the current month has a plan indicator instead of
    // stranding the exhibition on 25 Nov 2025.
    expect(vm.hasPlansOn(DateTime(2026, 9, 26)), isTrue);
    expect(vm.hasPlansOn(DateTime(2025, 11, 25)), isFalse);
    expect(vm.upcomingPlanGroups.map((g) => g.day), [DateTime(2026, 9, 26)]);

    await vm.setPlannedDay('expo', DateTime(2026, 10, 12));

    expect(vm.hasChosenPlannedDay(expo), isTrue);
    expect(vm.plannedDayFor(expo), DateTime(2026, 10, 12));
    expect(vm.hasPlansOn(DateTime(2026, 9, 26)), isFalse);
    expect(vm.hasPlansOn(DateTime(2026, 10, 12)), isTrue);
    expect(vm.selectedDay, DateTime(2026, 10, 12));
    expect(vm.visibleMonth, DateTime(2026, 10));
    expect(vm.upcomingPlanGroups.map((g) => g.day), [DateTime(2026, 10, 12)]);

    // A new AgendaViewModel restores the persisted visit day.
    final restored = AgendaViewModel(
      userId: agendaUserId,
      enrollmentRepository: enrollments,
      activityRepository: activities,
      plannedDayRepository: plannedDays,
      now: agendaToday,
    );
    addTearDown(restored.dispose);
    await restored.load();
    await pumpEventQueue();

    expect(restored.hasChosenPlannedDay(expo), isTrue);
    expect(restored.hasPlansOn(DateTime(2026, 10, 12)), isTrue);
    expect(restored.hasPlansOn(DateTime(2026, 9, 26)), isFalse);
  });

  group('planned day lifecycle', () {
    final expo = Activity(
      id: 'expo',
      title: 'Exposició de tardor',
      category: 'Exposicions',
      municipality: 'Barcelona',
      startsAt: DateTime(2025, 11, 25),
      endsAt: DateTime(2026, 12, 31),
      imageAsset: 'assets/images/jazz_al_parc.jpg',
      source: ActivitySource.culturalAgenda,
    );

    AgendaViewModel build(
      PlannedDayRepository repository, {
      DateTime Function()? now,
    }) {
      activities.findActivity = (id) async => id == 'expo' ? expo : null;
      final vm = AgendaViewModel(
        userId: agendaUserId,
        enrollmentRepository: enrollments,
        activityRepository: activities,
        plannedDayRepository: repository,
        now: now ?? agendaToday,
      );
      addTearDown(vm.dispose);
      return vm;
    }

    test(
      'unenrolling clears the stored day so re-enrolling starts fresh',
      () async {
        final plannedDays = _FakePlannedDayRepository();
        enrollments.emit(agendaUserId, {'expo'});
        final vm = build(plannedDays);
        await vm.load();
        await pumpEventQueue();
        await vm.setPlannedDay('expo', DateTime(2026, 10, 12));
        expect(await plannedDays.loadPlannedDays(agendaUserId), isNotEmpty);

        enrollments.emit(agendaUserId, {});
        await pumpEventQueue();
        expect(await plannedDays.loadPlannedDays(agendaUserId), isEmpty);

        enrollments.emit(agendaUserId, {'expo'});
        await pumpEventQueue();
        expect(vm.hasChosenPlannedDay(expo), isFalse);
        expect(vm.hasPlansOn(DateTime(2026, 9, 26)), isTrue);
        expect(vm.hasPlansOn(DateTime(2026, 10, 12)), isFalse);
      },
    );

    test('a chosen day that has passed moves the plan to past plans', () async {
      final plannedDays = _FakePlannedDayRepository();
      var clock = agendaToday();
      enrollments.emit(agendaUserId, {'expo'});
      final vm = build(plannedDays, now: () => clock);
      await vm.load();
      await pumpEventQueue();
      await vm.setPlannedDay('expo', DateTime(2026, 10, 12));
      expect(vm.upcomingPlanGroups.map((g) => g.day), [DateTime(2026, 10, 12)]);

      // The exhibition is still on, but the chosen visit day is over.
      clock = DateTime(2026, 10, 20, 10);
      expect(vm.upcomingPlanGroups, isEmpty);
      expect(vm.pastPlanGroups.map((g) => g.day), [DateTime(2026, 10, 12)]);
    });

    test(
      'stored days loading after the plans are shown re-place them',
      () async {
        final slow = _SlowPlannedDayRepository();
        enrollments.emit(agendaUserId, {'expo'});
        final vm = build(slow);
        await vm.load();
        await pumpEventQueue();
        expect(vm.hasLoaded, isTrue);
        expect(vm.hasPlansOn(DateTime(2026, 9, 26)), isTrue);

        slow.complete({'expo': DateTime(2026, 10, 12)});
        await pumpEventQueue();
        expect(vm.hasChosenPlannedDay(expo), isTrue);
        expect(vm.hasPlansOn(DateTime(2026, 10, 12)), isTrue);
        expect(vm.hasPlansOn(DateTime(2026, 9, 26)), isFalse);
      },
    );
  });

  test('Permanent activities default to today when ongoing and allow picking a future day', () async {
    final permanent = Activity(
      id: 'perm',
      title: 'Col·lecció permanent',
      category: 'Exposicions',
      municipality: 'Girona',
      startsAt: DateTime(2025, 1, 10),
      isPermanent: true,
      imageAsset: 'assets/images/jazz_al_parc.jpg',
      source: ActivitySource.culturalAgenda,
    );
    activities.findActivity = (id) async => id == 'perm' ? permanent : null;
    enrollments.emit(agendaUserId, {'perm'});

    await viewModel.load();
    await pumpEventQueue();

    expect(AgendaViewModel.isLongDuration(permanent), isTrue);
    expect(viewModel.canChoosePlannedDay(permanent), isTrue);
    expect(viewModel.hasPlansOn(DateTime(2026, 9, 26)), isTrue);
    expect(viewModel.upcomingPlans.map((a) => a.id), ['perm']);
    expect(viewModel.pastPlans, isEmpty);

    await viewModel.setPlannedDay('perm', DateTime(2026, 11, 4));
    expect(viewModel.hasPlansOn(DateTime(2026, 11, 4)), isTrue);
    expect(viewModel.hasPlansOn(DateTime(2026, 9, 26)), isFalse);
  });

  test('Future long-duration activity defaults to its start day and ignores out-of-range days', () async {
    final futureExpo = Activity(
      id: 'future-expo',
      title: 'Mostra de tardor',
      category: 'Exposicions',
      municipality: 'Barcelona',
      startsAt: DateTime(2026, 10, 10),
      endsAt: DateTime(2026, 11, 30),
      imageAsset: 'assets/images/jazz_al_parc.jpg',
      source: ActivitySource.culturalAgenda,
    );
    activities.findActivity = (id) async =>
        id == 'future-expo' ? futureExpo : null;
    enrollments.emit(agendaUserId, {'future-expo'});

    await viewModel.load();
    await pumpEventQueue();

    expect(viewModel.hasPlansOn(DateTime(2026, 10, 10)), isTrue);
    expect(viewModel.selectableDateRange(futureExpo), (
      firstDate: DateTime(2026, 10, 10),
      lastDate: DateTime(2026, 11, 30),
    ));

    // Out-of-bounds day is rejected.
    await viewModel.setPlannedDay('future-expo', DateTime(2026, 12, 5));
    expect(viewModel.hasChosenPlannedDay(futureExpo), isFalse);
    expect(viewModel.hasPlansOn(DateTime(2026, 10, 10)), isTrue);
  });

  test('Ended, cancelled and withdrawn long-duration activities cannot choose a day', () async {
    final ended = Activity(
      id: 'ended',
      title: 'Antiga',
      category: 'Exposicions',
      municipality: 'Barcelona',
      startsAt: DateTime(2026, 6, 1),
      endsAt: DateTime(2026, 8, 31),
      imageAsset: 'assets/images/jazz_al_parc.jpg',
      source: ActivitySource.culturalAgenda,
    );
    final cancelled = Activity(
      id: 'cancelled',
      title: 'Cancel·lada',
      category: 'Exposicions',
      municipality: 'Barcelona',
      startsAt: DateTime(2026, 9, 1),
      endsAt: DateTime(2026, 12, 1),
      state: ActivityState.cancelled,
      imageAsset: 'assets/images/jazz_al_parc.jpg',
      source: ActivitySource.community,
    );
    final withdrawn = Activity(
      id: 'withdrawn',
      title: 'Retirada',
      category: 'Exposicions',
      municipality: 'Barcelona',
      startsAt: DateTime(2026, 9, 1),
      endsAt: DateTime(2026, 12, 1),
      state: ActivityState.withdrawn,
      imageAsset: 'assets/images/jazz_al_parc.jpg',
      source: ActivitySource.community,
    );

    expect(viewModel.canChoosePlannedDay(ended), isFalse);
    expect(viewModel.canChoosePlannedDay(cancelled), isFalse);
    expect(viewModel.canChoosePlannedDay(withdrawn), isFalse);
  });

  test(
    'Ongoing exhibitions and permanent plans stay askable but sorted last',
    () async {
      final ongoingExpo = Activity(
        id: 'ongoing-expo',
        title: 'Exposició en curs',
        category: 'Exposicions',
        municipality: 'Barcelona',
        startsAt: DateTime(2026, 9, 1),
        endsAt: DateTime(2026, 10, 15),
        imageAsset: 'assets/images/jazz_al_parc.jpg',
        source: ActivitySource.culturalAgenda,
      );
      final endedExpo = Activity(
        id: 'ended-expo',
        title: 'Exposició acabada',
        category: 'Exposicions',
        municipality: 'Barcelona',
        startsAt: DateTime(2026, 8, 1),
        endsAt: DateTime(2026, 9, 25),
        imageAsset: 'assets/images/jazz_al_parc.jpg',
        source: ActivitySource.culturalAgenda,
      );
      final permanent = Activity(
        id: 'permanent',
        title: 'Museu permanent',
        category: 'Museus',
        municipality: 'Barcelona',
        startsAt: DateTime(2020, 1, 1),
        isPermanent: true,
        imageAsset: 'assets/images/jazz_al_parc.jpg',
        source: ActivitySource.culturalAgenda,
      );
      final map = {
        ongoingExpo.id: ongoingExpo,
        endedExpo.id: endedExpo,
        permanent.id: permanent,
      };
      activities.findActivity = (id) async => map[id];
      enrollments.emit(agendaUserId, map.keys.toSet());
      await viewModel.load();
      await pumpEventQueue();

      expect(
        viewModel.upcomingPlans.map((a) => a.id),
        contains('ongoing-expo'),
      );
      expect(viewModel.startedPlans.map((a) => a.id), [
        'ended-expo',
        'ongoing-expo',
        'permanent',
      ]);
    },
  );

  test(
    'Reuses activities from the enrollment payload and refetches on refresh',
    () async {
      final cached = FakeEnrollmentRepository()
        ..rememberActivities(agendaUserId, [
          agendaCatalogue['cinema']!,
          agendaCatalogue['jazz']!,
        ]);
      final catalogue = agendaActivityRepository();
      final agenda = AgendaViewModel(
        userId: agendaUserId,
        enrollmentRepository: cached,
        activityRepository: catalogue,
        now: agendaToday,
      );
      addTearDown(() async {
        agenda.dispose();
        await cached.dispose();
      });

      cached.emit(agendaUserId, {'cinema', 'jazz'});
      await agenda.load();
      await pumpEventQueue();

      expect(catalogue.requestedIds, isEmpty);
      expect(agenda.selectedDayPlans.map((activity) => activity.id), [
        'cinema',
        'jazz',
      ]);

      await agenda.refreshActivities();
      expect(catalogue.requestedIds, containsAll(['cinema', 'jazz']));
    },
  );
}
