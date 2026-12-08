import '../../features/admin/repositories/admin_reports_repository.dart';
import '../../features/admin/repositories/admin_image_analyzer.dart';
import '../../features/admin/repositories/admin_image_scans_repository.dart';

import 'package:flutter/material.dart';

import '../../core/l10n/locale_controller.dart';
import '../../core/theme/theme_mode_controller.dart';
import '../../features/admin/presentation/screens/admin_session_screen.dart';
import '../../features/admin/repositories/admin_access_repository.dart';
import '../../features/admin/repositories/admin_auth_repository.dart';
import '../../features/admin/repositories/admin_events_repository.dart';
import '../../features/admin/repositories/admin_users_repository.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Separate composition root for the web admin. Mobile routes are not imported.
class AdminApp extends StatelessWidget {
  const AdminApp({
    super.key,
    required this.authRepository,
    required this.accessRepository,
    required this.localeController,
    required this.themeModeController,
    this.eventsRepository,
    this.usersRepository,
    this.reportsRepository,
    this.imageAnalyzer,
    this.imageScansRepository,
  });

  final AdminAuthRepository authRepository;
  final AdminAccessRepository accessRepository;
  final LocaleController localeController;
  final ThemeModeController themeModeController;
  final AdminEventsRepository? eventsRepository;
  final AdminUsersRepository? usersRepository;
  final AdminReportsRepository? reportsRepository;
  final AdminImageAnalyzer? imageAnalyzer;
  final AdminImageScansRepository? imageScansRepository;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([localeController, themeModeController]),
    builder: (context, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.l10n.adminTitle,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeModeController.mode,
      locale: localeController.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: AdminSessionScreen(
        key: ValueKey((
          authRepository,
          accessRepository,
          eventsRepository,
          usersRepository,
          reportsRepository,
          imageAnalyzer,
          imageScansRepository,
        )),
        authRepository: authRepository,
        accessRepository: accessRepository,
        eventsRepository: eventsRepository,
        usersRepository: usersRepository,
        reportsRepository: reportsRepository,
        imageAnalyzer: imageAnalyzer,
        imageScansRepository: imageScansRepository,
      ),
    ),
  );
}
