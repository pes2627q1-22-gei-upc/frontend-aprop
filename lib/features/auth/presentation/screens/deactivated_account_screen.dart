import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';

/// A session boundary, not a dismissible dialog over private content.
class DeactivatedAccountScreen extends StatelessWidget {
  const DeactivatedAccountScreen({
    super.key,
    required this.isClosing,
    required this.signOutFailed,
    required this.onRetry,
    required this.onContinue,
  });
  final bool isClosing;
  final bool signOutFailed;
  final VoidCallback onRetry;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      key: const ValueKey('deactivated-account-screen'),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.block,
                    size: 48,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.authAccountDeactivatedTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.authAccountDeactivatedBody,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  if (isClosing) ...[
                    const Center(child: CircularProgressIndicator()),
                    const SizedBox(height: 16),
                    Text(l10n.authClosingSession, textAlign: TextAlign.center),
                  ] else if (signOutFailed) ...[
                    Text(
                      l10n.authDeactivatedSignOutFailed,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: onRetry,
                      child: Text(l10n.authRetrySignOut),
                    ),
                  ] else
                    FilledButton(
                      key: const ValueKey('deactivated-return-login'),
                      onPressed: onContinue,
                      child: Text(l10n.authReturnToLogin),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
