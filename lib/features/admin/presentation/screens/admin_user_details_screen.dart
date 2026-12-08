import '../widgets/admin_detail_refresh_binding.dart';

import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/admin_user.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_users_repository.dart';
import '../view_models/admin_user_details_view_model.dart';
import '../widgets/admin_event_presentation.dart';
import '../widgets/admin_user_presentation.dart';

class AdminUserDetailsScreen extends StatefulWidget {
  const AdminUserDetailsScreen({
    super.key,
    required this.repository,
    required this.userId,
    required this.moderatorId,
    required this.onChanged,
    required this.onAccessRejected,
    this.isSessionCurrent,
    this.isActive,
    this.refreshSignal,
    this.onOpenEvent,
  });
  final AdminUsersRepository repository;
  final String userId;
  final String moderatorId;
  final VoidCallback onChanged;
  final ValueChanged<AdminModerationFailure> onAccessRejected;
  final bool Function()? isSessionCurrent;
  final bool Function()? isActive;
  final Listenable? refreshSignal;
  final Future<void> Function(int)? onOpenEvent;
  @override
  State<AdminUserDetailsScreen> createState() => _AdminUserDetailsScreenState();
}

class _AdminUserDetailsScreenState extends State<AdminUserDetailsScreen> {
  late final AdminUserDetailsViewModel _vm;
  late final AdminDetailRefreshBinding _refreshBinding;
  bool _accessReported = false;
  int _seenChangeVersion = 0;
  @override
  void initState() {
    super.initState();
    _vm = AdminUserDetailsViewModel(
      repository: widget.repository,
      userId: widget.userId,
      moderatorId: widget.moderatorId,
      isSessionCurrent: widget.isSessionCurrent,
    );
    _vm.addListener(_checkAccess);
    _refreshBinding = AdminDetailRefreshBinding(
      model: _vm,
      signal: widget.refreshSignal,
      isBusy: () => _vm.isLoading || _vm.isSaving,
      reload: _vm.load,
    );
    _vm.load();
  }

  void _checkAccess() {
    final failure = _vm.failure;
    if (failure?.rejectsAccess == true) {
      if (_accessReported) return;
      _accessReported = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onAccessRejected(failure!);
      });
      return;
    }
    if (_vm.changeVersion == _seenChangeVersion) return;
    _seenChangeVersion = _vm.changeVersion;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (widget.isSessionCurrent?.call() ?? true)) {
        widget.onChanged();
      }
    });
  }

  @override
  void dispose() {
    _refreshBinding.dispose();
    _vm.removeListener(_checkAccess);
    _vm.dispose();
    super.dispose();
  }

  Future<void> _change({required bool deactivate}) async {
    if (widget.isActive?.call() == false ||
        (deactivate ? !_vm.canDeactivate : !_vm.canReactivate)) {
      return;
    }
    final confirmation = await showDialog<String>(
      context: context,
      useRootNavigator: false,
      builder: (_) => _UserModerationDialog(deactivate: deactivate),
    );
    if (!mounted ||
        confirmation == null ||
        widget.isActive?.call() == false ||
        !(ModalRoute.of(context)?.isCurrent ?? false)) {
      return;
    }
    if (deactivate) {
      await _vm.deactivate(confirmation);
    } else {
      await _vm.reactivate();
    }
  }

  Future<void> _openEvent(int id) async {
    await widget.onOpenEvent!(id);
    if (mounted) await _vm.load();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final l10n = context.l10n;
      final detail = _vm.detail;
      final user = detail?.user;
      return PopScope(
        canPop: !_vm.isSaving,
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: const ValueKey('admin-users-back'),
                        onPressed: _vm.isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back),
                        label: Text(l10n.adminBackToUsers),
                      ),
                    ),
                    if (_vm.isLoading)
                      const Center(child: CircularProgressIndicator()),
                    if (_vm.failure case final failure?)
                      AdminUserError(
                        failure: failure,
                        onRetry: _vm.isLoading || _vm.isSaving
                            ? null
                            : _vm.load,
                      ),
                    if (detail != null && user != null) ...[
                      Semantics(
                        header: true,
                        child: SelectableText(
                          user.person.displayName,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      SelectableText('@${user.person.username}'),
                      SelectableText(user.person.email),
                      const SizedBox(height: 12),
                      AdminUserBadges(user: user),
                      Text(
                        '${l10n.adminRegisteredAt}: ${adminDate(l10n, user.registeredAt)}',
                      ),
                      Text(l10n.adminReportsCount(user.pendingReports)),
                      Text(
                        l10n.adminAcceptedReportsCount(user.acceptedReports),
                      ),
                      Text(l10n.adminUserEventsCount(user.unofficialEvents)),
                      if (user.state == AdminAccountState.deactivated)
                        _section(l10n.adminDeactivation, [
                          if (user.deactivationReason case final reason?)
                            SelectableText(reason),
                          if (user.deactivatedBy case final person?)
                            Text('@${person.username}'),
                          if (user.deactivatedAt case final date?)
                            Text(adminDate(l10n, date)),
                        ]),
                      if (_vm.result case final result?)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  result.user.state ==
                                          AdminAccountState.deactivated
                                      ? l10n.adminDeactivateDone(
                                          result.affectedEvents,
                                        )
                                      : l10n.adminReactivateDone(
                                          result.affectedEvents,
                                        ),
                                ),
                                if (!result.firebaseSynced)
                                  Text(l10n.adminFirebaseSyncPending),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      if (user.isSelf(widget.moderatorId))
                        Text(l10n.adminSelfModeration)
                      else if (user.isAdmin &&
                          user.state == AdminAccountState.active)
                        Text(l10n.adminProtectedModerator),
                      Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          if (user.state == AdminAccountState.active)
                            OutlinedButton.icon(
                              key: const ValueKey('admin-deactivate'),
                              onPressed: _vm.canDeactivate
                                  ? () => _change(deactivate: true)
                                  : null,
                              icon: const Icon(Icons.block),
                              label: Text(l10n.adminDeactivate),
                            )
                          else
                            FilledButton.icon(
                              key: const ValueKey('admin-reactivate'),
                              onPressed: _vm.canReactivate
                                  ? () => _change(deactivate: false)
                                  : null,
                              icon: const Icon(Icons.restore),
                              label: Text(l10n.adminReactivate),
                            ),
                        ],
                      ),
                      if (_vm.isSaving) const LinearProgressIndicator(),
                      if (!_vm.relatedCurrent)
                        Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Text(l10n.adminUserRelatedStale),
                        )
                      else ...[
                        _section(l10n.adminUserEvents, [
                          if (detail.events.isEmpty)
                            Text(l10n.adminUserNoEvents),
                          for (final event in detail.events)
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SelectableText(
                                      event.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    AdminEventBadges(event: event),
                                    Text(adminDate(l10n, event.startsAt)),
                                    if (widget.onOpenEvent != null)
                                      TextButton(
                                        key: ValueKey(
                                          'admin-user-event-${event.id}',
                                        ),
                                        onPressed: _vm.isSaving
                                            ? null
                                            : () => _openEvent(event.id),
                                        child: Text(l10n.adminViewEvent),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          // TODO(DP-101): the backend embeds only its first 50 related
                          // events/reports, without cursors. Never claim completeness.
                          if (user.unofficialEvents > detail.events.length ||
                              detail.events.length >= 50)
                            Text(l10n.adminUserRelatedLimit),
                        ]),
                        _section(l10n.adminUserReports, [
                          if (detail.reports.isEmpty) Text(l10n.adminNoReports),
                          for (final item in detail.reports)
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.isEvent
                                          ? l10n.adminReportAgainstEvent
                                          : l10n.adminReportAgainstUser,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    if (item.eventTitle case final title?)
                                      SelectableText(title),
                                    Text(switch (item.report.state) {
                                      'Pending' => l10n.adminReportPending,
                                      'Accepted' => l10n.adminReportAccepted,
                                      _ => l10n.adminReportRejected,
                                    }),
                                    SelectableText(item.report.reason),
                                    Text(
                                      adminDate(l10n, item.report.createdAt),
                                    ),
                                    if (item.report.exOfficio)
                                      Text(l10n.adminExOfficio),
                                    if (item.report.reporter case final person?)
                                      Text(
                                        '${l10n.adminReporter}: @${person.username}',
                                      ),
                                    if (item.report.resolution
                                        case final resolution?) ...[
                                      Text(l10n.adminResolution),
                                      SelectableText(resolution),
                                    ],
                                    if (item.report.resolvedBy
                                        case final person?)
                                      Text(
                                        '${l10n.adminReviewedBy}: @${person.username}',
                                      ),
                                    if (item.report.resolvedAt case final date?)
                                      Text(adminDate(l10n, date)),
                                  ],
                                ),
                              ),
                            ),
                          if (detail.reports.length >= 50)
                            Text(l10n.adminUserRelatedLimit),
                        ]),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
  Widget _section(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        ...children,
      ],
    ),
  );
}

class _UserModerationDialog extends StatefulWidget {
  const _UserModerationDialog({required this.deactivate});
  final bool deactivate;
  @override
  State<_UserModerationDialog> createState() => _UserModerationDialogState();
}

class _UserModerationDialogState extends State<_UserModerationDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        widget.deactivate ? l10n.adminDeactivate : l10n.adminReactivate,
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.deactivate
                      ? l10n.adminDeactivateBody
                      : l10n.adminReactivateBody,
                ),
                if (widget.deactivate) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const ValueKey('admin-user-reason'),
                    controller: _reason,
                    minLines: 3,
                    maxLines: 7,
                    decoration: InputDecoration(
                      labelText: l10n.adminUserReason,
                    ),
                    validator: (value) =>
                        value == null ||
                            value.trim().isEmpty ||
                            value.trim().runes.length > 1000
                        ? l10n.adminReasonInvalid
                        : null,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey('admin-user-confirm'),
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.of(context).pop(_reason.text.trim());
            }
          },
          child: Text(
            widget.deactivate ? l10n.adminDeactivate : l10n.adminReactivate,
          ),
        ),
      ],
    );
  }
}
