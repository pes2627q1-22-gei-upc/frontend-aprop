import 'package:flutter/material.dart';

import '../../models/activity.dart';
import '../../models/discovery_feed.dart';
import '../../repositories/discovery_repository.dart';
import '../view_models/discover_view_model.dart';
import '../view_models/enrollment_view_model.dart';
import '../widgets/activity_card.dart';
import '../widgets/activity_list_pagination.dart';
import '../widgets/discovery_message.dart';
import '../widgets/enrollment_action.dart';
import '../../../../core/l10n/locale_controller.dart';

/// Section content; MainShell owns its AppBar and the bottom navigation.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({
    super.key,
    required this.userId,
    required this.repository,
    required this.enrollmentViewModel,
    required this.onActivitySelected,
  });

  final String userId;
  final DiscoveryRepository repository;
  final EnrollmentViewModel enrollmentViewModel;

  final ValueChanged<String> onActivitySelected;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late DiscoverViewModel _viewModel;
  final _scroll = ScrollController();
  bool _autoLoadScheduled = false;

  /// How close to the end «Destacats» asks for more (#342).
  static const _autoLoadExtent = 400.0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_loadMoreNearEnd);
    _createViewModel();
  }

  /// «Destacats» is the last list of Inici: near the end it loads the next
  /// page by itself. «Per a tu» keeps its first selection.
  void _loadMoreNearEnd() {
    if (!mounted || !_scroll.hasClients) return;
    const section = DiscoverySection.featured;
    if (_viewModel.isLoading ||
        !_viewModel.hasMore(section) ||
        _viewModel.isLoadingMore(section) ||
        _viewModel.loadMoreError(section) != null) {
      return;
    }
    if (_scroll.position.extentAfter < _autoLoadExtent) {
      _viewModel.loadMore(section);
    }
  }

  /// Also after a rebuild: a short list does not scroll, so it never
  /// notifies the controller.
  void _scheduleLoadMoreNearEnd() {
    if (_autoLoadScheduled) return;
    _autoLoadScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoLoadScheduled = false;
      _loadMoreNearEnd();
    });
  }

  void _createViewModel() {
    _viewModel = DiscoverViewModel(
      repository: widget.repository,
      userId: widget.userId,
    )..load();
  }

  @override
  void didUpdateWidget(covariant DiscoverScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository ||
        oldWidget.userId != widget.userId) {
      _viewModel.dispose();
      _createViewModel();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        final feed = _viewModel.feed;
        _scheduleLoadMoreNearEnd();
        return RefreshIndicator(
          onRefresh: _viewModel.load,
          child: CustomScrollView(
            key: const PageStorageKey('discover-feed'),
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (_viewModel.isLoading && feed == null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: context.l10n.discoverLoading,
                      ),
                    ),
                  ),
                ),
              if (_viewModel.isLoading && feed != null)
                const SliverToBoxAdapter(child: LinearProgressIndicator()),
              if (_viewModel.errorMessage case final error?)
                SliverToBoxAdapter(
                  child: DiscoveryMessage(
                    icon: Icons.refresh,
                    title: error,
                    onRetry: _viewModel.load,
                  ),
                ),
              if (feed != null)
                if (feed.isEmpty && !feed.hasErrors && !feed.needsInterests)
                  SliverToBoxAdapter(
                    child: DiscoveryMessage(
                      icon: Icons.explore_outlined,
                      title: context.l10n.discoverEmptyTitle,
                      description: context.l10n.discoverEmptyBody,
                    ),
                  )
                else ...[
                  ..._section(
                    title: context.l10n.discoverForYou,
                    // TODO(DP-024): Show the interests subtitle only when the
                    // repository actually supplies personalized recommendations.
                    subtitle: feed.isPersonalized
                        ? context.l10n.discoverByInterests
                        : feed.needsInterests || feed.recommendationsUnavailable
                        ? null
                        : context.l10n.discoverStarter,
                    activities: feed.recommended,
                    keyPrefix: 'discover-recommended',
                    emptyText: context.l10n.discoverNoRecommendations,
                    message: feed.needsInterests
                        ? context.l10n.discoverRecommendationsAfterTest
                        : null,
                    error: feed.recommendationsUnavailable
                        ? context.l10n.discoverRecommendationsError
                        : null,
                  ),
                  ..._section(
                    title: context.l10n.discoverFeatured,
                    activities: feed.featured,
                    keyPrefix: 'discover-featured',
                    section: DiscoverySection.featured,
                    emptyText: context.l10n.discoverNoFeatured,
                    error: feed.featuredUnavailable
                        ? context.l10n.discoverFeaturedError
                        : null,
                  ),
                ],
              // Espai perquè el botó «Assistent» no tapi l'última targeta (com
              // a la llista del mapa).
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _section({
    required String title,
    required List<Activity> activities,
    required String keyPrefix,
    required String emptyText,
    DiscoverySection? section,
    String? subtitle,
    String? message,
    String? error,
  }) {
    final theme = Theme.of(context);
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle, style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
      ),
      if (error != null)
        SliverToBoxAdapter(
          child: DiscoveryMessage(
            icon: Icons.refresh,
            title: error,
            onRetry: _viewModel.load,
          ),
        ),
      if (message != null)
        SliverToBoxAdapter(
          child: DiscoveryMessage(
            icon: Icons.tune,
            title: context.l10n.discoverGetToKnowYou,
            description: message,
          ),
        ),
      if (activities.isNotEmpty || (message == null && error == null))
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: activities.isEmpty
              ? SliverToBoxAdapter(child: Text(emptyText))
              : SliverList.separated(
                  itemCount: activities.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final activity = activities[index];
                    return ActivityCard(
                      key: ValueKey('$keyPrefix-${activity.id}'),
                      activity: activity,
                      onTap: () => widget.onActivitySelected(activity.id),
                      participationAction: EnrollmentAction(
                        viewModel: widget.enrollmentViewModel,
                        activityId: activity.id,
                        activityTitle: activity.title,
                        state: activity.state,
                      ),
                    );
                  },
                ),
        ),
      if (section != null &&
          activities.isNotEmpty &&
          (_viewModel.hasMore(section) ||
              _viewModel.loadMoreError(section) != null))
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: KeyedSubtree(
              key: ValueKey('$keyPrefix-more'),
              child: ActivityListPagination(
                loadedCount: activities.length,
                isLoading: _viewModel.isLoadingMore(section),
                errorMessage: _viewModel.loadMoreError(section),
                onLoadMore: () => _viewModel.loadMore(section),
              ),
            ),
          ),
        ),
    ];
  }
}
