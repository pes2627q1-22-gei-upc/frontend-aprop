import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/admin_report.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_reports_repository.dart';
import '../../repositories/admin_events_repository.dart';
import '../../repositories/admin_users_repository.dart';
import '../view_models/admin_reports_view_model.dart';
import '../widgets/admin_event_presentation.dart';
import '../widgets/admin_report_presentation.dart';
import 'admin_report_details_screen.dart';
import 'admin_event_details_screen.dart';
import 'admin_user_details_screen.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({
    super.key,
    required this.repository,
    required this.moderatorId,
    required this.onAccessRejected,
    required this.onModerationChanged,
    this.eventsRepository,
    this.usersRepository,
    this.isSessionCurrent,
    this.isActive = true,
    this.refreshVersion = 0,
  });
  final AdminReportsRepository repository;
  final String moderatorId;
  final ValueChanged<AdminModerationFailure> onAccessRejected;
  final VoidCallback onModerationChanged;
  final AdminEventsRepository? eventsRepository;
  final AdminUsersRepository? usersRepository;
  final bool Function()? isSessionCurrent;
  final bool isActive;
  final int refreshVersion;
  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  late final AdminReportsViewModel _vm;
  final _navigator = GlobalKey<NavigatorState>();
  bool _accessReported = false;
  final _detailRefresh = ValueNotifier(0);
  @override
  void initState() {
    super.initState();
    _vm = AdminReportsViewModel(
      repository: widget.repository,
      isSessionCurrent: widget.isSessionCurrent,
    )..addListener(_checkAccess);
    _vm.refresh();
  }

  void _checkAccess() {
    final failure = _vm.failure;
    if (failure?.rejectsAccess != true || _accessReported) return;
    _accessReported = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (widget.isSessionCurrent?.call() ?? true)) {
        widget.onAccessRejected(failure!);
      }
    });
  }

  @override
  void didUpdateWidget(covariant AdminReportsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshVersion != widget.refreshVersion) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // Preserve an in-flight resolution. The detail reloads after it settles.
        _detailRefresh.value++;
        _vm.refresh();
      });
    }
  }

  void _changed() {
    if (!mounted || widget.isSessionCurrent?.call() == false) return;
    _vm.refresh();
    widget.onModerationChanged();
  }

  Future<void> _openEvent(int id) async {
    final repository = widget.eventsRepository;
    if (repository == null) return;
    await _navigator.currentState!.push<void>(
      MaterialPageRoute(
        builder: (_) => AdminEventDetailsScreen(
          repository: repository,
          isActive: () => widget.isActive,
          refreshSignal: _detailRefresh,
          eventId: id,
          moderatorId: widget.moderatorId,
          onChanged: _changed,
          onAccessRejected: widget.onAccessRejected,
          isSessionCurrent: widget.isSessionCurrent,
        ),
      ),
    );
  }

  Future<void> _openUser(String id) async {
    final repository = widget.usersRepository;
    if (repository == null) return;
    await _navigator.currentState!.push<void>(
      MaterialPageRoute(
        builder: (_) => AdminUserDetailsScreen(
          repository: repository,
          isActive: () => widget.isActive,
          refreshSignal: _detailRefresh,
          userId: id,
          moderatorId: widget.moderatorId,
          onChanged: _changed,
          onAccessRejected: widget.onAccessRejected,
          isSessionCurrent: widget.isSessionCurrent,
          onOpenEvent: widget.eventsRepository == null ? null : _openEvent,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _detailRefresh.dispose();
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
        builder: (_) => _ReportList(
          viewModel: _vm,
          onOpen: (id) {
            if (!widget.isActive || _navigator.currentState!.canPop()) return;
            _navigator.currentState!.push<void>(
              MaterialPageRoute(
                settings: RouteSettings(name: '/admin/reports/$id'),
                builder: (_) => AdminReportDetailsScreen(
                  repository: widget.repository,
                  reportId: id,
                  moderatorId: widget.moderatorId,
                  isSessionCurrent: widget.isSessionCurrent,
                  isActive: () => widget.isActive,
                  refreshSignal: _detailRefresh,
                  onAccessRejected: widget.onAccessRejected,
                  onChanged: _changed,
                  onOpenEvent: widget.eventsRepository == null
                      ? null
                      : _openEvent,
                  onOpenUser: widget.usersRepository == null ? null : _openUser,
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _ReportList extends StatelessWidget {
  const _ReportList({required this.viewModel, required this.onOpen});
  final AdminReportsViewModel viewModel;
  final ValueChanged<int> onOpen;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) {
      final vm = viewModel;
      final l10n = context.l10n;
      return Scaffold(
        body: SingleChildScrollView(
          key: const PageStorageKey('admin-reports-scroll'),
          padding: const EdgeInsets.all(24),
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.adminReports,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  // TODO(DP-108): confirm admin report filters/layout without a dedicated mockup.
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 280,
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l10n.adminReportStatusFilter,
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<AdminReportState?>(
                              key: const ValueKey('admin-report-state-filter'),
                              value: vm.filter.state,
                              isExpanded: true,
                              itemHeight: null,
                              items: [
                                DropdownMenuItem(
                                  value: null,
                                  child: Text(l10n.adminAllStates),
                                ),
                                for (final state in AdminReportState.values)
                                  DropdownMenuItem(
                                    value: state,
                                    child: Text(
                                      adminReportStateLabel(l10n, state),
                                    ),
                                  ),
                              ],
                              onChanged: (state) => vm.apply(
                                AdminReportFilter(
                                  state: state,
                                  type: vm.filter.type,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 280,
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l10n.adminReportTypeFilter,
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<AdminReportType?>(
                              key: const ValueKey('admin-report-type-filter'),
                              value: vm.filter.type,
                              isExpanded: true,
                              itemHeight: null,
                              items: [
                                DropdownMenuItem(
                                  value: null,
                                  child: Text(l10n.adminReportAllTypes),
                                ),
                                DropdownMenuItem(
                                  value: AdminReportType.user,
                                  child: Text(l10n.adminUsers),
                                ),
                                DropdownMenuItem(
                                  value: AdminReportType.event,
                                  child: Text(l10n.adminReportEvents),
                                ),
                              ],
                              onChanged: (type) => vm.apply(
                                AdminReportFilter(
                                  state: vm.filter.state,
                                  type: type,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      TextButton.icon(
                        key: const ValueKey('admin-reports-refresh'),
                        onPressed: vm.isLoading ? null : vm.refresh,
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.adminRefresh),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (vm.isLoading || vm.isLoadingMore)
                    const LinearProgressIndicator(),
                  if (vm.failure case final failure?)
                    AdminReportError(
                      failure: failure,
                      onRetry: vm.isLoading
                          ? null
                          : vm.reports.isNotEmpty && vm.hasMore
                          ? vm.loadMore
                          : vm.refresh,
                    ),
                  if (vm.total case final total?)
                    Text(l10n.adminReportTotal(total)),
                  if (!vm.isLoading && vm.failure == null && vm.reports.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Text(l10n.adminReportsEmpty),
                    ),
                  for (final report in vm.reports)
                    Card(
                      child: ListTile(
                        key: ValueKey('admin-report-${report.id}'),
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(
                          report.targetName ?? l10n.adminReportTargetMissing,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${l10n.adminReportNumber(report.id)} · ${adminReportStateLabel(l10n, report.state)}',
                            ),
                            Text(
                              report.type == AdminReportType.user
                                  ? l10n.adminReportAgainstUser
                                  : l10n.adminReportAgainstEvent,
                            ),
                            Text(
                              report.reason,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(adminDate(l10n, report.createdAt)),
                            if (report.exOfficio) Text(l10n.adminExOfficio),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => onOpen(report.id),
                      ),
                    ),
                  if (vm.hasMore && !vm.isLoading)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton(
                        key: const ValueKey('admin-reports-more'),
                        onPressed: vm.isLoadingMore ? null : vm.loadMore,
                        child: Text(l10n.adminReportsMore),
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
