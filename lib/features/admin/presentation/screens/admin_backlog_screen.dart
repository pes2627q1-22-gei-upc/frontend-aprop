import '../widgets/admin_text_moderation_notice.dart';

import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/admin_event.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_events_repository.dart';
import '../view_models/admin_backlog_view_model.dart';
import '../widgets/admin_event_presentation.dart';
import 'admin_event_details_screen.dart';

/// Keeps list filters and loaded pages underneath detail routes. The entire
/// nested navigator is removed if the verified admin session is lost.
class AdminBacklogScreen extends StatefulWidget {
  const AdminBacklogScreen({
    super.key,
    required this.repository,
    required this.moderatorId,
    required this.onAccessRejected,
    this.isActive = true,
    this.refreshVersion = 0,
    this.onModerationChanged,
    this.isSessionCurrent,
  });
  final AdminEventsRepository repository;
  final String moderatorId;
  final ValueChanged<AdminModerationFailure> onAccessRejected;
  final bool isActive;
  final int refreshVersion;
  final VoidCallback? onModerationChanged;
  final bool Function()? isSessionCurrent;

  @override
  State<AdminBacklogScreen> createState() => _AdminBacklogScreenState();
}

class _AdminBacklogScreenState extends State<AdminBacklogScreen> {
  late final AdminBacklogViewModel _vm;
  final _navigator = GlobalKey<NavigatorState>();
  bool _accessReported = false;

  @override
  void initState() {
    super.initState();
    _vm = AdminBacklogViewModel(
      repository: widget.repository,
      isSessionCurrent: widget.isSessionCurrent,
    );
    _vm.addListener(_checkAccess);
    _vm.refresh();
  }

  @override
  void didUpdateWidget(covariant AdminBacklogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshVersion != oldWidget.refreshVersion) {
      // Account moderation can withdraw/restore the creator's events. Discard
      // a stale detail but preserve the list's filters and search controller.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _navigator.currentState?.popUntil((route) => route.isFirst);
        _vm.refresh();
      });
    }
  }

  void _checkAccess() {
    final failure = _vm.failure;
    if (failure?.rejectsAccess != true || _accessReported) return;
    _accessReported = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onAccessRejected(failure!);
    });
  }

  @override
  void dispose() {
    _vm.removeListener(_checkAccess);
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NavigatorPopHandler(
    enabled: widget.isActive,
    onPopWithResult: (_) => _navigator.currentState?.maybePop(),
    child: Navigator(
      key: _navigator,
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (context) => _BacklogList(
          viewModel: _vm,
          onOpen: (id) => _navigator.currentState!.push(
            MaterialPageRoute<void>(
              settings: RouteSettings(name: '/admin/backlog/$id'),
              builder: (_) => AdminEventDetailsScreen(
                repository: widget.repository,
                eventId: id,
                moderatorId: widget.moderatorId,
                isActive: () => widget.isActive,
                onChanged: () {
                  _vm.refresh();
                  widget.onModerationChanged?.call();
                },
                onAccessRejected: widget.onAccessRejected,
                isSessionCurrent: widget.isSessionCurrent,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _BacklogList extends StatefulWidget {
  const _BacklogList({required this.viewModel, required this.onOpen});
  final AdminBacklogViewModel viewModel;
  final ValueChanged<int> onOpen;
  @override
  State<_BacklogList> createState() => _BacklogListState();
}

class _BacklogListState extends State<_BacklogList> {
  final _search = TextEditingController();
  AdminBacklogViewModel get vm => widget.viewModel;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _apply({
    AdminReviewStatus? status,
    bool setStatus = false,
    AdminAlertFilter? alerts,
  }) {
    vm.apply(
      AdminEventFilter(
        status: setStatus ? status : vm.filter.status,
        alerts: alerts ?? vm.filter.alerts,
        query: _search.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: vm,
    builder: (context, _) {
      final l10n = context.l10n;
      return Scaffold(
        body: SingleChildScrollView(
          key: const PageStorageKey('admin-backlog-scroll'),
          padding: const EdgeInsets.all(24),
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.adminBacklogTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const ValueKey('admin-backlog-query'),
                    controller: _search,
                    maxLength: 100,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      labelText: l10n.adminSearchHint,
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onSubmitted: (_) => _apply(),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 240,
                        child: DropdownButtonFormField<String>(
                          key: const ValueKey('admin-backlog-status'),
                          initialValue: vm.filter.status?.name ?? 'all',
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.adminReviewFilter,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'pending',
                              child: Text(l10n.adminPending),
                            ),
                            DropdownMenuItem(
                              value: 'approved',
                              child: Text(l10n.adminApproved),
                            ),
                            DropdownMenuItem(
                              value: 'withdrawn',
                              child: Text(l10n.adminWithdrawn),
                            ),
                            DropdownMenuItem(
                              value: 'all',
                              child: Text(l10n.adminAllStates),
                            ),
                          ],
                          onChanged: (value) => _apply(
                            setStatus: true,
                            status: AdminReviewStatus.values
                                .where((s) => s.name == value)
                                .firstOrNull,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 260,
                        child: DropdownButtonFormField<AdminAlertFilter>(
                          key: const ValueKey('admin-backlog-alerts'),
                          initialValue: vm.filter.alerts,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.adminAlertFilter,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: AdminAlertFilter.all,
                              child: Text(l10n.adminAllAlerts),
                            ),
                            DropdownMenuItem(
                              value: AdminAlertFilter.flagged,
                              child: Text(l10n.adminWithAlerts),
                            ),
                            DropdownMenuItem(
                              value: AdminAlertFilter.unflagged,
                              child: Text(l10n.adminWithoutAlerts),
                            ),
                          ],
                          onChanged: (value) => _apply(alerts: value),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _apply(),
                        icon: const Icon(Icons.search),
                        label: Text(l10n.adminSearch),
                      ),
                      OutlinedButton.icon(
                        onPressed: vm.isLoading ? null : vm.refresh,
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.adminRefresh),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (vm.pendingCount case final count?)
                    Text(l10n.adminBacklogCount(count)),
                  if (vm.total case final total?)
                    Text(l10n.adminResultsCount(total)),
                  const SizedBox(height: 16),
                  if (vm.isLoading)
                    const Center(child: CircularProgressIndicator())
                  else ...[
                    if (vm.failure case final failure?) ...[
                      Text(
                        adminModerationMessage(l10n, failure),
                        key: const ValueKey('admin-backlog-error'),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: vm.loadMore,
                          child: Text(l10n.retry),
                        ),
                      ),
                    ],
                    if (vm.events.isEmpty && vm.failure == null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Text(
                          vm.hasMore
                              ? l10n.adminScanContinue
                              : l10n.adminBacklogEmpty,
                        ),
                      ),
                    for (final event in vm.events)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.title,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                AdminEventBadges(event: event),
                                AdminTextModerationNotice(event: event),
                                const SizedBox(height: 12),
                                Text(
                                  '${event.creator.displayName} · @${event.creator.username}',
                                ),
                                Text(event.municipality),
                                Text(adminDate(l10n, event.startsAt)),
                                Text(
                                  l10n.adminReportsCount(event.pendingReports),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  key: ValueKey('admin-event-${event.id}'),
                                  onPressed: () => widget.onOpen(event.id),
                                  icon: const Icon(Icons.open_in_new),
                                  label: Text(l10n.adminViewEvent),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (vm.isLoadingMore)
                      const Center(child: CircularProgressIndicator())
                    else if (vm.hasMore && vm.failure == null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton(
                          onPressed: vm.loadMore,
                          child: Text(l10n.adminLoadMore),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
