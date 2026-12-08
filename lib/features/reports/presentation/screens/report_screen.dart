import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/report_target.dart';
import '../../repositories/report_repository.dart';
import '../view_models/report_view_model.dart';

// TODO(DP-106): validate this form and entry points with the team (no approved mockup).
/// Owns its draft and ViewModel; returns true only after a confirmed submission.
class ReportScreen extends StatefulWidget {
  const ReportScreen({
    super.key,
    required this.target,
    required this.repository,
    required this.accountId,
  });

  final String accountId;
  final ReportTarget target;
  final ReportRepository repository;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late ReportViewModel _viewModel;
  final _reasonController = TextEditingController();

  void _createModel() {
    _viewModel = ReportViewModel(
      target: widget.target,
      repository: widget.repository,
      accountId: widget.accountId,
    );
  }

  @override
  void initState() {
    super.initState();
    _createModel();
  }

  @override
  void didUpdateWidget(covariant ReportScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.accountId != widget.accountId ||
        oldWidget.target != widget.target ||
        oldWidget.repository != widget.repository) {
      _viewModel.dispose();
      _reasonController.clear();
      _createModel();
    }
  }

  Future<void> _submit() async {
    final model = _viewModel;
    FocusScope.of(context).unfocus();
    final sent = await model.submit();
    if (!mounted || !identical(model, _viewModel) || !sent) return;
    Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _viewModel,
    builder: (context, child) {
      final l10n = context.l10n;
      final theme = Theme.of(context);
      return PopScope<bool>(
        canPop: !_viewModel.isSubmitting,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              widget.target.kind == ReportTargetKind.user
                  ? l10n.reportUser
                  : l10n.reportActivity,
            ),
            leading: IconButton(
              tooltip: l10n.goBack,
              icon: const Icon(Icons.arrow_back),
              onPressed: _viewModel.isSubmitting
                  ? null
                  : () => Navigator.of(context).maybePop(),
            ),
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.target.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.reportExplanation,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          key: const ValueKey('report-reason'),
                          controller: _reasonController,
                          onChanged: _viewModel.setReason,
                          enabled:
                              !_viewModel.isSubmitting &&
                              !_viewModel.alreadyPending,
                          minLines: 4,
                          maxLines: 8,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: l10n.reportReason,
                            hintText: l10n.reportReasonHint,
                            errorText: _viewModel.reasonError,
                            errorMaxLines: 3,
                            helperText: l10n.reportReasonLimit,
                            helperMaxLines: 3,
                            alignLabelWithHint: true,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        if (_viewModel.errorMessage case final error?) ...[
                          const SizedBox(height: 16),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              error,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('report-submit'),
                      onPressed: _viewModel.canSubmit ? _submit : null,
                      child: Text(
                        _viewModel.isSubmitting
                            ? l10n.reportSending
                            : l10n.reportSubmit,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
