import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../../l10n/app_localizations.dart';
import '../../models/admin_report.dart';
import '../../models/admin_moderation_failure.dart';
import 'admin_event_presentation.dart';

String adminReportStateLabel(AppLocalizations l10n, AdminReportState state) =>
    switch (state) {
      AdminReportState.pending => l10n.adminReportPending,
      AdminReportState.accepted => l10n.adminReportAccepted,
      AdminReportState.rejected => l10n.adminReportRejected,
    };

class AdminReportError extends StatelessWidget {
  const AdminReportError({
    super.key,
    required this.failure,
    required this.onRetry,
  });
  final AdminModerationFailure failure;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(switch (failure) {
              AdminModerationFailure.notFound =>
                context.l10n.adminReportMissing,
              AdminModerationFailure.conflict =>
                context.l10n.adminReportConflict,
              _ => adminModerationMessage(context.l10n, failure),
            }, key: const ValueKey('admin-report-error')),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(context.l10n.adminRefresh),
          ),
        ],
      ),
    ),
  );
}
