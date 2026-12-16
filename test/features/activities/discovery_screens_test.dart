import 'dart:async';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/activities/data/demo_activity_repository.dart';
import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/activities/models/activity_search_page.dart';
import 'package:aprop/features/activities/models/discovery_feed.dart';
import 'package:aprop/features/activities/presentation/screens/activity_search_screen.dart';
import 'package:aprop/features/activities/presentation/screens/discover_screen.dart';
import 'package:aprop/features/activities/presentation/view_models/enrollment_view_model.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_discovery_repository.dart';
import 'fake_enrollment_repository.dart';

void main() {
  late FakeDiscoveryRepository repository;
  late FakeEnrollmentRepository enrollments;
  late EnrollmentViewModel enrollment;
  late List<Activity> activities;
  String? opened;

  setUp(() async {
    repository = FakeDiscoveryRepository();
    activities = await DemoActivityRepository().getActivities();
    repository.feed = DiscoveryFeed(
      recommended: [activities[1]],
      featured: [activities[2]],
    );
    repository.results = [activities[2]];
    enrollments = FakeEnrollmentRepository();
    enrollment = EnrollmentViewModel(userId: 'user', repository: enrollments);
    await enrollment.load();
    opened = null;
  });
  tearDown(() async {
    enrollment.dispose();
    await enrollments.dispose();
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    bool search = false,
    double scale = 1,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: search
            ? ActivitySearchScreen(
                repository: repository,
                enrollmentViewModel: enrollment,
                onActivitySelected: (id) => opened = id,
                onBack: () {},
              )
            : Scaffold(
                appBar: AppBar(title: const Text('Descobreix')),
                body: DiscoverScreen(
                  userId: 'user',
                  repository: repository,
                  enrollmentViewModel: enrollment,
                  onActivitySelected: (id) => opened = id,
                ),
              ),
      ),
    );
    await tester.pump();
  }

  Future<void> submit(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
  }

  testWidgets('Feed exposes reusable cards and a truthful fallback subtitle', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(find.text('Per a tu'), findsOneWidget);
    expect(find.text('Una selecció per començar'), findsOneWidget);
    expect(find.text('Segons els teus interessos'), findsNothing);
    expect(find.text('Assistent'), findsNothing);
    await tester.tap(find.text('Mirades de Catalunya'));
    expect(opened, 'demo-exhibition');
    expect(enrollments.enrolledRequests, isEmpty);
  });

  testWidgets(
    'Feed enrollment waits for confirmation without opening the detail',
    (tester) async {
      await pumpScreen(tester);
      await tester.pumpAndSettle();
      final pending = Completer<void>();
      enrollments.onEnroll = (_, _) => pending.future;
      final card = find.byKey(
        const ValueKey('discover-recommended-demo-exhibition'),
      );
      final button = find.descendant(
        of: card,
        matching: find.text('M’hi apunto'),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      expect(find.text('Apuntant…'), findsOneWidget);
      expect(find.text('Apuntat'), findsNothing);
      expect(opened, isNull);
      pending.complete();
      await tester.pumpAndSettle();
      expect(find.text('Apuntat'), findsOneWidget);
      expect(enrollments.enrolledRequests, ['user/demo-exhibition']);
    },
  );

  testWidgets(
    'Feed handles loading, error, retry and a successful empty response',
    (tester) async {
      final pending = Completer<DiscoveryFeed>();
      repository.onFeed = (_) => pending.future;
      await pumpScreen(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Encara no hi ha propostes'), findsNothing);
      pending.completeError(StateError('Offline'));
      await tester.pumpAndSettle();
      expect(find.text('Tornar-ho a provar'), findsOneWidget);
      repository.onFeed = (_) async =>
          DiscoveryFeed(recommended: [], featured: []);
      await tester.tap(find.text('Tornar-ho a provar'));
      await tester.pumpAndSettle();
      expect(find.text('Encara no hi ha propostes'), findsOneWidget);
    },
  );

  testWidgets('Search starts empty and people remains visibly unavailable', (
    tester,
  ) async {
    await pumpScreen(tester, search: true);
    await tester.pumpAndSettle();
    expect(find.text('Quina activitat busques?'), findsOneWidget);
    expect(repository.queries, isEmpty);
    final segmented = tester.widget<SegmentedButton<bool>>(
      find.byType(SegmentedButton<bool>),
    );
    expect(segmented.segments.last.enabled, isFalse);
    expect(segmented.selected, {true});
  });

  testWidgets(
    'Typing keeps the same field and does not replace the prompt on each character',
    (tester) async {
      await pumpScreen(tester, search: true);
      await tester.pumpAndSettle();
      final field = tester.state(find.byType(EditableText));
      expect(find.text('Quina activitat busques?'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 't');
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'te');
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'tea');
      await tester.pump();

      expect(tester.state(find.byType(EditableText)), same(field));
      expect(find.text('Quina activitat busques?'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(repository.queries, isEmpty);
    },
  );

  testWidgets(
    'Search submits, counts results and clears back to the initial state',
    (tester) async {
      await pumpScreen(tester, search: true);
      await submit(tester, 'teatre');
      expect(repository.queries, ['teatre']);
      expect(find.text('1 activitat trobada'), findsOneWidget);
      await tester.tap(find.text('Teatre sota les estrelles'));
      expect(opened, 'demo-theatre');
      await tester.tap(find.byTooltip('Esborrar la cerca'));
      await tester.pumpAndSettle();
      expect(find.text('Quina activitat busques?'), findsOneWidget);
      expect(find.text('Teatre sota les estrelles'), findsNothing);
      expect(repository.queries, ['teatre']);
    },
  );

  testWidgets(
    'Search distinguishes a pending request, an error and zero matches',
    (tester) async {
      final pending = Completer<List<Activity>>();
      repository.onSearch = (_) => pending.future;
      await pumpScreen(tester, search: true);
      await tester.enterText(find.byType(TextField), 'teatre');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('No hem trobat activitats'), findsNothing);
      pending.completeError(StateError('Offline'));
      await tester.pumpAndSettle();
      expect(find.text('Tornar-ho a provar'), findsOneWidget);
      repository.onSearch = (_) async => [];
      await tester.tap(find.text('Tornar-ho a provar'));
      await tester.pumpAndSettle();
      expect(find.text('0 activitats trobades'), findsOneWidget);
      expect(find.text('No hem trobat activitats'), findsOneWidget);
    },
  );

  testWidgets('Feed and search tolerate large text and narrow screens', (
    tester,
  ) async {
    await pumpScreen(tester, scale: 2);
    tester.view.physicalSize = const Size(320, 844);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Teatre sota les estrelles'),
      250,
    );
    expect(tester.takeException(), isNull);
    await pumpScreen(tester, search: true, scale: 2);
    tester.view.physicalSize = const Size(320, 844);
    await submit(tester, 'teatre');
    await tester.ensureVisible(find.text('M’hi apunto'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Leaving during a search ignores its late completion', (
    tester,
  ) async {
    final pending = Completer<List<Activity>>();
    repository.onSearch = (_) => pending.future;
    await pumpScreen(tester, search: true);
    await tester.enterText(find.byType(TextField), 'teatre');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    pending.complete(repository.results);
    await tester.pumpAndSettle();
    expect(opened, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Missing interests explains recommendations while featured cards remain accessible at 320 px',
    (tester) async {
      repository.feed = DiscoveryFeed(
        recommended: [],
        featured: [activities.last],
        recommendationAvailability: RecommendationAvailability.needsInterests,
      );
      await pumpScreen(tester, scale: 2);
      tester.view.physicalSize = const Size(320, 844);
      await tester.pumpAndSettle();
      expect(find.text('Coneguem els teus gustos'), findsOneWidget);
      expect(find.text('Segons els teus interessos'), findsNothing);
      expect(find.text('Encara no hi ha propostes'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Teatre sota les estrelles'),
        200,
      );
      await tester.ensureVisible(find.text('Teatre sota les estrelles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Teatre sota les estrelles'));
      expect(opened, 'demo-theatre');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'A failed recommendation section is not an empty or personalized success',
    (tester) async {
      repository.feed = DiscoveryFeed(
        recommended: [],
        featured: [activities.last],
        recommendationAvailability: RecommendationAvailability.failed,
      );
      await pumpScreen(tester);
      await tester.pumpAndSettle();
      expect(
        find.text('No hem pogut carregar les recomanacions.'),
        findsOneWidget,
      );
      expect(find.text('No hi ha recomanacions disponibles.'), findsNothing);
      expect(find.text('Segons els teus interessos'), findsNothing);
      await tester.tap(find.text('Tornar-ho a provar'));
      await tester.pumpAndSettle();
      expect(repository.users, hasLength(2));
    },
  );

  testWidgets(
    'Search shows the server total and a continuation error keeps the first card for retry',
    (tester) async {
      var fail = true;
      repository.onPage = (_, page) async {
        if (page == 0) {
          return ActivitySearchPage(
            activities: [activities.first],
            totalCount: 2,
            nextPage: 1,
          );
        }
        if (fail) throw StateError('Offline');
        return ActivitySearchPage(activities: [activities[1]], totalCount: 2);
      };
      await pumpScreen(tester, search: true);
      await submit(tester, 'cultura');
      expect(find.text('2 activitats trobades'), findsOneWidget);
      await tester.ensureVisible(find.text('Carregar més activitats'));
      await tester.tap(find.text('Carregar més activitats'));
      await tester.pumpAndSettle();
      expect(find.text('Jazz al parc'), findsOneWidget);
      expect(
        find.text('No hem pogut carregar més activitats. Torna-ho a provar.'),
        findsOneWidget,
      );
      fail = false;
      await tester.ensureVisible(find.text('Tornar-ho a provar'));
      await tester.tap(find.text('Tornar-ho a provar'));
      await tester.pumpAndSettle();
      expect(repository.pages.map((p) => p.page), [0, 1, 1]);
      expect(find.text('Carregar més activitats'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Mirades de Catalunya'),
        200,
        scrollable: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      expect(find.text('Mirades de Catalunya'), findsOneWidget);
    },
  );

  group('«Destacats» loads more at the end (#342)', () {
    final l10n = lookupAppLocalizations(const Locale('ca'));
    Activity item(String id) => Activity(
      id: id,
      title: 'Activitat $id',
      category: 'Música',
      municipality: 'Girona',
      startsAt: DateTime(2026, 12, 20),
      imageAsset: 'assets/images/jazz_al_parc.jpg',
      source: ActivitySource.culturalAgenda,
    );

    setUp(() {
      repository.feed = DiscoveryFeed(
        recommended: [for (var i = 0; i < 5; i++) item('r$i')],
        featured: [for (var i = 0; i < 5; i++) item('f$i')],
        recommendedNextPage: 1,
        featuredNextPage: 1,
      );
    });

    Future<void> scrollToEnd(WidgetTester tester) async {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -20000));
      await tester.pump();
      // The lazy lists re-estimate their height at the end; let the position
      // settle without waiting for the spinner, which never stops.
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('Reaching the end shows a loader and then the next ones', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final pending = Completer<DiscoverySectionPage>();
      repository.onSectionPage = (_, _) => pending.future;
      await pumpScreen(tester);
      await tester.pumpAndSettle();
      expect(repository.sectionPages, isEmpty);

      await scrollToEnd(tester);
      expect(repository.sectionPages, [
        (section: DiscoverySection.featured, page: 1),
      ]);
      await tester.pump();
      // ignore: avoid_print
      expect(find.bySemanticsLabel(l10n.actLoadingMore), findsOneWidget);

      pending.complete(
        DiscoverySectionPage(activities: [item('f5'), item('f6')]),
      );
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('discover-featured-f6')),
        findsOneWidget,
      );
      // No next page: the list ends without a button.
      expect(
        find.byKey(const ValueKey('discover-featured-more')),
        findsNothing,
      );
      // «Per a tu» keeps its five.
      expect(
        find.byKey(const ValueKey('discover-recommended-more')),
        findsNothing,
      );
      expect(
        repository.sectionPages.map((page) => page.section),
        everyElement(DiscoverySection.featured),
      );
      semantics.dispose();
    });

    testWidgets('A failure keeps the list and offers a retry', (tester) async {
      repository.onSectionPage = (_, _) async => throw StateError('Offline');
      await pumpScreen(tester);
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      await tester.pumpAndSettle();

      expect(find.text(l10n.actLoadMoreError), findsOneWidget);
      expect(find.text(l10n.actLoadedCount(5)), findsOneWidget);
      // The error does not keep asking by itself.
      await scrollToEnd(tester);
      await tester.pumpAndSettle();
      expect(repository.sectionPages, hasLength(1));

      repository.onSectionPage = (_, _) async =>
          DiscoverySectionPage(activities: [item('f5')]);
      await tester.tap(find.text(l10n.retry));
      await tester.pumpAndSettle();
      expect(find.text(l10n.actLoadMoreError), findsNothing);
      expect(
        find.byKey(const ValueKey('discover-featured-f5')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('discover-featured-f4')),
        findsOneWidget,
      );
    });
  });
}
