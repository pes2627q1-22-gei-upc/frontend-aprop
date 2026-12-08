import '../../repositories/admin_reports_repository.dart';
import '../../repositories/admin_image_analyzer.dart';
import '../../repositories/admin_image_scans_repository.dart';

import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../repositories/admin_access_repository.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_auth_repository.dart';
import '../../repositories/admin_events_repository.dart';
import '../../repositories/admin_users_repository.dart';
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
    this.eventsRepository,
    this.usersRepository,
    this.reportsRepository,
    this.imageAnalyzer,
    this.imageScansRepository,
  });

  final AdminAuthRepository authRepository;
  final AdminAccessRepository accessRepository;
  final AdminEventsRepository? eventsRepository;
  final AdminUsersRepository? usersRepository;
  final AdminReportsRepository? reportsRepository;
  final AdminImageAnalyzer? imageAnalyzer;
  final AdminImageScansRepository? imageScansRepository;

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
      final sessionVersion = _vm.sessionVersion;
      return switch (_vm.state) {
        AdminSessionState.signedOut => AdminLoginScreen(viewModel: _vm),
        AdminSessionState.authorized => AdminShellScreen(
          key: ValueKey((moderator!.id, sessionVersion)),
          moderator: moderator,
          eventsRepository: widget.eventsRepository,
          usersRepository: widget.usersRepository,
          reportsRepository: widget.reportsRepository,
          imageAnalyzer: widget.imageAnalyzer,
          imageScansRepository: widget.imageScansRepository,
          isSessionCurrent: () =>
              _vm.state == AdminSessionState.authorized &&
              _vm.sessionVersion == sessionVersion &&
              _vm.moderator?.id == moderator.id,
          onAccessRejected: (failure) => _vm.rejectAccess(
            expired: failure == AdminModerationFailure.sessionExpired,
          ),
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
