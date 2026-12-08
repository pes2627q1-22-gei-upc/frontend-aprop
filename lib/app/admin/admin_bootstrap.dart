import '../../features/admin/data/http_admin_reports_repository.dart';
import '../../features/admin/repositories/admin_reports_repository.dart';
import '../../features/admin/data/admin_image_analyzer.dart';
import '../../features/admin/data/http_admin_image_scans_repository.dart';
import '../../features/admin/repositories/admin_image_analyzer.dart';
import '../../features/admin/repositories/admin_image_scans_repository.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/config/api_config.dart';
import '../../core/l10n/locale_controller.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/theme_mode_controller.dart';
import '../../features/admin/data/firebase_admin_auth_repository.dart';
import '../../features/admin/data/http_admin_access_repository.dart';
import '../../features/admin/data/http_admin_events_repository.dart';
import '../../features/admin/data/http_admin_users_repository.dart';
import '../../features/admin/presentation/screens/admin_status_screen.dart';
import '../../features/admin/repositories/admin_access_repository.dart';
import '../../features/admin/repositories/admin_auth_repository.dart';
import '../../features/admin/repositories/admin_events_repository.dart';
import '../../features/admin/repositories/admin_users_repository.dart';
import '../../firebase_options.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'admin_app.dart';

class AdminDependencies {
  AdminDependencies({
    required this.authRepository,
    required this.accessRepository,
    required this.localeController,
    required this.themeModeController,
    required this.close,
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
  final LocaleController localeController;
  final ThemeModeController themeModeController;
  final VoidCallback close;
}

Future<AdminDependencies> createAdminDependencies() async {
  if (!kIsWeb || !ApiConfig.isConfigured) {
    throw StateError('Admin requires web and a configured API.');
  }
  final uri = Uri.tryParse(ApiConfig.baseUrl);
  if (uri == null ||
      !uri.hasAuthority ||
      uri.userInfo.isNotEmpty ||
      (uri.scheme != 'https' && uri.scheme != 'http')) {
    throw StateError('Invalid API configuration.');
  }
  // Named Firebase app isolates the admin session from the mobile web preview.
  // TODO(DP-097): hosting domain, moderator account and backend #333 deployment
  // must be configured by the team before real acceptance testing.
  const name = 'aprop-admin';
  final app =
      Firebase.apps.where((app) => app.name == name).firstOrNull ??
      await Firebase.initializeApp(
        name: name,
        options: DefaultFirebaseOptions.currentPlatform,
      );
  final auth = FirebaseAuth.instanceFor(app: app);
  await auth.setPersistence(Persistence.SESSION);
  final authRepository = FirebaseAdminAuthRepository(auth: auth);
  final locale = LocaleController();
  final theme = ThemeModeController();
  final api = ApiClient(baseUrl: uri);
  try {
    await Future.wait([locale.load(), theme.load()]);
    return AdminDependencies(
      authRepository: authRepository,
      accessRepository: HttpAdminAccessRepository(
        apiClient: api,
        idToken: authRepository.currentIdToken,
      ),
      eventsRepository: HttpAdminEventsRepository(
        apiClient: api,
        idToken: authRepository.currentIdToken,
      ),
      reportsRepository: HttpAdminReportsRepository(
        apiClient: api,
        idToken: authRepository.currentIdToken,
      ),
      usersRepository: HttpAdminUsersRepository(
        apiClient: api,
        idToken: authRepository.currentIdToken,
      ),
      imageAnalyzer: createAdminImageAnalyzer(),
      imageScansRepository: HttpAdminImageScansRepository(
        apiClient: api,
        idToken: authRepository.currentIdToken,
      ),
      localeController: locale,
      themeModeController: theme,
      close: () {
        api.close();
        locale.dispose();
        theme.dispose();
      },
    );
  } catch (_) {
    api.close();
    locale.dispose();
    theme.dispose();
    rethrow;
  }
}

/// Paint before initializing Firebase, with a recoverable setup error rather
/// than leaving a blank page/spinner when configuration or startup fails.
class AdminBootstrap extends StatefulWidget {
  const AdminBootstrap({super.key, this.load = createAdminDependencies});

  final Future<AdminDependencies> Function() load;

  @override
  State<AdminBootstrap> createState() => _AdminBootstrapState();
}

class _AdminBootstrapState extends State<AdminBootstrap> {
  AdminDependencies? _dependencies;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final dependencies = await widget.load();
      if (!mounted) {
        dependencies.close();
        return;
      }
      setState(() => _dependencies = dependencies);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _dependencies?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_dependencies case final dependencies?) {
      return AdminApp(
        authRepository: dependencies.authRepository,
        accessRepository: dependencies.accessRepository,
        eventsRepository: dependencies.eventsRepository,
        usersRepository: dependencies.usersRepository,
        reportsRepository: dependencies.reportsRepository,
        imageAnalyzer: dependencies.imageAnalyzer,
        imageScansRepository: dependencies.imageScansRepository,
        localeController: dependencies.localeController,
        themeModeController: dependencies.themeModeController,
      );
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: LocaleController.defaultLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => AdminStatusScreen(
          title: _failed
              ? context.l10n.adminSetupErrorTitle
              : context.l10n.adminTitle,
          message: _failed
              ? context.l10n.adminSetupErrorBody
              : context.l10n.loading,
          isLoading: !_failed,
          onRetry: _failed ? _load : null,
        ),
      ),
    );
  }
}
