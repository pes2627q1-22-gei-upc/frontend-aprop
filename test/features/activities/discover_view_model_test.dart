import 'dart:async';

import 'package:aprop/features/activities/data/demo_activity_repository.dart';
import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/activities/models/discovery_feed.dart';
import 'package:aprop/features/activities/presentation/view_models/discover_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_discovery_repository.dart';

void main() {
  late FakeDiscoveryRepository repository;
  late DiscoverViewModel viewModel;
  setUp(() {
    repository = FakeDiscoveryRepository();
    viewModel = DiscoverViewModel(repository: repository, userId: 'adam');
  });
  tearDown(() => viewModel.dispose());

  test('Loads the correct account and blocks overlapping requests', () async {
    final pending = Completer<DiscoveryFeed>();
    repository.onFeed = (_) => pending.future;
    final load = viewModel.load();
    await viewModel.load();
    expect(repository.users, ['adam']);
    expect(viewModel.isLoading, isTrue);
    expect(viewModel.feed, isNull);
    pending.complete(repository.feed);
    await load;
    expect(viewModel.feed!.isEmpty, isTrue);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, isNull);
  });

  test(
    'A failed refresh retains the previous feed and can be retried',
    () async {
      repository.feed = DiscoveryFeed(
        recommended: await DemoActivityRepository().getActivities(),
        featured: [],
      );
      await viewModel.load();
      final previous = viewModel.feed;
      repository.onFeed = (_) async => throw StateError('Offline');
      await viewModel.load();
      expect(viewModel.feed, same(previous));
      expect(viewModel.errorMessage, isNotNull);
      repository.onFeed = null;
      await viewModel.load();
      expect(viewModel.errorMessage, isNull);
    },
  );

  test(
    'Initial failure has no feed rather than a successful empty state',
    () async {
      repository.onFeed = (_) async => throw StateError('Offline');
      await viewModel.load();
      expect(viewModel.feed, isNull);
      expect(viewModel.errorMessage, isNotNull);
      expect(viewModel.isLoading, isFalse);
    },
  );

  test('Disposed models ignore late responses and later calls', () async {
    final pending = Completer<DiscoveryFeed>();
    repository.onFeed = (_) => pending.future;
    final disposable = DiscoverViewModel(repository: repository, userId: 'old');
    var notifications = 0;
    disposable.addListener(() => notifications++);
    final load = disposable.load();
    disposable.dispose();
    pending.complete(repository.feed);
    await load;
    await disposable.load();
    expect(notifications, 1);
    expect(disposable.feed, isNull);
    expect(repository.users, ['old']);
  });

  test('A partial refresh preserves only the failed section and exposes its failure', () async {
    final activities = await DemoActivityRepository().getActivities();
    repository.feed = DiscoveryFeed(
      recommended: [activities.first],
      featured: [activities.last],
      isPersonalized: true,
    );
    await viewModel.load();
    repository.feed = DiscoveryFeed(
      recommended: [],
      featured: [activities[1]],
      recommendationAvailability: RecommendationAvailability.failed,
    );
    await viewModel.load();
    expect(viewModel.feed!.recommended, [activities.first]);
    expect(viewModel.feed!.featured, [activities[1]]);
    expect(viewModel.feed!.recommendationsUnavailable, isTrue);
    expect(viewModel.feed!.isPersonalized, isTrue);
    repository.feed = DiscoveryFeed(
      recommended: [],
      featured: [],
      recommendationAvailability: RecommendationAvailability.needsInterests,
      featuredUnavailable: true,
    );
    await viewModel.load();
    expect(viewModel.feed!.recommended, isEmpty);
    expect(viewModel.feed!.needsInterests, isTrue);
    expect(viewModel.feed!.featured, [activities[1]]);
    expect(viewModel.feed!.isPersonalized, isFalse);
  });

  group('More «Destacats» (#342)', () {
    late List<Activity> catalogue;
    setUp(() async {
      catalogue = [
        for (var id = 0; id < 5; id++)
          Activity(
            id: 'a$id',
            title: 'Activitat $id',
            category: 'Música',
            municipality: 'Girona',
            startsAt: DateTime(2026, 12, 20),
            imageAsset: 'assets/images/jazz_al_parc.jpg',
            source: ActivitySource.culturalAgenda,
          ),
      ];
      repository.feed = DiscoveryFeed(
        recommended: [catalogue[0]],
        featured: [catalogue[1], catalogue[2]],
        featuredNextPage: 1,
      );
    });

    test('Adds the next page without repeating what is shown', () async {
      repository.onSectionPage = (section, page) async => DiscoverySectionPage(
        activities: [catalogue[2], catalogue[3]],
        nextPage: 2,
      );
      await viewModel.load();
      expect(viewModel.hasMore(DiscoverySection.featured), isTrue);
      expect(viewModel.hasMore(DiscoverySection.recommended), isFalse);

      await viewModel.loadMore(DiscoverySection.featured);
      expect(repository.sectionPages, [
        (section: DiscoverySection.featured, page: 1),
      ]);
      expect(viewModel.feed!.featured, [
        catalogue[1],
        catalogue[2],
        catalogue[3],
      ]);
      expect(viewModel.feed!.recommended, [catalogue[0]]);
      expect(viewModel.feed!.featuredNextPage, 2);
      expect(viewModel.isLoadingMore(DiscoverySection.featured), isFalse);
    });

    test('A failure keeps the activities and can be retried', () async {
      await viewModel.load();
      repository.onSectionPage = (_, _) async => throw StateError('Offline');
      await viewModel.loadMore(DiscoverySection.featured);
      expect(viewModel.feed!.featured, [catalogue[1], catalogue[2]]);
      expect(viewModel.loadMoreError(DiscoverySection.featured), isNotNull);
      expect(viewModel.hasMore(DiscoverySection.featured), isTrue);

      repository.onSectionPage = (_, _) async =>
          DiscoverySectionPage(activities: [catalogue[3]]);
      await viewModel.loadMore(DiscoverySection.featured);
      expect(viewModel.loadMoreError(DiscoverySection.featured), isNull);
      expect(viewModel.feed!.featured, hasLength(3));
      expect(viewModel.hasMore(DiscoverySection.featured), isFalse);
    });

    test('Only one page at a time, and a refresh drops a late one', () async {
      await viewModel.load();
      final pending = Completer<DiscoverySectionPage>();
      repository.onSectionPage = (_, _) => pending.future;
      final first = viewModel.loadMore(DiscoverySection.featured);
      await viewModel.loadMore(DiscoverySection.featured);
      expect(repository.sectionPages, hasLength(1));
      expect(viewModel.isLoadingMore(DiscoverySection.featured), isTrue);

      await viewModel.load();
      pending.complete(DiscoverySectionPage(activities: [catalogue[4]]));
      await first;
      expect(viewModel.feed!.featured, [catalogue[1], catalogue[2]]);
      expect(viewModel.isLoadingMore(DiscoverySection.featured), isFalse);
    });

    test('Without a next page nothing is asked for', () async {
      repository.feed = DiscoveryFeed(
        recommended: [],
        featured: [catalogue[1]],
      );
      await viewModel.load();
      await viewModel.loadMore(DiscoverySection.featured);
      expect(repository.sectionPages, isEmpty);
    });
  });
}
