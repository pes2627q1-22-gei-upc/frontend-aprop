import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../../l10n/app_localizations.dart';
import '../../models/admin_event.dart';
import '../../models/admin_moderation_failure.dart';

String adminReviewLabel(AppLocalizations l10n, AdminReviewStatus status) =>
    switch (status) {
      AdminReviewStatus.pending => l10n.adminReviewPending,
      AdminReviewStatus.approved => l10n.adminReviewApproved,
      AdminReviewStatus.withdrawn => l10n.adminReviewWithdrawn,
    };

String adminStateLabel(AppLocalizations l10n, AdminEventState state) =>
    switch (state) {
      AdminEventState.active => l10n.adminStateActive,
      AdminEventState.cancelled => l10n.adminStateCancelled,
      AdminEventState.withdrawn => l10n.adminStateWithdrawn,
    };

String adminModerationMessage(
  AppLocalizations l10n,
  AdminModerationFailure failure,
) => switch (failure) {
  AdminModerationFailure.sessionExpired => l10n.adminSessionExpired,
  AdminModerationFailure.forbidden => l10n.adminForbiddenBody,
  AdminModerationFailure.ownEvent => l10n.adminOwnEvent,
  AdminModerationFailure.selfModeration => l10n.adminSelfModeration,
  AdminModerationFailure.protectedModerator => l10n.adminProtectedModerator,
  AdminModerationFailure.notFound => l10n.adminModerationNotFound,
  AdminModerationFailure.conflict => l10n.adminModerationConflict,
  AdminModerationFailure.invalidInput => l10n.adminModerationInvalid,
  AdminModerationFailure.unavailable => l10n.adminServiceUnavailable,
  AdminModerationFailure.alertsUnavailable => l10n.adminAlertsUnavailable,
  AdminModerationFailure.invalidResponse => l10n.adminInvalidResponse,
  AdminModerationFailure.network => l10n.adminModerationNetwork,
  AdminModerationFailure.unexpected => l10n.adminModerationError,
};

String adminDate(AppLocalizations l10n, DateTime date) =>
    DateFormat.yMMMd(l10n.localeName).add_Hm().format(date.toLocal());

class AdminEventBadges extends StatelessWidget {
  const AdminEventBadges({super.key, required this.event});
  final AdminEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Chip(label: Text(adminReviewLabel(l10n, event.reviewStatus))),
        if (event.state != AdminEventState.active)
          Chip(label: Text(adminStateLabel(l10n, event.state))),
        if (event.textWarning == true)
          Chip(
            avatar: const Icon(Icons.warning_amber),
            label: Text(l10n.adminTextAlert),
          ),
        if (event.imageWarning == true)
          Chip(
            avatar: const Icon(Icons.image_outlined),
            label: Text(l10n.adminImageAlert),
          ),
        if (!event.alertsKnown)
          Chip(label: Text(l10n.adminAlertsUnknown))
        else if (!event.hasAlerts)
          Chip(label: Text(l10n.adminNoAlerts)),
      ],
    );
  }
}

class AdminEventImage extends StatelessWidget {
  const AdminEventImage({super.key, required this.url, required this.height});
  final String url;
  final double height;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url);
    final valid =
        uri != null &&
        uri.hasAuthority &&
        ['https', 'http'].contains(uri.scheme) &&
        uri.userInfo.isEmpty;
    Widget placeholder() => SizedBox(
      height: height,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          semanticLabel: context.l10n.adminImageUnavailable,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: valid
          ? Image.network(
              url,
              height: height,
              fit: BoxFit.contain,
              semanticLabel: context.l10n.adminViewEvent,
              errorBuilder: (_, _, _) => placeholder(),
            )
          : placeholder(),
    );
  }
}
