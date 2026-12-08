import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app/aprop_app.dart';
import 'core/config/api_config.dart';
import 'core/l10n/locale_controller.dart';
import 'core/theme/theme_mode_controller.dart';
import 'core/network/api_client.dart';
import 'features/activities/data/geolocator_user_location_repository.dart';
import 'features/activities/data/http_activity_map_repository.dart';
import 'features/activities/data/http_activity_repository.dart';
import 'features/activities/data/http_discovery_repository.dart';
import 'features/activities/data/http_enrollment_repository.dart';
import 'features/activity_chat/data/http_activity_chat_repository.dart';
import 'features/agenda/data/google_sign_in_calendar_authorizer.dart';
import 'features/agenda/data/http_google_calendar_export_repository.dart';
import 'features/assistant/data/http_assistant_repository.dart';
import 'features/attendance/data/http_attendance_repository.dart';
import 'features/auth/data/demo_auth_repository.dart';
import 'features/auth/data/demo_user_sync_repository.dart';
import 'features/auth/data/firebase_auth_repository.dart';
import 'features/auth/data/http_user_sync_repository.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/auth/repositories/auth_session_access.dart';
import 'features/auth/repositories/user_sync_repository.dart';
import 'features/interest_test/data/http_interest_test_repository.dart';
import 'features/interest_test/data/shared_preferences_interest_test_onboarding_memory.dart';
import 'features/notifications/data/http_notification_repository.dart';
import 'features/profile/data/http_friends_repository.dart';
import 'features/profile/data/http_friendship_repository.dart';
import 'features/profile/data/http_profile_repository.dart';
import 'features/profile/data/http_profile_settings_repository.dart';
import 'features/profile/data/http_public_profile_repository.dart';
import 'features/profile/data/http_user_search_repository.dart';
import 'features/profile/data/http_xp_history_repository.dart';
import 'features/push/data/firebase_push_messaging.dart';
import 'features/push/data/http_push_device_repository.dart';
import 'features/ratings/data/http_rating_repository.dart';
import 'firebase_options.dart';
import 'features/reports/data/http_report_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(await createConfiguredApp());
}

/// Construeix l'[APropApp] injectant els repositoris HTTP connectats a Render
/// quan [ApiConfig.isConfigured] és cert, o els de demostració altrament.
Future<APropApp> createConfiguredApp() async {
  final authRepository = await _createAuthRepository();
  // La ubicació no depèn del backend: també funciona amb les demostracions.
  const userLocationRepository = GeolocatorUserLocationRepository();
  final localeController = LocaleController();
  await localeController.load();
  final themeModeController = ThemeModeController();
  await themeModeController.load();
  // Existing installs have no stored language: don't ask a signed-in user.
  if (Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null) {
    localeController.skipInitialSelection();
  }

  if (!ApiConfig.isConfigured) {
    return APropApp(
      authRepository: authRepository,
      userLocationRepository: userLocationRepository,
      localeController: localeController,
      themeModeController: themeModeController,
    );
  }

  final apiClient = ApiClient(
    baseUrl: Uri.parse(ApiConfig.baseUrl),
    idToken: authRepository.currentIdToken,
    language: () => localeController.locale.languageCode,
    sessionScope: authRepository is AuthSessionAccess
        ? () => (authRepository as AuthSessionAccess).sessionScope
        : null,
    onAccountDeactivated: authRepository is AuthSessionAccess
        ? (scope) => (authRepository as AuthSessionAccess)
              .reportAccountDeactivated(scope)
        : null,
  );

  final activityRepository = HttpActivityRepository(apiClient: apiClient);
  final friendshipRepository = HttpFriendshipRepository(apiClient: apiClient);

  return APropApp(
    authRepository: authRepository,
    localeController: localeController,
    themeModeController: themeModeController,
    activityRepository: activityRepository,
    activityCategoryRepository: activityRepository,
    activityMapRepository: HttpActivityMapRepository(apiClient: apiClient),
    enrollmentRepository: HttpEnrollmentRepository(apiClient: apiClient),
    discoveryRepository: HttpDiscoveryRepository(apiClient: apiClient),
    assistantRepository: HttpAssistantRepository(apiClient: apiClient),
    friendshipRepository: friendshipRepository,
    notificationRepository: HttpNotificationRepository(
      friendshipRepository: friendshipRepository,
      apiClient: apiClient,
      activityRepository: activityRepository,
    ),
    profileRepository: HttpProfileRepository(apiClient: apiClient),
    reportRepository: HttpReportRepository(apiClient: apiClient),
    xpHistoryRepository: HttpXpHistoryRepository(apiClient: apiClient),
    publicProfileRepository: HttpPublicProfileRepository(apiClient: apiClient),
    userSearchRepository: HttpUserSearchRepository(apiClient: apiClient),
    friendsRepository: HttpFriendsRepository(apiClient: apiClient),
    // TODO(DP-072): push (#265) només a Android, on Firebase està configurat.
    pushMessaging: !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? FirebasePushMessaging()
        : null,
    pushDeviceRepository: HttpPushDeviceRepository(apiClient: apiClient),
    attendanceRepository: HttpAttendanceRepository(apiClient: apiClient),
    profileSettingsRepository: HttpProfileSettingsRepository(
      apiClient: apiClient,
    ),
    interestTestRepository: HttpInterestTestRepository(apiClient: apiClient),
    interestTestOnboardingMemory:
        const SharedPreferencesInterestTestOnboardingMemory(),
    userLocationRepository: userLocationRepository,
    ratingRepository: HttpRatingRepository(apiClient: apiClient),
    activityChatRepository: HttpActivityChatRepository(apiClient: apiClient),
    googleCalendarExportRepository: HttpGoogleCalendarExportRepository(
      apiClient: apiClient,
      authorizer: GoogleSignInCalendarAuthorizer(),
    ),
  );
}

/// Firebase està configurat per a Android i per a la web (que només fem servir
/// per desenvolupar). A iOS es continuen fent servir els comptes de
/// demostració.
// TODO(DP-026): configurar iOS quan hi hagi qui ho pugui provar.
Future<AuthRepository> _createAuthRepository() async {
  if (!kIsWeb && defaultTargetPlatform != TargetPlatform.android) {
    return DemoAuthRepository();
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final auth = FirebaseAuth.instance;

  final UserSyncRepository userSync = ApiConfig.isConfigured
      ? HttpUserSyncRepository(
          baseUrl: Uri.parse(ApiConfig.baseUrl),
          idToken: () async => auth.currentUser?.getIdToken(),
        )
      : DemoUserSyncRepository(
          currentUid: () => auth.currentUser?.uid,
          currentEmail: () => auth.currentUser?.email,
        );

  return FirebaseAuthRepository(auth: auth, userSync: userSync);
}
