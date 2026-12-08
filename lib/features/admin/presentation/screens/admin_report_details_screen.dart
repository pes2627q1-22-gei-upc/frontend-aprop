import '../widgets/admin_detail_refresh_binding.dart';

import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/admin_report.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_reports_repository.dart';
import '../view_models/admin_report_details_view_model.dart';
import '../widgets/admin_event_presentation.dart';
import '../widgets/admin_report_presentation.dart';

class AdminReportDetailsScreen extends StatefulWidget {
  const AdminReportDetailsScreen({
    super.key,
    required this.repository,
    required this.reportId,
    required this.moderatorId,
    required this.onAccessRejected,
    required this.onChanged,
    this.isSessionCurrent,
    this.isActive,
    this.refreshSignal,
    this.onOpenEvent,
    this.onOpenUser,
  });
  final AdminReportsRepository repository;
  final int reportId;
  final String moderatorId;
  final ValueChanged<AdminModerationFailure> onAccessRejected;
  final VoidCallback onChanged;
  final bool Function()? isSessionCurrent;
  final bool Function()? isActive;
  final Listenable? refreshSignal;
  final Future<void> Function(int)? onOpenEvent;
  final Future<void> Function(String)? onOpenUser;
  @override
  State<AdminReportDetailsScreen> createState() =>
      _AdminReportDetailsScreenState();
}

class _AdminReportDetailsScreenState extends State<AdminReportDetailsScreen> {
  late final AdminReportDetailsViewModel _vm;
  late final AdminDetailRefreshBinding _refreshBinding;
  bool _accessReported = false, _confirmationOpen = false;

  @override
  void initState() {
    super.initState();
    _vm = AdminReportDetailsViewModel(
      repository: widget.repository,
      reportId: widget.reportId,
      moderatorId: widget.moderatorId,
      isSessionCurrent: widget.isSessionCurrent,
      onInvalidated: widget.onChanged,
    )..addListener(_observe);

    _refreshBinding = AdminDetailRefreshBinding(
      model: _vm,
      signal: widget.refreshSignal,
      isBusy: () => _vm.isLoading || _vm.isSaving,
      reload: _vm.load,
    );
    _vm.load();
  }

  void _observe() {
    final failure = _vm.failure;
    if (failure?.rejectsAccess == true) {
      if (_accessReported) return;
      _accessReported = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && (widget.isSessionCurrent?.call() ?? true)) {
          widget.onAccessRejected(failure!);
        }
      });
      return;
    }
  }

  @override
  void dispose() {
    _refreshBinding.dispose();

    _vm.removeListener(_observe);
    _vm.dispose();
    super.dispose();
  }

  Future<void> _resolve(AdminReportDecision decision) async {
    if (!_vm.canResolve ||
        _confirmationOpen ||
        widget.isActive?.call() == false) {
      return;
    }
    final report = _vm.report!;
    _confirmationOpen = true;
    try {
      final reason = await showDialog<String>(
        context: context,
        useRootNavigator: false,
        builder: (_) => _ResolutionDialog(report: report, decision: decision),
      );
      if (!mounted ||
          reason == null ||
          !_vm.canResolve ||
          widget.isActive?.call() == false ||
          !(ModalRoute.of(context)?.isCurrent ?? false)) {
        return;
      }
      await _vm.resolve(decision, reason);
    } finally {
      _confirmationOpen = false;
    }
  }

  Future<void> _openTarget(AdminReport report) async {
    if (report.type == AdminReportType.event) {
      final id = report.event?.id;
      if (id != null) await widget.onOpenEvent?.call(id);
    } else {
      final id = report.user?.id;
      if (id != null) await widget.onOpenUser?.call(id);
    }
    if (mounted) await _vm.load();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final l10n = context.l10n;
      final report = _vm.report;
      final busy = _vm.isLoading || _vm.isSaving;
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
                        key: const ValueKey('admin-report-back'),
                        onPressed: _vm.isSaving
                            ? null
                            : () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back),
                        label: Text(l10n.adminBackToReports),
                      ),
                    ),
                    if (busy) const LinearProgressIndicator(),
                    if (_vm.failure case final failure?)
                      AdminReportError(
                        failure: failure,
                        onRetry: busy ? null : _vm.load,
                      ),
                    if (report != null) ...[
                      Text(
                        l10n.adminReportNumber(report.id),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(
                            label: Text(
                              adminReportStateLabel(l10n, report.state),
                            ),
                          ),
                          Chip(
                            label: Text(
                              report.type == AdminReportType.user
                                  ? l10n.adminReportAgainstUser
                                  : l10n.adminReportAgainstEvent,
                            ),
                          ),
                          if (report.exOfficio)
                            Chip(label: Text(l10n.adminExOfficio)),
                        ],
                      ),
                      _section(l10n.adminReportTarget, [
                        Text(
                          report.targetName ?? l10n.adminReportTargetMissing,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (report.user case final user?) ...[
                          Text('@${user.username}'),
                          Text(
                            user.accountState == 'Deactivated'
                                ? l10n.adminAccountDeactivated
                                : l10n.adminAccountActive,
                          ),
                        ],
                        if (report.event case final event?) ...[
                          Text(adminStateLabel(l10n, event.state)),
                          if (event.startsAt case final date?)
                            Text(adminDate(l10n, date)),
                          Text(
                            '${l10n.adminCreator}: ${event.creator?.displayName ?? l10n.adminDeletedReporter}',
                          ),
                          SelectableText(event.description),
                          if (event.image.isNotEmpty)
                            AdminEventImage(url: event.image, height: 240),
                        ],
                        if ((report.type == AdminReportType.user &&
                                report.user != null &&
                                widget.onOpenUser != null) ||
                            (report.type == AdminReportType.event &&
                                report.event != null &&
                                widget.onOpenEvent != null))
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton(
                              key: const ValueKey('admin-report-open-target'),
                              onPressed: busy
                                  ? null
                                  : () => _openTarget(report),
                              child: Text(l10n.adminReportOpenTarget),
                            ),
                          ),
                      ]),
                      _section(l10n.reportReason, [
                        SelectableText(report.reason),
                        Text(
                          '${l10n.adminReporter}: ${report.reporter == null ? l10n.adminDeletedReporter : '@${report.reporter!.username}'}',
                        ),
                        Text(adminDate(l10n, report.createdAt)),
                      ]),
                      if (report.state != AdminReportState.pending)
                        _section(l10n.adminResolution, [
                          SelectableText(report.resolution ?? ''),
                          Text(
                            '${l10n.adminReviewedBy}: ${report.resolvedBy?.displayName ?? l10n.adminDeletedReporter}',
                          ),
                          if (report.resolvedAt case final date?)
                            Text(adminDate(l10n, date)),
                        ]),
                      if (_vm.result != null)
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            l10n.adminReportResolved,
                            key: const ValueKey('admin-report-resolved'),
                          ),
                        ),
                      if (_vm.result?.firebaseSynced == false)
                        Text(l10n.adminFirebaseSyncPending),
                      if (report.state == AdminReportState.pending) ...[
                        if (!report.canResolve(widget.moderatorId))
                          Text(
                            report.targetId == null ||
                                    report.type == AdminReportType.event &&
                                        report.event?.creator == null
                                ? l10n.adminReportTargetMissing
                                : l10n.adminReportOwn,
                          ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            FilledButton.icon(
                              key: const ValueKey('admin-report-accept'),
                              onPressed: _vm.canResolve
                                  ? () => _resolve(AdminReportDecision.accept)
                                  : null,
                              icon: const Icon(Icons.check),
                              label: Text(l10n.adminReportAccept),
                            ),
                            OutlinedButton.icon(
                              key: const ValueKey('admin-report-reject'),
                              onPressed: _vm.canResolve
                                  ? () => _resolve(AdminReportDecision.reject)
                                  : null,
                              icon: const Icon(Icons.close),
                              label: Text(l10n.adminReportReject),
                            ),
                          ],
                        ),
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
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    ),
  );
}

class _ResolutionDialog extends StatefulWidget {
  const _ResolutionDialog({required this.report, required this.decision});
  final AdminReport report;
  final AdminReportDecision decision;
  @override
  State<_ResolutionDialog> createState() => _ResolutionDialogState();
}

class _ResolutionDialogState extends State<_ResolutionDialog> {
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
    final accept = widget.decision == AdminReportDecision.accept;
    return AlertDialog(
      scrollable: true,
      title: Text(accept ? l10n.adminReportAccept : l10n.adminReportReject),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.report.targetName ?? l10n.adminReportTargetMissing,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(
                !accept
                    ? l10n.adminReportRejectBody
                    : widget.report.type == AdminReportType.user
                    ? l10n.adminReportAcceptUserBody
                    : l10n.adminReportAcceptEventBody,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('admin-report-resolution'),
                controller: _reason,
                minLines: 3,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: l10n.adminResolution,
                  helperText: l10n.reportReasonLimit,
                  helperMaxLines: 3,
                  errorMaxLines: 3,
                ),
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
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey('admin-report-confirm'),
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.of(context).pop(_reason.text.trim());
            }
          },
          child: Text(accept ? l10n.adminReportAccept : l10n.adminReportReject),
        ),
      ],
    );
  }
}
