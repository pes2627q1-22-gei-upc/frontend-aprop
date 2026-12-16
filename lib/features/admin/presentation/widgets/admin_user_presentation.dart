import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/admin_user.dart';
import '../../models/admin_moderation_failure.dart';
import 'admin_event_presentation.dart';

class AdminUserBadges extends StatelessWidget {
  const AdminUserBadges({super.key, required this.user});
  final AdminUser user;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      Chip(
        avatar: Icon(
          user.state == AdminAccountState.active
              ? Icons.check_circle_outline
              : Icons.block,
        ),
        label: Text(
          user.state == AdminAccountState.active
              ? context.l10n.adminAccountActive
              : context.l10n.adminAccountDeactivated,
        ),
      ),
      if (user.isAdmin)
        Chip(
          avatar: const Icon(Icons.admin_panel_settings_outlined),
          label: Text(context.l10n.adminModerator),
        ),
    ],
  );
}

class AdminUserError extends StatelessWidget {
  const AdminUserError({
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
          Text(switch (failure) {
            AdminModerationFailure.notFound => context.l10n.adminUserNotFound,
            AdminModerationFailure.conflict => context.l10n.adminUserConflict,
            AdminModerationFailure.invalidInput =>
              context.l10n.adminUserInvalid,
            _ => adminModerationMessage(context.l10n, failure),
          }, key: const ValueKey('admin-user-error')),
          TextButton(
            onPressed: onRetry,
            child: Text(context.l10n.adminRefresh),
          ),
        ],
      ),
    ),
  );
}
