import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/admin_moderation_failure.dart';
import '../../models/admin_user.dart';
import '../../repositories/admin_events_repository.dart';
import '../../repositories/admin_users_repository.dart';
import '../view_models/admin_users_view_model.dart';
import '../widgets/admin_user_presentation.dart';
import 'admin_event_details_screen.dart';
import 'admin_user_details_screen.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({
    super.key,
    required this.repository,
    required this.moderatorId,
    required this.onAccessRejected,
    required this.onModerationChanged,
    this.eventsRepository,
    this.isActive = true,
    this.refreshVersion = 0,
    this.isSessionCurrent,
  });
  final AdminUsersRepository repository;
  final AdminEventsRepository? eventsRepository;
  final String moderatorId;
  final ValueChanged<AdminModerationFailure> onAccessRejected;
  final VoidCallback onModerationChanged;
  final bool isActive;
  final int refreshVersion;
  final bool Function()? isSessionCurrent;
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  late final AdminUsersViewModel _vm;
  final _navigator = GlobalKey<NavigatorState>();
  bool _accessReported = false;
  @override
  void initState() {
    super.initState();
    _vm = AdminUsersViewModel(
      repository: widget.repository,
      isSessionCurrent: widget.isSessionCurrent,
    );
    _vm.addListener(_checkAccess);
    _vm.refresh();
  }

  @override
  void didUpdateWidget(covariant AdminUsersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshVersion != widget.refreshVersion) {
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

  void _changed() {
    _vm.refresh();
    widget.onModerationChanged();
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
        builder: (_) => _UserList(
          viewModel: _vm,
          onOpen: (id) => _navigator.currentState!.push(
            MaterialPageRoute<void>(
              settings: RouteSettings(name: '/admin/users/$id'),
              builder: (_) => AdminUserDetailsScreen(
                repository: widget.repository,
                userId: id,
                moderatorId: widget.moderatorId,
                isActive: () => widget.isActive,
                onChanged: _changed,
                onAccessRejected: widget.onAccessRejected,
                isSessionCurrent: widget.isSessionCurrent,
                onOpenEvent: widget.eventsRepository == null
                    ? null
                    : (eventId) async {
                        await _navigator.currentState!.push(
                          MaterialPageRoute<void>(
                            builder: (_) => AdminEventDetailsScreen(
                              repository: widget.eventsRepository!,
                              eventId: eventId,
                              moderatorId: widget.moderatorId,
                              isActive: () => widget.isActive,
                              onChanged: _changed,
                              onAccessRejected: widget.onAccessRejected,
                              isSessionCurrent: widget.isSessionCurrent,
                            ),
                          ),
                        );
                      },
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _UserList extends StatefulWidget {
  const _UserList({required this.viewModel, required this.onOpen});
  final AdminUsersViewModel viewModel;
  final ValueChanged<String> onOpen;
  @override
  State<_UserList> createState() => _UserListState();
}

class _UserListState extends State<_UserList> {
  final _search = TextEditingController();
  AdminUsersViewModel get vm => widget.viewModel;
  void _apply({
    AdminAccountState? state,
    bool setStateFilter = false,
    bool? reported,
  }) => vm.apply(
    AdminUserFilter(
      query: _search.text.trim(),
      state: setStateFilter ? state : vm.filter.state,
      onlyReported: reported ?? vm.filter.onlyReported,
    ),
  );
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: vm,
    builder: (context, _) {
      final l10n = context.l10n;
      return Scaffold(
        body: SingleChildScrollView(
          key: const PageStorageKey('admin-users-scroll'),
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
                      l10n.adminUsers,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const ValueKey('admin-users-query'),
                    controller: _search,
                    maxLength: 100,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      labelText: l10n.adminUserSearchHint,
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
                          key: const ValueKey('admin-users-state'),
                          initialValue: vm.filter.state?.name ?? 'all',
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.adminAccountState,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'all',
                              child: Text(l10n.adminAllStates),
                            ),
                            DropdownMenuItem(
                              value: 'active',
                              child: Text(l10n.adminAccountActive),
                            ),
                            DropdownMenuItem(
                              value: 'deactivated',
                              child: Text(l10n.adminAccountDeactivated),
                            ),
                          ],
                          onChanged: (value) => _apply(
                            setStateFilter: true,
                            state: AdminAccountState.values
                                .where((s) => s.name == value)
                                .firstOrNull,
                          ),
                        ),
                      ),
                      FilterChip(
                        label: Text(l10n.adminUsersReported),
                        selected: vm.filter.onlyReported,
                        onSelected: (value) => _apply(reported: value),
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
                  if (vm.total case final total?)
                    Text(l10n.adminResultsCount(total)),
                  if (vm.isLoading)
                    const Center(child: CircularProgressIndicator()),
                  if (vm.failure case final failure?)
                    AdminUserError(
                      failure: failure,
                      onRetry: vm.isLoading
                          ? null
                          : (vm.users.isEmpty ? vm.refresh : vm.loadMore),
                    ),
                  if (!vm.isLoading && vm.failure == null && vm.users.isEmpty)
                    Text(l10n.adminUsersEmpty),
                  for (final user in vm.users)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.person.displayName,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text('@${user.person.username}'),
                              Text(user.person.email),
                              AdminUserBadges(user: user),
                              Text(l10n.adminReportsCount(user.pendingReports)),
                              Text(
                                l10n.adminUserEventsCount(
                                  user.unofficialEvents,
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                key: ValueKey('admin-user-${user.id}'),
                                onPressed: () => widget.onOpen(user.id),
                                icon: const Icon(Icons.person_outline),
                                label: Text(l10n.adminViewUser),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (vm.isLoadingMore)
                    const Center(child: CircularProgressIndicator())
                  else if (vm.hasMore && vm.failure == null && !vm.isLoading)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton(
                        onPressed: vm.loadMore,
                        child: Text(l10n.adminLoadMore),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
