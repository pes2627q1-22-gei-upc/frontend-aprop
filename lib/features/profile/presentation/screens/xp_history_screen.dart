import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/xp_history.dart';
import '../../repositories/xp_history_repository.dart';
import '../view_models/xp_history_view_model.dart';

class XpHistoryScreen extends StatefulWidget {
  const XpHistoryScreen({
    super.key,
    required this.userId,
    required this.repository,
  });

  final String userId;
  final XpHistoryRepository repository;

  @override
  State<XpHistoryScreen> createState() => _XpHistoryScreenState();
}

class _XpHistoryScreenState extends State<XpHistoryScreen> {
  late XpHistoryViewModel _model;

  XpHistoryViewModel _createModel() =>
      XpHistoryViewModel(userId: widget.userId, repository: widget.repository)
        ..load();

  @override
  void initState() {
    super.initState();
    _model = _createModel();
  }

  @override
  void didUpdateWidget(covariant XpHistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userId != oldWidget.userId ||
        widget.repository != oldWidget.repository) {
      _model.dispose();
      _model = _createModel();
    }
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      toolbarHeight: math.max(
        kToolbarHeight,
        MediaQuery.textScalerOf(context).scale(20) * 2 + 16,
      ),
      leading: IconButton(
        tooltip: context.l10n.goBack,
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      title: Text(context.l10n.xpHistoryTitle, maxLines: 2),
    ),
    body: ListenableBuilder(
      listenable: _model,
      builder: (context, _) {
        final entries = _model.entries;
        return RefreshIndicator(
          onRefresh: _model.load,
          child: CustomScrollView(
            key: ValueKey('xp-history-scroll-${widget.userId}'),
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (_model.isLoading)
                SliverToBoxAdapter(
                  child: entries == null
                      ? Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: CircularProgressIndicator(
                              semanticsLabel: context.l10n.xpHistoryLoading,
                            ),
                          ),
                        )
                      : LinearProgressIndicator(
                          semanticsLabel: context.l10n.xpHistoryLoading,
                        ),
                ),
              if (_model.errorMessage case final error?)
                SliverToBoxAdapter(
                  child: _HistoryMessage(
                    icon: Icons.history,
                    text: error,
                    onRetry: _model.isLoading ? null : _model.load,
                  ),
                )
              else if (entries != null && entries.isEmpty && !_model.isLoading)
                SliverToBoxAdapter(
                  child: _HistoryMessage(
                    icon: Icons.history,
                    text: context.l10n.xpHistoryEmpty,
                    detail: context.l10n.xpHistoryEmptyDetail,
                  ),
                ),
              if (entries != null && entries.isNotEmpty) ...[
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList.separated(
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => _HistoryEntry(
                      key: ValueKey('xp-history-entry-$index'),
                      entry: entries[index],
                    ),
                  ),
                ),
                if (_model.hasMore)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_model.loadMoreError case final error?) ...[
                            Semantics(liveRegion: true, child: Text(error)),
                            const SizedBox(height: 12),
                          ],
                          if (_model.isLoadingMore) ...[
                            LinearProgressIndicator(
                              semanticsLabel: context.l10n.xpHistoryLoading,
                            ),
                            const SizedBox(height: 12),
                          ],
                          OutlinedButton(
                            key: const ValueKey('xp-history-load-more'),
                            onPressed: _model.isLoading || _model.isLoadingMore
                                ? null
                                : _model.loadMore,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 48),
                            ),
                            child: Text(
                              _model.isLoadingMore
                                  ? context.l10n.loading
                                  : _model.loadMoreError != null
                                  ? context.l10n.retry
                                  : context.l10n.xpHistoryLoadMore,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
            ],
          ),
        );
      },
    ),
  );
}

class _HistoryEntry extends StatelessWidget {
  const _HistoryEntry({super.key, required this.entry});
  final XpHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, label) = switch (entry.action) {
      XpAction.interestTest => (Icons.tune, context.l10n.xpHistoryInterestTest),
      XpAction.attendance => (
        Icons.event_available_outlined,
        context.l10n.xpHistoryAttendance,
      ),
      XpAction.rating => (Icons.star_outline, context.l10n.xpHistoryRating),
      XpAction.eventCreation => (
        Icons.add_location_alt_outlined,
        context.l10n.xpHistoryEventCreation,
      ),
      XpAction.other => (
        Icons.auto_awesome_outlined,
        context.l10n.xpHistoryOther,
      ),
    };
    // TODO(DP-093): presentation without a dedicated history mockup; show the
    // server calendar day rather than inventing the time the action happened.
    final date = DateFormat.yMMMMd(context.l10n.localeName)
        .format(entry.earnedAt.toUtc());
    final points = context.l10n.xpHistoryPoints(entry.points);
    return Semantics(
      container: true,
      label: '$label, $date, $points',
      excludeSemantics: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 16,
                      runSpacing: 4,
                      children: [
                        Text(label, style: theme.textTheme.titleSmall),
                        Text(
                          points,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(date, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryMessage extends StatelessWidget {
  const _HistoryMessage({
    required this.icon,
    required this.text,
    this.detail,
    this.onRetry,
  });
  final IconData icon;
  final String text;
  final String? detail;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(
      children: [
        Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: Text(text, textAlign: TextAlign.center),
        ),
        if (detail case final value?) ...[
          const SizedBox(height: 8),
          Text(value, textAlign: TextAlign.center),
        ],
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: Text(context.l10n.retry)),
        ],
      ],
    ),
  );
}
