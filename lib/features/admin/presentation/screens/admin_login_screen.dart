import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/widgets/aprop_logo.dart';
import '../view_models/admin_session_view_model.dart';
import '../widgets/admin_failure_message.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key, required this.viewModel});

  final AdminSessionViewModel viewModel;

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    widget.viewModel.signIn(email: _email.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final vm = widget.viewModel;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const APropLogo(height: 72),
                    const SizedBox(height: 32),
                    Text(
                      l10n.adminTitle,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.adminLoginBody),
                    const SizedBox(height: 24),
                    TextField(
                      key: const ValueKey('admin-email'),
                      controller: _email,
                      enabled: !vm.isBusy,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      autocorrect: false,
                      onChanged: (_) => vm.clearLoginFailure(),
                      decoration: InputDecoration(labelText: l10n.authEmail),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      key: const ValueKey('admin-password'),
                      controller: _password,
                      enabled: !vm.isBusy,
                      obscureText: _obscure,
                      autocorrect: false,
                      enableSuggestions: false,
                      autofillHints: const [AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      onChanged: (_) => vm.clearLoginFailure(),
                      decoration: InputDecoration(
                        labelText: l10n.authPassword,
                        suffixIcon: IconButton(
                          tooltip: _obscure
                              ? l10n.authShowPassword
                              : l10n.authHidePassword,
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (vm.loginFailure case final failure?) ...[
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          adminFailureMessage(l10n, failure),
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    FilledButton(
                      key: const ValueKey('admin-sign-in'),
                      onPressed: vm.isBusy ? null : _submit,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      child: Text(l10n.authSignIn),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      key: const ValueKey('admin-google-sign-in'),
                      onPressed: vm.isBusy ? null : vm.signInWithGoogle,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      icon: Image.asset(
                        'assets/icons/google_g.png',
                        width: 20,
                        height: 20,
                        excludeFromSemantics: true,
                      ),
                      label: Text(l10n.authContinueWithGoogle),
                    ),
                    if (vm.isBusy) ...[
                      const SizedBox(height: 16),
                      LinearProgressIndicator(semanticsLabel: l10n.loading),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      l10n.adminRestrictedNote,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
