import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../repositories/admin_access_repository.dart';
import '../../repositories/admin_auth_repository.dart';
import '../view_models/admin_session_view_model.dart';
import '../widgets/admin_failure_message.dart';
import 'admin_login_screen.dart';
import 'admin_shell_screen.dart';
import 'admin_status_screen.dart';

class AdminSessionScreen extends StatefulWidget {
  const AdminSessionScreen({
    super.key,
    required this.authRepository,
    required this.accessRepository,
  });

  final AdminAuthRepository authRepository;
  final AdminAccessRepository accessRepository;

  @override
  State<AdminSessionScreen> createState() => _AdminSessionScreenState();
}

class _AdminSessionScreenState extends State<AdminSessionScreen>
    with WidgetsBindingObserver {
  late final AdminSessionViewModel _vm;
  AdminSection _section = AdminSection.alerts;
  String? _sectionOwner;

  @override
  void initState() {
    super.initState();
    _vm = AdminSessionViewModel(
      authRepository: widget.authRepository,
      accessRepository: widget.accessRepository,
    )..start();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _vm.resume();
    } else {
      _vm.suspend();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final l10n = context.l10n;
      final moderator = _vm.moderator;
      return switch (_vm.state) {
        AdminSessionState.signedOut => AdminLoginScreen(viewModel: _vm),
        AdminSessionState.authorized => AdminShellScreen(
          key: ValueKey(moderator!.id),
          moderator: moderator,
          initialSection: _sectionOwner == moderator.id
              ? _section
              : AdminSection.alerts,
          onSectionChanged: (section) {
            _sectionOwner = moderator.id;
            _section = section;
          },
          onSignOut: _vm.isBusy ? null : _vm.signOut,
        ),
        AdminSessionState.checking => AdminStatusScreen(
          title: l10n.adminCheckingTitle,
          message: l10n.adminCheckingBody,
          isLoading: true,
          onSignOut: _vm.isBusy ? null : _vm.signOut,
        ),
        AdminSessionState.forbidden => AdminStatusScreen(
          title: l10n.adminForbiddenTitle,
          message: l10n.adminForbiddenBody,
          isForbidden: true,
          onRetry: _vm.isBusy ? null : _vm.verifyAccess,
          onSignOut: _vm.isBusy ? null : _vm.signOut,
        ),
        AdminSessionState.expired ||
        AdminSessionState.error => AdminStatusScreen(
          title: l10n.adminAccessErrorTitle,
          message: adminFailureMessage(l10n, _vm.failure!),
          onRetry: _vm.isBusy ? null : _vm.verifyAccess,
          onSignOut: _vm.isBusy ? null : _vm.signOut,
        ),
      };
    },
  );
}
