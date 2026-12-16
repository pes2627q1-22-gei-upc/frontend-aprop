import 'package:flutter/material.dart';

import '../../models/app_notification.dart';
import '../../repositories/notification_repository.dart';
import '../../../profile/repositories/friendship_repository.dart';
import '../formatters/notification_formatter.dart';
import '../view_models/notifications_view_model.dart';
import '../widgets/notification_card.dart';
import '../../../../core/l10n/locale_controller.dart';

/// Section content with its own header; MainShell owns the bottom navigation.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.userId,
    required this.repository,
    required this.onActivitySelected,
    this.onPersonSelected,
    this.onOwnProfileSelected,
    this.friendshipRepository,
    this.onActivitiesCancelled,
    this.onActivitiesWithdrawn,
    this.reload,
    this.now,
  });

  final String userId;
  final NotificationRepository repository;
  final FriendshipRepository? friendshipRepository;
  final ValueChanged<String> onActivitySelected;
  // App composition supplies the profile destination; responding is independent.
  final ValueChanged<String>? onPersonSelected;

  /// Opens the person's own profile, for a level-up notice (#66).
  final VoidCallback? onOwnProfileSelected;

  /// Activities that the received notices say were cancelled (#47): the app
  /// shows them as cancelled everywhere.
  final ValueChanged<Set<String>>? onActivitiesCancelled;
  final ValueChanged<Set<String>>? onActivitiesWithdrawn;
  final DateTime Function()? now;

  /// Notifies when the inbox has to be read again (a push arrived, #265).
  final Listenable? reload;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late NotificationsViewModel _viewModel;
  final Set<String> _opening = {};

  @override
  void initState() {
    super.initState();
    _createViewModel();
    widget.reload?.addListener(_reload);
  }

  void _reload() => _viewModel.load();

  void _createViewModel() {
    _viewModel = NotificationsViewModel(
      userId: widget.userId,
      repository: widget.repository,
      friendshipRepository: widget.friendshipRepository,
      now: widget.now,
    )..addListener(_reportCancelled);
    _viewModel.load();
  }

  // The activities also say it (`state`, #320); the notice marks it at once,
  // before the Agenda or the details are loaded again.
  void _reportCancelled() {
    final notices = _viewModel.notifications;
    final withdrawn = {
      for (final notice in notices)
        if (notice.activity?.isWithdrawn == true) ?notice.activityId,
    };
    final cancelled = {
      for (final notice in notices)
        if (notice.type == NotificationType.activityCancelled &&
            notice.activity?.isWithdrawn != true)
          ?notice.activityId,
    };
    if (withdrawn.isNotEmpty) widget.onActivitiesWithdrawn?.call(withdrawn);
    if (cancelled.isNotEmpty) widget.onActivitiesCancelled?.call(cancelled);
  }

  @override
  void didUpdateWidget(covariant NotificationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reload != widget.reload) {
      oldWidget.reload?.removeListener(_reload);
      widget.reload?.addListener(_reload);
    }
    if (oldWidget.userId != widget.userId ||
        oldWidget.repository != widget.repository ||
        oldWidget.friendshipRepository != widget.friendshipRepository ||
        oldWidget.now != widget.now) {
      _viewModel.dispose();
      _opening.clear();
      _createViewModel();
    }
  }

  Future<void> _open(AppNotification notice) async {
    if (!_opening.add(notice.id)) return;
    final viewModel = _viewModel;
    try {
      final confirmed = await viewModel.markAsRead(notice.id);
      if (!mounted ||
          !identical(viewModel, _viewModel) ||
          !confirmed ||
          !(ModalRoute.of(context)?.isCurrent ?? true)) {
        return;
      }
      if (notice.type == NotificationType.levelUp) {
        widget.onOwnProfileSelected?.call();
      } else if (notice.canOpenActivity) {
        widget.onActivitySelected(notice.activityId!);
      } else if (notice.activityId == null && notice.person != null) {
        widget.onPersonSelected?.call(notice.person!.id);
      }
    } finally {
      if (identical(viewModel, _viewModel)) _opening.remove(notice.id);
    }
  }

  @override
  void dispose() {
    widget.reload?.removeListener(_reload);
    _viewModel.dispose();
    super.dispose();
  }

  Widget _markAllButton(BuildContext context) {
    final visible = _viewModel.hasUnreadVisible || _viewModel.isMarkingAll;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: animation, child: child),
      ),
      child: visible
          ? IconButton.filledTonal(
              key: const ValueKey('notifications-mark-all-read'),
              tooltip: context.l10n.notifMarkAllRead,
              onPressed: _viewModel.isMarkingAll || _viewModel.isLoading
                  ? null
                  : _viewModel.markAllAsRead,
              icon: _viewModel.isMarkingAll
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.done_all),
            )
          : const SizedBox.shrink(key: ValueKey('notifications-all-read')),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _viewModel,
    builder: (context, child) {
      final colors = Theme.of(context).colorScheme;
      final visible = _viewModel.visibleNotifications;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Own header, like the map: the round «mark all as read» button sits
          // at the top right, as «create activity» does on Inici (Issue #373).
          AppBar(
            primary: false,
            title: Text(context.l10n.navNotifications),
            centerTitle: false,
            actions: [_markAllButton(context), const SizedBox(width: 8)],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                for (final category in [
                  null,
                  ...NotificationCategory.values,
                ]) ...[
                  if (category != null) const SizedBox(width: 8),
                  ChoiceChip(
                    key: ValueKey(
                      'notification-filter-${category?.name ?? 'all'}',
                    ),
                    label: Text(notificationFilterLabel(category)),
                    selected: _viewModel.filter == category,
                    onSelected: (_) => _viewModel.selectFilter(category),
                    showCheckmark: false,
                    padding: const EdgeInsets.all(4),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                    selectedColor: colors.primary,
                    backgroundColor: colors.surface,
                    labelStyle: TextStyle(
                      color: _viewModel.filter == category
                          ? colors.onPrimary
                          : colors.onSurface,
                    ),
                    side: BorderSide(
                      color: _viewModel.filter == category
                          ? colors.primary
                          : colors.outlineVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_viewModel.markAllError case final error?)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Semantics(
                liveRegion: true,
                child: Text(error, style: TextStyle(color: colors.error)),
              ),
            ),
          if (_viewModel.isLoading && _viewModel.hasLoaded)
            const LinearProgressIndicator(),
          if (_viewModel.errorMessage != null && _viewModel.hasLoaded)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _viewModel.errorMessage!,
                    style: TextStyle(color: colors.error),
                  ),
                  TextButton(
                    onPressed: _viewModel.load,
                    child: Text(context.l10n.retry),
                  ),
                ],
              ),
            ),
          Expanded(child: _buildContent(visible)),
        ],
      );
    },
  );

  Widget _buildContent(List<AppNotification> visible) {
    if (!_viewModel.hasLoaded && _viewModel.isLoading) {
      return Center(
        child: CircularProgressIndicator(
          semanticsLabel: context.l10n.notifLoading,
        ),
      );
    }
    if (!_viewModel.hasLoaded && _viewModel.errorMessage != null) {
      return _InboxMessage(
        icon: Icons.cloud_off_outlined,
        title: _viewModel.errorMessage!,
        actionLabel: context.l10n.retry,
        onAction: _viewModel.load,
      );
    }
    if (visible.isEmpty) {
      final category = _viewModel.filter;
      final hasOtherNotices = _viewModel.notifications.isNotEmpty;
      final title = switch (category) {
        null => context.l10n.notifEmptyAll,
        NotificationCategory.social => context.l10n.notifEmptySocial,
        NotificationCategory.reminders => context.l10n.notifEmptyReminders,
        NotificationCategory.recommendations =>
          context.l10n.notifEmptyRecommendations,
      };
      final description = switch (category) {
        NotificationCategory.reminders => context.l10n.notifEmptyRemindersHint,
        NotificationCategory.social => context.l10n.notifEmptySocialHint,
        NotificationCategory.recommendations =>
          context.l10n.notifEmptyRecommendationsHint,
        null => context.l10n.notifEmptyAllHint,
      };
      return RefreshIndicator(
        onRefresh: _viewModel.load,
        child: _InboxMessage(
          icon: Icons.notifications_none,
          title: title,
          description: description,
          actionLabel: hasOtherNotices ? context.l10n.notifSeeAll : null,
          onAction: hasOtherNotices
              ? () => _viewModel.selectFilter(null)
              : null,
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _viewModel.load,
      child: ListView.builder(
        key: PageStorageKey(
          'notifications-${widget.userId}-${_viewModel.filter?.name ?? 'all'}',
        ),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: visible.length,
        itemBuilder: (context, index) {
          final notice = visible[index];
          final label = notificationDayLabel(
            notice.receivedAt,
            _viewModel.today,
          );
          final showHeading =
              index == 0 ||
              label !=
                  notificationDayLabel(
                    visible[index - 1].receivedAt,
                    _viewModel.today,
                  );
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showHeading)
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 12),
                    child: Semantics(
                      header: true,
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                NotificationCard(
                  personBlocked: _viewModel.isPersonBlocked(notice.person?.id),
                  key: ValueKey('notification-${notice.id}'),
                  notification: notice,
                  onOpen: () => _open(notice),
                  onRespond: (accept) =>
                      _viewModel.respond(notice.id, accept: accept),
                  profileAvailable: widget.onPersonSelected != null,
                  ownProfileAvailable: widget.onOwnProfileSelected != null,
                  reading: _viewModel.isReading(notice.id),
                  responding:
                      notice.requestId != null &&
                      _viewModel.isResponding(notice.requestId!),
                  error: _viewModel.errorFor(notice.id),
                  enabled: !_viewModel.isLoading,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InboxMessage extends StatelessWidget {
  const _InboxMessage({
    required this.icon,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
  });
  final IconData icon;
  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 40,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (description != null) ...[
                const SizedBox(height: 12),
                Text(description!, textAlign: TextAlign.center),
              ],
              if (onAction != null) ...[
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: onAction,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
