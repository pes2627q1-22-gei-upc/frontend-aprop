import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';

/// Shared loading, access-denied and recoverable error presentation.
class AdminStatusScreen extends StatelessWidget {
  const AdminStatusScreen({
    super.key,
    required this.title,
    required this.message,
    this.isLoading = false,
    this.isForbidden = false,
    this.onRetry,
    this.onSignOut,
  });

  final String title;
  final String message;
  final bool isLoading;
  final bool isForbidden;
  final VoidCallback? onRetry;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isLoading)
                  Center(
                    child: CircularProgressIndicator(semanticsLabel: title),
                  )
                else
                  Icon(
                    isForbidden ? Icons.lock_outline : Icons.info_outline,
                    size: 48,
                  ),
                const SizedBox(height: 24),
                Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 12),
                Text(message),
                if (onRetry != null) ...[
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: onRetry,
                    child: Text(context.l10n.retry),
                  ),
                ],
                if (onSignOut != null) ...[
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: onSignOut,
                    child: Text(context.l10n.authSignOutLink),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
