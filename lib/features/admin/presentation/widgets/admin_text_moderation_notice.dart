import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/admin_event.dart';
import 'admin_event_presentation.dart';

/// Presents server evidence as plain text; classification belongs to backend.
class AdminTextModerationNotice extends StatelessWidget {
  const AdminTextModerationNotice({
    super.key,
    required this.event,
    this.showUnflagged = false,
  });
  final AdminEvent event;
  final bool showUnflagged;

  @override
  Widget build(BuildContext context) {
    if (!showUnflagged && event.textWarning != true) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final warning = event.textWarning == true;
    final current = event.hasCurrentTextAnalysis;
    final reason = event.textWarningReason?.trim();
    // TODO(DP-105): no approved admin mockup. Shared notice on list/detail;
    // never expose retained evidence as current when text-checked-at is null.
    return Container(
      key: ValueKey('admin-text-review-${event.id}'),
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                warning ? Icons.warning_amber : Icons.fact_check_outlined,
                color: warning
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.adminTextReviewTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (!current) ...[
            Text(
              event.textWarning == null
                  ? l10n.adminTextCheckUnknown
                  : warning
                  ? l10n.adminTextWarningStale
                  : l10n.adminTextCheckPending,
            ),
          ] else ...[
            if (warning) ...[
              Text(
                l10n.adminTextReasonTitle,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              SelectableText(
                reason == null || reason.isEmpty
                    ? l10n.adminTextReasonMissing
                    : reason,
              ),
            ] else
              Text(l10n.adminTextNoAlert),
            if (event.textRiskScore case final score?) ...[
              const SizedBox(height: 8),
              Text(
                l10n.adminTextRiskScore(
                  (NumberFormat.decimalPattern(
                    l10n.localeName,
                  )..maximumFractionDigits = 2).format(score),
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              l10n.adminTextCheckedAt(adminDate(l10n, event.textCheckedAt!)),
            ),
          ],
          if (warning) ...[
            const SizedBox(height: 8),
            Text(l10n.adminTextReviewHint, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
