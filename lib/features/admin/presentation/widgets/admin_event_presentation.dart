import 'dart:ui' show ImageFilter;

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
  AdminModerationFailure.ownReport => l10n.adminReportOwn,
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
        else if (!event.hasAlerts && event.imageScanned == true)
          Chip(label: Text(l10n.adminNoAlerts)),
        if (event.imageScanned != true)
          Chip(label: Text(l10n.adminImageNotScanned)),
      ],
    );
  }
}

/// Conceal by default until the current image has a confirmed, non-warning scan.
class AdminEventImage extends StatefulWidget {
  const AdminEventImage({
    super.key,
    required this.url,
    required this.height,
    this.concealed = true,
    this.version,
  });
  final String url;
  final double height;
  final bool concealed;
  final Object? version;
  @override
  State<AdminEventImage> createState() => _AdminEventImageState();
}

class _AdminEventImageState extends State<AdminEventImage> {
  bool _revealed = false;
  @override
  void didUpdateWidget(covariant AdminEventImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url ||
        oldWidget.concealed != widget.concealed ||
        oldWidget.version != widget.version) {
      _revealed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(widget.url);
    final valid =
        uri != null &&
        uri.hasAuthority &&
        ['https', 'http'].contains(uri.scheme) &&
        uri.userInfo.isEmpty;
    final hidden = widget.concealed && !_revealed;
    Widget placeholder() => SizedBox(
      height: widget.height,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          semanticLabel: context.l10n.adminImageUnavailable,
        ),
      ),
    );
    if (!valid) return placeholder();
    final image = ExcludeSemantics(
      child: Image.network(
        widget.url,
        height: widget.height,
        width: double.infinity,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => placeholder(),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: widget.height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (hidden)
                  ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                    child: image,
                  )
                else
                  image,
                if (hidden)
                  ColoredBox(
                    color: Theme.of(context).colorScheme.surface
                        .withValues(alpha: 0.6),
                    child: Center(
                      child: Icon(
                        Icons.visibility_off_outlined,
                        semanticLabel: context.l10n.adminImageHidden,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (widget.concealed)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _revealed = !_revealed),
              icon: Icon(
                _revealed
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              label: Text(
                _revealed
                    ? context.l10n.adminHideImage
                    : context.l10n.adminRevealImage,
              ),
            ),
          ),
      ],
    );
  }
}
