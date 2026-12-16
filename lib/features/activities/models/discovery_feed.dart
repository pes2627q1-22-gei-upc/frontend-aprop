import 'activity.dart';

enum RecommendationAvailability { available, needsInterests, failed }

/// The two lists of Inici: «Per a tu» and «Destacats».
enum DiscoverySection { recommended, featured }

/// More activities of a section of Inici (#342). [nextPage] is the zero-based
/// page to ask for next, or null when the section has no more.
class DiscoverySectionPage {
  DiscoverySectionPage({required Iterable<Activity> activities, this.nextPage})
    : activities = List.unmodifiable(activities),
      assert(nextPage == null || nextPage > 0);

  final List<Activity> activities;
  final int? nextPage;
}

/// A snapshot of the catalogue selections, separate from enrollment state.
class DiscoveryFeed {
  DiscoveryFeed({
    required Iterable<Activity> recommended,
    required Iterable<Activity> featured,
    this.isPersonalized = false,
    this.recommendationAvailability = RecommendationAvailability.available,
    this.featuredUnavailable = false,
    this.recommendedNextPage,
    this.featuredNextPage,
  }) : recommended = List.unmodifiable(recommended),
       featured = List.unmodifiable(featured);

  final List<Activity> recommended;
  final List<Activity> featured;

  /// Next page of each section (#342); null when there are no more.
  final int? recommendedNextPage;
  final int? featuredNextPage;

  List<Activity> activitiesOf(DiscoverySection section) => switch (section) {
    DiscoverySection.recommended => recommended,
    DiscoverySection.featured => featured,
  };

  int? nextPageOf(DiscoverySection section) => switch (section) {
    DiscoverySection.recommended => recommendedNextPage,
    DiscoverySection.featured => featuredNextPage,
  };

  /// This feed with [page] added to the end of [section], without repeating
  /// activities already shown there.
  DiscoveryFeed withMore(DiscoverySection section, DiscoverySectionPage page) {
    final shown = activitiesOf(section);
    final ids = {for (final activity in shown) activity.id};
    final more = [
      ...shown,
      ...page.activities.where((activity) => ids.add(activity.id)),
    ];
    final isRecommended = section == DiscoverySection.recommended;
    return DiscoveryFeed(
      recommended: isRecommended ? more : recommended,
      featured: isRecommended ? featured : more,
      isPersonalized: isPersonalized,
      recommendationAvailability: recommendationAvailability,
      featuredUnavailable: featuredUnavailable,
      recommendedNextPage: isRecommended ? page.nextPage : recommendedNextPage,
      featuredNextPage: isRecommended ? featuredNextPage : page.nextPage,
    );
  }

  /// False when interests are unavailable and the repository offers a fallback.
  final bool isPersonalized;
  final RecommendationAvailability recommendationAvailability;
  final bool featuredUnavailable;

  bool get recommendationsUnavailable =>
      recommendationAvailability == RecommendationAvailability.failed;
  bool get needsInterests =>
      recommendationAvailability == RecommendationAvailability.needsInterests;
  bool get hasErrors => recommendationsUnavailable || featuredUnavailable;

  bool get isEmpty => recommended.isEmpty && featured.isEmpty;
}
