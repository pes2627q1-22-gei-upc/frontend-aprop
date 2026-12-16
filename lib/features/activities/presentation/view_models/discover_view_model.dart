import 'package:flutter/foundation.dart';

import '../../models/discovery_feed.dart';
import '../../repositories/discovery_repository.dart';
import '../../../../core/l10n/locale_controller.dart';

class DiscoverViewModel extends ChangeNotifier {
  DiscoverViewModel({required this.repository, required this.userId});

  final DiscoveryRepository repository;
  final String userId;
  DiscoveryFeed? _feed;
  bool _isLoading = false;
  bool _isDisposed = false;
  String? _errorMessage;
  final _loadingMore = <DiscoverySection>{};
  final _loadMoreErrors = <DiscoverySection, String>{};

  /// Changes on every full load, so a late page of the previous feed is
  /// dropped instead of being added to the new one.
  int _generation = 0;

  DiscoveryFeed? get feed => _feed;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool hasMore(DiscoverySection section) => _feed?.nextPageOf(section) != null;
  bool isLoadingMore(DiscoverySection section) =>
      _loadingMore.contains(section);
  String? loadMoreError(DiscoverySection section) => _loadMoreErrors[section];

  Future<void> load() async {
    if (_isDisposed || _isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _generation++;
    _loadingMore.clear();
    _loadMoreErrors.clear();
    notifyListeners();
    try {
      final result = await repository.getFeed(userId: userId);
      if (!_isDisposed) {
        final previous = _feed;
        _feed = previous == null || !result.hasErrors
            ? result
            : DiscoveryFeed(
                recommended: result.recommendationsUnavailable
                    ? previous.recommended
                    : result.recommended,
                featured: result.featuredUnavailable
                    ? previous.featured
                    : result.featured,
                isPersonalized: result.recommendationsUnavailable
                    ? previous.isPersonalized
                    : result.isPersonalized,
                recommendationAvailability: result.recommendationAvailability,
                featuredUnavailable: result.featuredUnavailable,
                recommendedNextPage: result.recommendationsUnavailable
                    ? previous.recommendedNextPage
                    : result.recommendedNextPage,
                featuredNextPage: result.featuredUnavailable
                    ? previous.featuredNextPage
                    : result.featuredNextPage,
              );
      }
    } catch (_) {
      if (!_isDisposed) {
        _errorMessage = currentL10n.discoverLoadError;
      }
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Adds the next page of [section] (#342). A failure keeps the activities
  /// already shown and leaves [loadMoreError] for a retry.
  Future<void> loadMore(DiscoverySection section) async {
    final page = _feed?.nextPageOf(section);
    if (_isDisposed ||
        _isLoading ||
        page == null ||
        _loadingMore.contains(section)) {
      return;
    }
    final generation = _generation;
    _loadingMore.add(section);
    _loadMoreErrors.remove(section);
    notifyListeners();
    try {
      final more = await repository.getSectionPage(section, page: page);
      if (_isDisposed || generation != _generation) return;
      _feed = _feed!.withMore(section, more);
    } catch (_) {
      if (_isDisposed || generation != _generation) return;
      _loadMoreErrors[section] = currentL10n.actLoadMoreError;
    } finally {
      if (!_isDisposed && generation == _generation) {
        _loadingMore.remove(section);
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
