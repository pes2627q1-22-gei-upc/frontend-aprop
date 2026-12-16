import '../widgets/admin_detail_refresh_binding.dart';
import '../widgets/admin_text_moderation_notice.dart';

import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/admin_event.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_events_repository.dart';
import '../view_models/admin_event_details_view_model.dart';
import '../widgets/admin_event_presentation.dart';

class AdminEventDetailsScreen extends StatefulWidget {
  const AdminEventDetailsScreen({
    super.key,
    required this.repository,
    required this.eventId,
    required this.moderatorId,
    required this.onChanged,
    required this.onAccessRejected,
    this.isSessionCurrent,
    this.isActive,
    this.refreshSignal,
  });

  final AdminEventsRepository repository;
  final int eventId;
  final String moderatorId;
  final VoidCallback onChanged;
  final ValueChanged<AdminModerationFailure> onAccessRejected;
  final bool Function()? isSessionCurrent;
  final bool Function()? isActive;
  final Listenable? refreshSignal;

  @override
  State<AdminEventDetailsScreen> createState() =>
      _AdminEventDetailsScreenState();
}

class _AdminEventDetailsScreenState extends State<AdminEventDetailsScreen> {
  late final AdminEventDetailsViewModel _vm;
  late final AdminDetailRefreshBinding _refreshBinding;
  bool _accessReported = false;

  @override
  void initState() {
    super.initState();
    _vm = AdminEventDetailsViewModel(
      repository: widget.repository,
      eventId: widget.eventId,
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
    if (failure?.rejectsAccess != true || _accessReported) return;
    _accessReported = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onAccessRejected(failure!);
    });
  }

  @override
  void dispose() {
    _refreshBinding.dispose();
    _vm.removeListener(_checkAccess);
    _vm.dispose();
    super.dispose();
  }

  Future<void> _approve() async {
    if (widget.isActive?.call() == false ||
        !(ModalRoute.of(context)?.isCurrent ?? false)) {
      return;
    }
    final success = await _vm.approve();
    if (!mounted || !success) return;
    widget.onChanged();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.adminApproveDone)));
  }

  Future<void> _withdraw() async {
    if (!_vm.canWithdraw || widget.isActive?.call() == false) return;
    final reason = await showDialog<String>(
      context: context,
      useRootNavigator: false,
      builder: (_) => const _WithdrawalDialog(),
    );
    if (!mounted ||
        reason == null ||
        widget.isActive?.call() == false ||
        !(ModalRoute.of(context)?.isCurrent ?? false)) {
      return;
    }
    final success = await _vm.withdraw(reason);
    if (!mounted || !success) return;
    widget.onChanged();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.adminWithdrawDone)));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final l10n = context.l10n;
      final detail = _vm.detail;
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
                        key: const ValueKey('admin-backlog-back'),
                        onPressed: _vm.isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back),
                        label: Text(l10n.adminBackToBacklog),
                      ),
                    ),
                    if (_vm.isLoading)
                      const Center(child: CircularProgressIndicator()),
                    if (_vm.failure case final failure?)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                adminModerationMessage(l10n, failure),
                                key: const ValueKey('admin-detail-error'),
                              ),
                              TextButton(
                                onPressed: _vm.isSaving || _vm.isLoading
                                    ? null
                                    : _vm.load,
                                child: Text(l10n.adminRefresh),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (detail != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        header: true,
                        child: SelectableText(
                          detail.event.title,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      const SizedBox(height: 12),
                      AdminEventBadges(event: detail.event),
                      AdminTextModerationNotice(
                        event: detail.event,
                        showUnflagged: true,
                      ),
                      const SizedBox(height: 16),
                      AdminEventImage(
                        url: detail.event.image,
                        version: (
                          detail.event.imageScanned,
                          detail.event.imageWarning,
                          detail.event.imageScannedAt,
                        ),
                        height: 240,
                        concealed:
                            detail.event.imageScanned != true ||
                            detail.event.imageWarning != false,
                      ),
                      const SizedBox(height: 24),
                      _section(l10n.adminDescription, [
                        SelectableText(
                          detail.event.description.isEmpty
                              ? l10n.adminNoDescription
                              : detail.event.description,
                        ),
                      ]),
                      _section(l10n.adminSchedule, [
                        Text(adminDate(l10n, detail.event.startsAt)),
                        if (detail.event.endsAt case final end?)
                          Text(adminDate(l10n, end)),
                      ]),
                      _section(l10n.adminLocation, [
                        SelectableText(
                          [
                                    detail.event.place,
                                    detail.event.address,
                                    detail.event.municipality,
                                  ]
                                  .where((text) => text.trim().isNotEmpty)
                                  .join(' · ')
                                  .isEmpty
                              ? l10n.adminNoLocation
                              : [
                                      detail.event.place,
                                      detail.event.address,
                                      detail.event.municipality,
                                    ]
                                    .where((text) => text.trim().isNotEmpty)
                                    .join(' · '),
                        ),
                      ]),
                      _section(l10n.adminCreator, [
                        SelectableText(detail.event.creator.displayName),
                        SelectableText('@${detail.event.creator.username}'),
                        SelectableText(detail.event.creator.email),
                        Text(
                          '${l10n.adminAccountState}: ${switch (detail.event.creator.accountState) {
                            'Active' => l10n.adminAccountActive,
                            'Deactivated' => l10n.adminAccountDeactivated,
                            _ => detail.event.creator.accountState,
                          }}',
                        ),
                        Text(
                          '${l10n.adminCreatedAt}: ${adminDate(l10n, detail.event.createdAt)}',
                        ),
                      ]),
                      if (detail.event.reviewedBy case final reviewer?)
                        _section(l10n.adminReviewedBy, [
                          Text(
                            '${reviewer.displayName} · @${reviewer.username}',
                          ),
                          if (detail.event.reviewedAt case final date?)
                            Text(adminDate(l10n, date)),
                        ]),
                      _section(l10n.adminReportsTitle, [
                        Text(
                          l10n.adminReportsCount(detail.event.pendingReports),
                        ),
                        if (!_vm.reportsCurrent)
                          Text(l10n.adminReportsStale)
                        else if (detail.reports.isEmpty)
                          Text(l10n.adminNoReports)
                        else
                          for (final report in detail.reports) _report(report),
                      ]),
                      if (detail.event.isOwn(widget.moderatorId))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(l10n.adminOwnEvent),
                        ),
                      Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          FilledButton.icon(
                            key: const ValueKey('admin-approve'),
                            onPressed: _vm.canApprove ? _approve : null,
                            icon: const Icon(Icons.check),
                            label: Text(l10n.adminApprove),
                          ),
                          OutlinedButton.icon(
                            key: const ValueKey('admin-withdraw'),
                            onPressed: _vm.canWithdraw ? _withdraw : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            label: Text(l10n.adminWithdraw),
                          ),
                        ],
                      ),
                      if (_vm.isSaving)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: LinearProgressIndicator(),
                        ),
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
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );

  Widget _report(AdminEventReport report) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '#${report.id} · ${switch (report.state) {
                'Pending' => l10n.adminReportPending,
                'Accepted' => l10n.adminReportAccepted,
                _ => l10n.adminReportRejected,
              }}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (report.exOfficio) Text(l10n.adminExOfficio),
            Text(
              report.reporter == null
                  ? l10n.adminDeletedReporter
                  : '@${report.reporter!.username}',
            ),
            Text(adminDate(l10n, report.createdAt)),
            const SizedBox(height: 8),
            SelectableText(report.reason),
            if (report.resolution case final resolution?) ...[
              const SizedBox(height: 8),
              Text(l10n.adminResolution),
              SelectableText(resolution),
            ],
            if (report.resolvedBy case final reviewer?)
              Text('${l10n.adminReviewedBy}: @${reviewer.username}'),
            if (report.resolvedAt case final date?) Text(adminDate(l10n, date)),
          ],
        ),
      ),
    );
  }
}

class _WithdrawalDialog extends StatefulWidget {
  const _WithdrawalDialog();
  @override
  State<_WithdrawalDialog> createState() => _WithdrawalDialogState();
}

class _WithdrawalDialogState extends State<_WithdrawalDialog> {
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
      title: Text(l10n.adminWithdrawalTitle),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.adminWithdrawalBody),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('admin-withdraw-reason'),
                  controller: _reason,
                  minLines: 3,
                  maxLines: 7,
                  decoration: InputDecoration(labelText: l10n.adminReason),
                  validator: (value) =>
                      value == null ||
                          value.trim().isEmpty ||
                          value.trim().runes.length > 1000
                      ? l10n.adminReasonInvalid
                      : null,
                ),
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
          key: const ValueKey('admin-withdraw-confirm'),
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.of(context).pop(_reason.text.trim());
            }
          },
          child: Text(l10n.adminWithdraw),
        ),
      ],
    );
  }
}
