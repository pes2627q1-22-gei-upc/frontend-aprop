import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/locale_controller.dart';
import '../../core/widgets/aprop_logo.dart';
import '../../features/activities/data/demo_location_repository.dart';
import '../../features/activities/data/gallery_activity_cover_source.dart';
import '../../features/activities/models/activity.dart';
import '../../features/activities/models/activity_start.dart';
import '../../features/activities/presentation/screens/activities_screen.dart';
import '../../features/activities/presentation/screens/activity_search_screen.dart';
import '../../features/activities/presentation/screens/create_activity_screen.dart';
import '../../features/activities/presentation/screens/discover_screen.dart';
import '../../features/activities/presentation/view_models/activities_map_view_model.dart';
import '../../features/activities/presentation/view_models/activities_view_model.dart';
import '../../features/activities/presentation/view_models/enrollment_view_model.dart';
import '../../features/activities/presentation/view_models/user_location_view_model.dart';
import '../../features/activities/presentation/widgets/enrollment_action.dart';
import '../../features/activities/repositories/activity_category_repository.dart';
import '../../features/activities/repositories/activity_cover_source.dart';
import '../../features/activities/repositories/activity_details_repository.dart';
import '../../features/activities/repositories/activity_map_repository.dart';
import '../../features/activities/repositories/activity_repository.dart';
import '../../features/activities/repositories/discovery_repository.dart';
import '../../features/activities/repositories/enrollment_repository.dart';
import '../../features/activities/repositories/user_location_repository.dart';
import '../../features/activity_chat/data/demo_activity_chat_repository.dart';
import '../../features/activity_chat/presentation/screens/activity_chat_screen.dart';
import '../../features/activity_chat/repositories/activity_chat_repository.dart';
import '../../features/agenda/data/shared_preferences_planned_day_repository.dart';
import '../../features/agenda/presentation/screens/agenda_screen.dart';
import '../../features/agenda/repositories/planned_day_repository.dart';
import '../../core/calendar_export/google_calendar_export.dart';
import '../../core/calendar_export/google_calendar_export_repository.dart';
import '../../core/calendar_export/google_calendar_export_view_model.dart';
import '../../core/calendar_export/shared_preferences_google_calendar_link_storage.dart';
import '../../features/assistant/data/device_speech_recognizer.dart';
import '../../features/assistant/models/assistant_message.dart';
import '../../features/assistant/presentation/screens/assistant_screen.dart';
import '../../features/assistant/presentation/view_models/assistant_view_model.dart';
import '../../features/assistant/repositories/assistant_repository.dart';
import '../../features/attendance/data/demo_attendance_repository.dart';
import '../../features/attendance/presentation/view_models/attendance_view_model.dart';
import '../../features/attendance/repositories/attendance_repository.dart';
import '../../features/auth/models/app_user.dart';
import '../../features/interest_test/presentation/screens/interest_test_screen.dart';
import '../../features/interest_test/repositories/interest_test_repository.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/notifications/repositories/notification_repository.dart';
import '../../features/profile/data/gallery_profile_image_picker.dart';
import '../../features/profile/presentation/screens/blocked_users_screen.dart';
import '../../features/profile/presentation/screens/friends_list_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/xp_history_screen.dart';
import '../../features/profile/presentation/screens/profile_settings_screen.dart';
import '../../features/profile/presentation/screens/public_profile_screen.dart';
import '../../features/profile/presentation/view_models/profile_view_model.dart';
import '../../features/profile/repositories/friends_repository.dart';
import '../../features/profile/repositories/friendship_repository.dart';
import '../../features/profile/repositories/profile_repository.dart';
import '../../features/profile/repositories/profile_settings_repository.dart';
import '../../features/profile/repositories/public_profile_repository.dart';
import '../../features/profile/repositories/user_search_repository.dart';
import '../../features/profile/repositories/xp_history_repository.dart';
import '../../features/push/models/push_message.dart';
import '../../features/push/presentation/view_models/push_view_model.dart';
import '../../features/push/repositories/push_repository.dart';
import '../../features/ratings/presentation/view_models/rating_view_model.dart';
import '../../features/ratings/presentation/widgets/activity_rating.dart';
import '../../features/ratings/repositories/rating_repository.dart';
import 'activity_details_route.dart';
import '../../features/reports/models/report_target.dart';
import '../../features/reports/presentation/screens/report_screen.dart';
import '../../features/reports/repositories/report_repository.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.user,
    required this.onSignOut,
    this.onDeleteAccount,
    required this.activityRepository,
    this.activityClock = DateTime.now,
    required this.enrollmentRepository,
    required this.assistantRepository,
    required this.ratingRepository,
    required this.notificationRepository,
    required this.discoveryRepository,
    this.activityMapRepository,
    required this.profileRepository,
    required this.profileSettingsRepository,
    this.publicProfileRepository,
    this.friendshipRepository,
    this.userSearchRepository,
    this.friendsRepository,
    this.xpHistoryRepository,
    this.attendanceRepository,
    this.pushMessaging,
    this.pushDeviceRepository,
    this.interestTestRepository,
    this.activityCategoryRepository,
    this.userLocationRepository,
    this.activityChatRepository,
    this.googleCalendarExportRepository,
    this.googleCalendarLinkStorage,
    this.plannedDayRepository,
    this.reportRepository,
    this.now,
  });

  final AppUser user;
  final PlannedDayRepository? plannedDayRepository;
  final ReportRepository? reportRepository;

  /// Xat de les activitats. Si no hi és, se'n fa servir un de demostració.
  final ActivityChatRepository? activityChatRepository;

  /// Exportació unidireccional i sincronització automàtica amb Google
  /// Calendar (#201, #375).
  final GoogleCalendarExportRepository? googleCalendarExportRepository;

  /// Emmagatzematge local per compte de l'estat vinculat de Google Calendar
  /// (#375).
  final GoogleCalendarLinkStorage? googleCalendarLinkStorage;

  /// On és la persona, per al mapa. Sense, el mapa no la mostra.
  final UserLocationRepository? userLocationRepository;
  final Future<void> Function() onSignOut;

  /// Esborra el compte i tanca la sessió (#10).
  final Future<void> Function()? onDeleteAccount;
  final ActivityRepository activityRepository;
  final DateTime Function() activityClock;
  final EnrollmentRepository enrollmentRepository;
  final AssistantRepository assistantRepository;
  final RatingRepository ratingRepository;
  final NotificationRepository notificationRepository;
  final DiscoveryRepository discoveryRepository;
  final ProfileRepository profileRepository;
  final ProfileSettingsRepository profileSettingsRepository;

  /// Perfils d'altres persones. Si no hi és, «Veure perfil» queda desactivat.
  final PublicProfileRepository? publicProfileRepository;
  final FriendshipRepository? friendshipRepository;
  final UserSearchRepository? userSearchRepository;

  /// Llistes d'amics (#54). Si no hi és, el comptador «Amics» és només un
  /// número.
  final FriendsRepository? friendsRepository;
  final XpHistoryRepository? xpHistoryRepository;

  /// Respostes a «Com va anar?» (#64). Si no hi és, es fa servir una
  /// memòria de demostració.
  final AttendanceRepository? attendanceRepository;

  /// Notificacions push (#265). Sense totes dues, l'app no en rep.
  final PushMessaging? pushMessaging;
  final PushDeviceRepository? pushDeviceRepository;

  /// Si no hi és, «Tornar a fer el test d’interessos» queda pendent.
  final InterestTestRepository? interestTestRepository;

  /// Categories per crear activitats. Si no hi és, el formulari fa servir la
  /// llista provisional.
  final ActivityCategoryRepository? activityCategoryRepository;

  /// Si hi és, el mapa (pestanya Mapa) carrega per zona des d'aquí. Si no, mostra les
  /// activitats de la llista.
  final ActivityMapRepository? activityMapRepository;

  /// Clock for the Agenda and for when an activity can be rated; tests inject it.
  final DateTime Function()? now;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  // One instance for Agenda and Configuració so the two entries block each other.
  late final GoogleCalendarExportViewModel? _googleCalendarExport =
      switch (widget.googleCalendarExportRepository) {
        final repository? => GoogleCalendarExportViewModel(
          repository: repository,
          userId: _enrollmentUserId,
          linkStorage:
              widget.googleCalendarLinkStorage ??
              const SharedPreferencesGoogleCalendarLinkStorage(),
        ),
        null => null,
      };
  int _selectedIndex = 0;
  bool _isAssistantOpen = false;

  /// Identificador de les inscripcions: el backend les desa amb l'UUID de
  /// l'usuari, no amb l'UID de Firebase. Apuntar-se i l'Agenda han de fer
  /// servir el mateix, perquè comparteixen les inscripcions.
  String get _enrollmentUserId => widget.user.serverId ?? widget.user.id;

  /// Backend user UUID required to compute deterministic Google Calendar event
  /// IDs matching `POST /users/me/agenda/export-google`. Returns null when the
  /// backend UUID is unknown so auto-sync is skipped instead of hashing a
  /// Firebase UID.
  String? get _calendarSyncUserId {
    final serverId = widget.user.serverId?.trim();
    if (serverId == null || serverId.isEmpty) return null;
    return serverId;
  }

  /// Quant ha de pujar el botó de l'assistent perquè no el tapi la targeta
  /// del mapa.

  /// Avisa que una activitat ha canviat (s'ha editat), perquè les pantalles
  /// que en guarden una còpia, com l'Agenda, la tornin a carregar.
  final _activitiesChanged = ValueNotifier<int>(0);
  final Set<String> _observedWithdrawals = {};

  void _onWithdrawalChanged() {
    final added = _enrollmentViewModel.withdrawnActivityIds.difference(
      _observedWithdrawals,
    );
    if (added.isEmpty) return;
    _observedWithdrawals.addAll(added);
    _activitiesChanged.value++;
    _activitiesMapViewModel?.refresh();
  }

  final _sectionNavigatorKeys = List.generate(
    5,
    (_) => GlobalKey<NavigatorState>(),
  );
  late final List<ValueNotifier<bool>> _tabActivated = List.generate(
    5,
    (index) => ValueNotifier<bool>(index == _homeTab),
  );
  late final ActivityRepository _activityRepository;

  /// Galeria per pujar portades (#321), només si hi ha servidor on desar-les.
  late final ActivityCoverSource? _coverSource;
  late final ActivitiesViewModel _activitiesViewModel;
  ActivitiesMapViewModel? _activitiesMapViewModel;
  UserLocationViewModel? _userLocationViewModel;
  late final EnrollmentViewModel _enrollmentViewModel;
  late final RatingViewModel _ratingViewModel;
  late final AttendanceViewModel _attendanceViewModel;
  PushViewModel? _pushViewModel;

  /// Avisa Avisos que torni a llegir la safata (ha arribat un push).
  final _noticesChanged = ValueNotifier<int>(0);
  late final AssistantViewModel _assistantViewModel;
  late final ProfileViewModel _profileViewModel;

  /// Pestanyes de la barra inferior. Inici mostra les recomanacions
  /// (Descobreix) i el mapa, amb la llista, té la seva pestanya (#273).
  static const _homeTab = 0;
  static const _mapTab = 2;
  static const _profileTab = 4;
  static const _agendaTab = 1;
  static const _noticesTab = 3;

  /// Back from the background, the visible tab is read again (Issue #396).
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () => _refreshTab(_selectedIndex),
  );

  /// Reads again what a tab shows, so changes made elsewhere (on the server,
  /// another device or another tab) appear without restarting (Issue #396).
  /// Each tab keeps what it shows while it reloads.
  void _refreshTab(int index) {
    if (!mounted || !_tabActivated[index].value) return;
    switch (index) {
      case _agendaTab:
        _activitiesChanged.value++;
      case _noticesTab:
        _noticesChanged.value++;
      case _profileTab:
        _profileViewModel.load();
      case _mapTab:
        _activitiesMapViewModel?.refresh();
    }
  }

  static String _title(BuildContext context, int index) => [
    context.l10n.appTitle,
    context.l10n.navAgenda,
    context.l10n.navMap,
    context.l10n.navNotifications,
    context.l10n.navProfile,
  ][index];

  @override
  void initState() {
    //flutter llama porque es la pantalla inicial de la app. Se crea el ViewModel y se carga la lista de actividades.
    super.initState();
    // Created now so it listens from the start.
    _lifecycle;

    _activityRepository = widget.activityRepository;
    _coverSource = _activityRepository.canUploadCover
        ? GalleryActivityCoverSource()
        : null;
    _activitiesViewModel = ActivitiesViewModel(repository: _activityRepository);
    if (widget.activityMapRepository case final mapRepository?) {
      _activitiesMapViewModel = ActivitiesMapViewModel(
        repository: mapRepository,
      );
    }
    if (widget.userLocationRepository case final locationRepository?) {
      _userLocationViewModel = UserLocationViewModel(
        repository: locationRepository,
      );
    }
    _enrollmentViewModel = EnrollmentViewModel(
      userId: _enrollmentUserId,
      repository: widget.enrollmentRepository,
      onEnrolled: _onActivityEnrolled,
      onUnenrolled: _onActivityUnenrolled,
    );
    _ratingViewModel = RatingViewModel(
      userId: _enrollmentUserId,
      repository: widget.ratingRepository,
    );
    _attendanceViewModel = AttendanceViewModel(
      userId: _enrollmentUserId,
      repository: widget.attendanceRepository ?? DemoAttendanceRepository(),
      canAnswer: (id) => !_enrollmentViewModel.isWithdrawn(id),
    );
    _assistantViewModel = AssistantViewModel(
      repository: widget.assistantRepository,
      speechRecognizer: DeviceSpeechRecognizer(),
    );
    _profileViewModel = ProfileViewModel(
      user: widget.user,
      repository: widget.profileRepository,
      friendshipRepository: widget.friendshipRepository,
      imagePicker: widget.profileRepository.capabilities.uploadAvatar
          ? GalleryProfileImagePicker()
          : null,
    );
    _enrollmentViewModel.addListener(_onWithdrawalChanged);
    _profileViewModel.checkInterruptedAvatarSelection();
    // Després del primer frame: els pushes poden obrir pantalles i avisos.
    WidgetsBinding.instance.addPostFrameCallback((_) => _startPush());
    _googleCalendarExport?.loadLinkState();
    _enrollmentViewModel.load();
  }

  Future<void> _onActivityEnrolled(String activityId) async {
    final exporter = _googleCalendarExport;
    final syncUserId = _calendarSyncUserId;
    if (exporter == null || !exporter.isAutoSyncEnabled || syncUserId == null) {
      return;
    }
    Activity? activity;
    if (widget.enrollmentRepository case final EnrolledActivitiesCache cache) {
      activity = cache.cachedEnrolledActivity(_enrollmentUserId, activityId);
    }
    activity ??= await _activityRepository.getActivityById(activityId);
    if (!mounted || activity == null) return;
    await exporter.syncEnrolledEvent(
      _toCalendarEventData(activity, userId: syncUserId),
    );
  }

  Future<void> _onActivityUnenrolled(String activityId) async {
    if (!mounted) return;
    final exporter = _googleCalendarExport;
    final syncUserId = _calendarSyncUserId;
    if (exporter == null || !exporter.isAutoSyncEnabled || syncUserId == null) {
      return;
    }
    await exporter.syncUnenrolledEvent(
      userId: syncUserId,
      activityId: activityId,
    );
  }

  GoogleCalendarEventData _toCalendarEventData(
    Activity activity, {
    required String userId,
  }) {
    final locationParts = <String>[
      if (activity.directions != null && activity.directions!.trim().isNotEmpty)
        activity.directions!.trim(),
      if (activity.municipality.trim().isNotEmpty) activity.municipality.trim(),
    ];
    return GoogleCalendarEventData(
      userId: userId,
      activityId: activity.id,
      title: activity.title,
      startsAt: activity.startsAt,
      endsAt: activity.endsAt,
      description: activity.description,
      location: locationParts.isEmpty ? null : locationParts.join(', '),
    );
  }

  LocaleController? _localeController;
  String? _languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = LocaleScope.maybeOf(context);
    if (controller == _localeController) return;
    _localeController?.removeListener(_onLocaleChanged);
    _localeController = controller?..addListener(_onLocaleChanged);
    _languageCode = controller?.locale.languageCode;
  }

  /// Event texts come translated from the backend, so a new language means
  /// asking for them again.
  void _onLocaleChanged() {
    final code = _localeController?.locale.languageCode;
    if (code == _languageCode) return;
    _languageCode = code;
    if (_tabActivated[_mapTab].value) _activitiesViewModel.load();
    _activitiesMapViewModel?.refresh();
    _activitiesChanged.value++; // Agenda
    _assistantViewModel.onLanguageChanged();
    // Discover builds its own view model; a new key makes it load again.
    setState(() => _discoverGeneration++);
  }

  int _discoverGeneration = 0;

  @override
  void dispose() {
    _localeController?.removeListener(_onLocaleChanged);
    for (final active in _tabActivated) {
      active.dispose();
    }
    _activitiesChanged.dispose();
    _activitiesViewModel.dispose();
    _activitiesMapViewModel?.dispose();
    _userLocationViewModel?.dispose();
    _enrollmentViewModel.dispose();
    _ratingViewModel.dispose();
    _attendanceViewModel.dispose();
    _pushViewModel?.dispose();
    _noticesChanged.dispose();
    _assistantViewModel.dispose();
    _profileViewModel.dispose();
    _googleCalendarExport?.dispose();
    _lifecycle.dispose();
    super.dispose();
  }

  void _selectDestination(int index) {
    if (index == _selectedIndex) {
      // Tocar la pestanya on ja s'és torna a la seva pantalla principal
      // (#300): des de la Cerca o una fitxa, sense haver d'anar enrere.
      _sectionNavigatorKeys[index].currentState?.popUntil(
        (route) => route.isFirst,
      );
      return;
    }
    if (!_tabActivated[index].value) {
      _tabActivated[index].value = true;
      if (index == _mapTab) _activitiesViewModel.load();
    }
    // Refresh ownership/history after changes made in another section.
    if (index == _profileTab) _profileViewModel.load();
    // Agenda and Avisos are read again on each visit, as the profile
    // (Issue #396).
    if (index == _agendaTab || index == _noticesTab) _refreshTab(index);
    // «Més tard» only lasts for one visit to the Agenda.
    if (index == 1) _attendanceViewModel.startVisit();

    setState(() {
      _selectedIndex = index;
    });
  }

  /// [repository] és la font de l'activitat si no és el catàleg (el mapa).
  void _openActivityDetails(
    String activityId, {
    ActivityDetailsRepository? repository,
  }) {
    final navigator = _sectionNavigatorKeys[_selectedIndex].currentState!;
    // The callback comes from a section root; ignore repeated taps in transit.
    if (navigator.canPop()) return;
    navigator.push<void>(
      activityDetailsRoute(
        activityId: activityId,
        clock: widget.activityClock,
        repository: repository ?? _activityRepository,
        enrollmentViewModel: _enrollmentViewModel,
        ratingBuilder: _buildRating,
        canEdit: _canEdit,
        canReport: _canReportActivity,
        onReport: _reportActivity,
        onEdit: _editActivity,
        onCancel: _cancelActivity,
        onOpenChat: _openActivityChat,
        onCreatorSelected: _creatorProfileOpener,
      ),
    );
  }

  /// Inicia les notificacions push (#265) si l'app les té configurades.
  void _startPush() {
    if (!mounted) return;
    final messaging = widget.pushMessaging;
    final devices = widget.pushDeviceRepository;
    if (messaging == null || devices == null) return;
    _pushViewModel = PushViewModel(
      messaging: messaging,
      devices: devices,
      onOpened: _openPush,
      onForeground: _showPush,
    )..start();
  }

  /// En tocar un push: Avisos i, si parla d'una activitat, la seva fitxa.
  void _openPush(PushMessage message) {
    if (!mounted) return;
    _noticesChanged.value++;
    _sectionNavigatorKeys[3].currentState?.popUntil((r) => r.isFirst);
    _selectDestination(3);
    if (message.activityId case final id?) _openActivityDetails(id);
  }

  /// Amb l'app oberta el sistema no mostra el push: s'avisa a baix.
  void _showPush(PushMessage message) {
    if (!mounted) return;
    _noticesChanged.value++;
    final text = message.body ?? message.title;
    if (text == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          persist: false,
          action: SnackBarAction(
            label: currentL10n.pushView,
            onPressed: () => _openPush(message),
          ),
        ),
      );
  }

  /// Abans de tancar la sessió (encara amb el token), el mòbil deixa de
  /// rebre els pushes d'aquest compte.
  Future<void> _signOut() async {
    final push = _pushViewModel;
    await push?.unregister();
    try {
      await widget.onSignOut();
    } catch (_) {
      push?.resume();
      rethrow;
    }
  }

  /// Rating stars for plans the user said they went to («Com va anar?»,
  /// #64): only who went can rate (R10).
  Widget _buildRating(Activity activity) {
    _attendanceViewModel.ensureLoaded([activity.id]);
    return ListenableBuilder(
      listenable: Listenable.merge([
        _enrollmentViewModel,
        _attendanceViewModel,
      ]),
      builder: (context, child) {
        final creatorId = activity.creator?.userId;
        // The organizer cannot rate their own event (it would feed their own
        // reliability); the creator may carry either the Firebase or server id.
        final isOwn =
            creatorId != null &&
            (creatorId == widget.user.id || creatorId == widget.user.serverId);
        if (isOwn ||
            activity.isWithdrawn ||
            _enrollmentViewModel.isWithdrawn(activity.id) ||
            !_enrollmentViewModel.isEnrolled(activity.id) ||
            !activityHasStarted(activity, (widget.now ?? DateTime.now)()) ||
            !_attendanceViewModel.attended(activity.id)) {
          return const SizedBox.shrink();
        }
        return ActivityRating(
          viewModel: _ratingViewModel,
          activityId: activity.id,
          organizer:
              activity.source == ActivitySource.community && creatorId != null
              ? activity.creator
              : null,
        );
      },
    );
  }

  late final ActivityChatRepository _activityChatRepository =
      widget.activityChatRepository ??
      DemoActivityChatRepository(
        authorId: _enrollmentUserId,
        authorName: '${widget.user.firstName} ${widget.user.lastName}'.trim(),
      );

  /// Xat de l'activitat (#26), a pantalla completa per sobre de la barra
  /// inferior, com el de l'Assistent (#261). «Enrere» torna a la fitxa.
  void _openActivityChat(Activity activity) {
    if (activity.isWithdrawn || _enrollmentViewModel.isWithdrawn(activity.id)) {
      return;
    }
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        settings: RouteSettings(
          name: '/activities/${Uri.encodeComponent(activity.id)}/chat',
        ),
        builder: (context) => ListenableBuilder(
          listenable: _enrollmentViewModel,
          builder: (context, _) {
            if (_enrollmentViewModel.isWithdrawn(activity.id)) {
              // Dispose the chat and its polling timer, even if it was open
              // when another screen confirmed the withdrawal.
              // TODO(DP-096): the server must also reject chat access for
              // Withdrawn events, even when enrollment is retained.
              return Scaffold(
                key: const ValueKey('withdrawn-activity-chat'),
                appBar: AppBar(title: Text(context.l10n.actChat)),
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      context.l10n.activityWithdrawnChat,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            }
            return ActivityChatScreen(
              activityId: activity.id,
              activityTitle: activity.title,
              // Els missatges del backend porten l'UUID de l'usuari, com les
              // inscripcions.
              userId: _enrollmentUserId,
              repository: _activityChatRepository,
            );
          },
        ),
      ),
    );
  }

  /// Leaves the assistant and shows the screen one of its replies suggested.
  void _openAssistantTarget(AssistantScreenTarget target) {
    _sectionNavigatorKeys[_homeTab].currentState!.popUntil((r) => r.isFirst);
    final index = switch (target) {
      // Inici ja mostra el que era Descobreix (#273).
      // TODO(DP-060): cap enllaç de l'assistent no porta al Mapa.
      AssistantScreenTarget.home || AssistantScreenTarget.discover => _homeTab,
      AssistantScreenTarget.agenda => 1,
      AssistantScreenTarget.notifications => 3,
      AssistantScreenTarget.profile ||
      AssistantScreenTarget.settings ||
      AssistantScreenTarget.interestTest => 4,
    };
    _selectDestination(index);
    if (target == AssistantScreenTarget.settings) {
      _sectionNavigatorKeys[4].currentState!.popUntil((r) => r.isFirst);
      _openProfileSettings();
    } else if (target == AssistantScreenTarget.interestTest) {
      _sectionNavigatorKeys[4].currentState!.popUntil((r) => r.isFirst);
      _openInterestTest();
    }
  }

  void _onInterestTestCompleted() {
    if (!mounted) return;
    setState(() => _discoverGeneration++);
  }

  void _openInterestTest() {
    final repository = widget.interestTestRepository;
    final navigator = _sectionNavigatorKeys[4].currentState;
    if (repository == null || navigator == null) return;
    navigator.push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/profile/interest-test'),
        builder: (context) => InterestTestScreen(
          repository: repository,
          onBack: () => Navigator.of(context).pop(),
          onSkip: () => Navigator.of(context).pop(),
          onCompleted: _onInterestTestCompleted,
        ),
      ),
    );
  }

  Future<void> _openAssistant() async {
    final navigator = _sectionNavigatorKeys[_selectedIndex].currentState!;
    if (_isAssistantOpen || navigator.canPop()) return;
    // TODO(DP-048): Confirm that details opened from chat keep this full-body
    // flow. The section's history and shared ViewModels remain mounted.
    setState(() => _isAssistantOpen = true);
    try {
      await navigator.push<void>(
        PageRouteBuilder<void>(
          settings: const RouteSettings(name: '/assistant'),
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          transitionsBuilder: (context, animation, secondary, child) {
            final curve = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curve,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(curve),
                child: child,
              ),
            );
          },
          pageBuilder: (context, animation, secondary) => AssistantScreen(
            viewModel: _assistantViewModel,
            onOpenScreen: _openAssistantTarget,
            onActivitySelected: (activityId) {
              if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
              Navigator.of(context).push<void>(
                activityDetailsRoute(
                  activityId: activityId,
                  clock: widget.activityClock,
                  repository: _activityRepository,
                  enrollmentViewModel: _enrollmentViewModel,
                  ratingBuilder: _buildRating,
                  canEdit: _canEdit,
                  canReport: _canReportActivity,
                  onReport: _reportActivity,
                  onEdit: _editActivity,
                  onCancel: _cancelActivity,
                  onOpenChat: _openActivityChat,
                  onCreatorSelected: _creatorProfileOpener,
                ),
              );
            },
            participationActionBuilder: (activity) => EnrollmentAction(
              viewModel: _enrollmentViewModel,
              activityId: activity.id,
              activityTitle: activity.title,
              state: activity.state,
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isAssistantOpen = false);
    }
  }

  void _openDiscoverySearch({bool people = false}) {
    // Des de la capçalera d'Inici, de la barra del mapa (#274) o, per cercar
    // persones, del Perfil.
    final tab = _selectedIndex;
    if (tab != _homeTab && tab != _mapTab && tab != _profileTab) {
      return;
    }
    final navigator = _sectionNavigatorKeys[tab].currentState!;
    if (navigator.canPop()) return;
    navigator.push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/discover/search'),
        builder: (context) => ActivitySearchScreen(
          repository: widget.discoveryRepository,
          userSearchRepository: widget.userSearchRepository,
          startWithPeople: people,
          onUserSelected: widget.publicProfileRepository == null
              ? null
              : (id) {
                  if (_selectedIndex != tab ||
                      !(ModalRoute.of(context)?.isCurrent ?? false)) {
                    return;
                  }
                  _openUserProfile(id);
                },
          enrollmentViewModel: _enrollmentViewModel,
          onBack: () => Navigator.of(context).pop(),
          onActivitySelected: (activityId) {
            if (_selectedIndex != tab ||
                !(ModalRoute.of(context)?.isCurrent ?? false)) {
              return;
            }
            Navigator.of(context).push<void>(
              activityDetailsRoute(
                activityId: activityId,
                clock: widget.activityClock,
                repository: _activityRepository,
                enrollmentViewModel: _enrollmentViewModel,
                ratingBuilder: _buildRating,
                canEdit: _canEdit,
                canReport: _canReportActivity,
                onReport: _reportActivity,
                onEdit: _editActivity,
                onCancel: _cancelActivity,
                onOpenChat: _openActivityChat,
                onCreatorSelected: _creatorProfileOpener,
              ),
            );
          },
        ),
      ),
    );
  }

  /// Qui publica o edita una activitat des de l'app.
  ActivityCreator get _currentCreator => ActivityCreator(
    name: _profileViewModel.profile?.displayName ?? widget.user.fullName,
    userId: widget.user.id,
    isFriend: false,
  );

  void _openCreateActivity() {
    final navigator = _sectionNavigatorKeys[_homeTab].currentState!;
    if (navigator.canPop()) return;
    navigator.push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/activities/new'),
        builder: (context) => CreateActivityScreen(
          repository: _activityRepository,
          locationRepository: const DemoLocationRepository(),
          categoryRepository: widget.activityCategoryRepository,
          coverSource: _coverSource,
          creator: _currentCreator,
          onCreated: (activity) => _showCreatedActivity(navigator, activity),
        ),
      ),
    );
  }

  /// Només qui ha creat una activitat no oficial la pot editar, i només
  /// abans que comenci (CA1 i CA2 de la #50).
  bool _canEdit(Activity activity) {
    final creatorId = activity.creator?.userId;
    return activity.source == ActivitySource.community &&
        creatorId != null &&
        (creatorId == widget.user.serverId || creatorId == widget.user.id) &&
        activity.startsAt.isAfter(DateTime.now()) &&
        // Una activitat cancel·lada ja no es pot modificar (#46).
        !activity.isUnavailable &&
        !_enrollmentViewModel.isUnavailable(activity.id);
  }

  /// «Creats per mi» and the profile counters come from the profile view
  /// model, which is only reloaded when its tab is selected. Changes made from
  /// within the profile (create, edit, cancel) would otherwise stay stale until
  /// the user left and came back (Issue #389).
  void _refreshProfileAfterActivityChange() {
    if (_profileViewModel.profile != null) _profileViewModel.load();
  }

  /// Cancel·la una activitat pròpia (#46): el servidor avisa les persones
  /// apuntades i, a l'app, passa a «Cancel·lada» a totes les pantalles.
  Future<bool> _cancelActivity(Activity activity) async {
    final messenger = ScaffoldMessenger.of(context);
    String message;
    var cancelled = false;
    try {
      await _activityRepository.cancelActivity(activity.id);
      cancelled = true;
      message = currentL10n.activityCancelDone;
    } on ActivityCancelFailure catch (failure) {
      message = switch (failure) {
        ActivityCancelFailure.finished => currentL10n.activityCancelFinished,
        ActivityCancelFailure.notAllowed =>
          currentL10n.activityCancelNotAllowed,
      };
    } catch (_) {
      message = currentL10n.activityCancelError;
    }
    if (!mounted) return cancelled;
    if (cancelled) {
      _enrollmentViewModel.markCancelled(activity.id);
      _activitiesMapViewModel?.refresh();
      _activitiesChanged.value++;
      _refreshProfileAfterActivityChange();
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    return cancelled;
  }

  /// Obre el formulari amb l'activitat i, si es desa, posa al dia Inici, la
  /// llista,
  /// el mapa i l'Agenda. La fitxa es torna a carregar sola.
  Future<bool> _editActivity(Activity activity) async {
    final navigator = _sectionNavigatorKeys[_selectedIndex].currentState!;
    final saved = await navigator.push<Activity>(
      MaterialPageRoute<Activity>(
        settings: RouteSettings(
          name: '/activities/${Uri.encodeComponent(activity.id)}/edit',
        ),
        builder: (context) => CreateActivityScreen(
          repository: _activityRepository,
          locationRepository: const DemoLocationRepository(),
          categoryRepository: widget.activityCategoryRepository,
          coverSource: _coverSource,
          creator: _currentCreator,
          activity: activity,
          onCreated: (updated) => Navigator.of(context).pop(updated),
        ),
      ),
    );
    if (saved == null) return false;
    _activitiesMapViewModel?.refresh();
    if (_tabActivated[_mapTab].value) _activitiesViewModel.load();
    _activitiesChanged.value++;
    _refreshProfileAfterActivityChange();
    // Les recomanacions d'Inici es tornen a carregar amb els canvis.
    setState(() => _discoverGeneration++);
    return true;
  }

  void _openProfileSettings() {
    final navigator = _sectionNavigatorKeys[4].currentState!;
    if (_selectedIndex != 4 || navigator.canPop()) return;
    navigator.push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/profile/settings'),
        builder: (context) => ProfileSettingsScreen(
          user: widget.user,
          repository: widget.profileSettingsRepository,
          blockingRepository: widget.friendshipRepository,
          googleCalendarExport: _googleCalendarExport,
          onOpenBlockedUsers: widget.friendshipRepository == null
              ? null
              : () {
                  if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      settings: const RouteSettings(
                        name: '/profile/blocked-users',
                      ),
                      builder: (context) => BlockedUsersScreen(
                        userId: widget.user.id,
                        repository: widget.friendshipRepository!,
                        onUserSelected: (id) {
                          if (ModalRoute.of(context)?.isCurrent ?? true) {
                            _openUserProfile(id);
                          }
                        },
                      ),
                    ),
                  );
                },
          onSignOut: _signOut,
          onDeleteAccount: widget.onDeleteAccount,
          onBack: () => Navigator.of(context).pop(),
          onOpenInterestTest: switch (widget.interestTestRepository) {
            final repository? => () {
              if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  settings: const RouteSettings(name: '/profile/interest-test'),
                  builder: (context) => InterestTestScreen(
                    repository: repository,
                    onBack: () => Navigator.of(context).pop(),
                    onSkip: () => Navigator.of(context).pop(),
                    onCompleted: _onInterestTestCompleted,
                  ),
                ),
              );
            },
            null => null,
          },
        ),
      ),
    );
  }

  void _shareOwnProfile() {
    final username =
        _profileViewModel.profile?.username ?? widget.user.username;
    if (username == null || username.isEmpty) return;
    _shareProfile(username);
  }

  Set<String> get _reporterIds => {widget.user.id, ?widget.user.serverId};
  bool _reportOpen = false;

  bool _canReportUser(String id) =>
      widget.reportRepository != null &&
      ReportTarget.user(id: id, name: id, currentUserIds: _reporterIds) != null;

  bool _canReportActivity(Activity activity) =>
      widget.reportRepository != null &&
      !_enrollmentViewModel.isWithdrawn(activity.id) &&
      ReportTarget.activity(activity, currentUserIds: _reporterIds) != null;

  void _reportUser(String id, String name) {
    if (!_canReportUser(id)) return;
    final target = ReportTarget.user(
      id: id,
      name: name,
      currentUserIds: _reporterIds,
    );
    if (target != null) _openReport(target);
  }

  void _reportActivity(Activity activity) {
    if (!_canReportActivity(activity)) return;
    final target = ReportTarget.activity(
      activity,
      currentUserIds: _reporterIds,
    );
    if (target != null) _openReport(target);
  }

  Future<void> _openReport(ReportTarget target) async {
    final repository = widget.reportRepository;
    if (_reportOpen || !mounted || repository == null) return;
    final accountId = widget.user.id;
    final section = _selectedIndex;
    final navigator = _sectionNavigatorKeys[section].currentState!;
    _reportOpen = true;
    try {
      final submitted = await navigator.push<bool>(
        MaterialPageRoute<bool>(
          settings: RouteSettings(
            name:
                '/reports/${target.kind.name}/${Uri.encodeComponent(target.id)}',
          ),
          builder: (context) => ReportScreen(
            target: target,
            repository: repository,
            accountId: accountId,
          ),
        ),
      );
      if (!mounted ||
          submitted != true ||
          widget.user.id != accountId ||
          _selectedIndex != section) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.reportSubmitted)));
    } finally {
      _reportOpen = false;
    }
  }

  /// «Veure perfil» de la fitxa; nul si no es poden obrir perfils.
  ValueChanged<String>? get _creatorProfileOpener =>
      widget.publicProfileRepository == null ? null : _openUserProfile;

  /// Obre el perfil d'una altra persona (#277) al navegador de la secció
  /// activa, perquè en tornar enrere es torni on era. El propi obre Perfil.
  void _openUserProfile(String userId) {
    final repository = widget.publicProfileRepository;
    if (repository == null) return;
    if (userId == widget.user.id || userId == widget.user.serverId) {
      _sectionNavigatorKeys[4].currentState?.popUntil((r) => r.isFirst);
      _selectDestination(4);
      return;
    }
    _sectionNavigatorKeys[_selectedIndex].currentState!.push<void>(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/users/${Uri.encodeComponent(userId)}'),
        builder: (context) => PublicProfileScreen(
          userId: userId,
          repository: repository,
          friendshipRepository: widget.friendshipRepository,
          currentUserId: widget.user.id,
          canReport: _canReportUser,
          onReport: _reportUser,
          onSharePressed: _shareProfile,
          onFriendsPressed: widget.friendsRepository == null
              ? null
              : (id, name) => _openFriendsList(userId: id, ownerName: name),
          onActivitySelected: (activityId) {
            if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
            Navigator.of(context).push<void>(
              activityDetailsRoute(
                activityId: activityId,
                clock: widget.activityClock,
                repository: _activityRepository,
                enrollmentViewModel: _enrollmentViewModel,
                ratingBuilder: _buildRating,
                canEdit: _canEdit,
                canReport: _canReportActivity,
                onReport: _reportActivity,
                onEdit: _editActivity,
                onCancel: _cancelActivity,
                onOpenChat: _openActivityChat,
                onCreatorSelected: _creatorProfileOpener,
              ),
            );
          },
        ),
      ),
    );
  }

  /// History belongs to the signed-in account and stays in the Perfil stack.
  void _openXpHistory() {
    final repository = widget.xpHistoryRepository;
    final navigator = _sectionNavigatorKeys[4].currentState;
    if (repository == null ||
        _selectedIndex != 4 ||
        navigator == null ||
        navigator.canPop()) {
      return;
    }
    navigator.push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/profile/xp-history'),
        builder: (context) =>
            XpHistoryScreen(userId: widget.user.id, repository: repository),
      ),
    );
  }

  /// Obre la llista d'amics (#54) al navegador de la secció activa: la
  /// pròpia si [userId] és nul. Cada fila obre el perfil d'aquella persona.
  void _openFriendsList({String? userId, String? ownerName}) {
    final repository = widget.friendsRepository;
    if (repository == null) return;
    _sectionNavigatorKeys[_selectedIndex].currentState!.push<void>(
      MaterialPageRoute<void>(
        settings: RouteSettings(
          name: userId == null
              ? '/profile/friends'
              : '/users/${Uri.encodeComponent(userId)}/friends',
        ),
        builder: (context) => FriendsListScreen(
          repository: repository,
          friendshipRepository: widget.friendshipRepository,
          currentUserId: widget.user.id,
          userId: userId,
          ownerName: ownerName,
          // A la pròpia llista no hi surt qui mira; a la d'una altra persona
          // sí, si en sou amics (i obre la pestanya Perfil).
          hiddenIds: userId == null
              ? {widget.user.id, ?widget.user.serverId}
              : const {},
          onUserSelected: _openUserProfile,
        ),
      ),
    );
  }

  // TODO(DP-032): Share a real public link when a profile route is agreed.
  void _shareProfile(String username) {
    var copying = false;
    showDialog<void>(
      context:
          _sectionNavigatorKeys[_selectedIndex].currentState!.overlay!.context,
      useRootNavigator: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(context.l10n.shareProfile),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('@$username'),
              const SizedBox(height: 8),
              Text(context.l10n.shareDialogBody),
            ],
          ),
          actions: [
            TextButton(
              onPressed: copying
                  ? null
                  : () => Navigator.of(dialogContext).pop(),
              child: Text(context.l10n.shareCancel),
            ),
            FilledButton(
              onPressed: copying
                  ? null
                  : () async {
                      setDialogState(() => copying = true);
                      try {
                        await Clipboard.setData(
                          ClipboardData(text: '@$username'),
                        );
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                        }
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text(currentL10n.shareCopied)),
                          );
                        }
                      } catch (_) {
                        if (dialogContext.mounted) {
                          setDialogState(() => copying = false);
                        }
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text(currentL10n.shareCopyError)),
                          );
                        }
                      }
                    },
              child: Text(
                copying ? context.l10n.shareCopying : context.l10n.shareCopy,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Qui crea una activitat hi queda apuntat. Després es veu la seva fitxa en
  /// lloc del formulari i, en tornar enrere, Inici i la pestanya Mapa ja la
  /// tenen en compte.
  // TODO(DP-017): si el backend apunta la persona creadora en crear
  // l'activitat, aquesta crida a enroll sobrarà.
  void _showCreatedActivity(NavigatorState navigator, Activity activity) {
    _enrollmentViewModel.enroll(activity.id);
    // Perquè l'activitat nova surti al mapa sense haver-lo de moure, i a les
    // recomanacions d'Inici si hi correspon.
    setState(() => _discoverGeneration++);
    _refreshProfileAfterActivityChange();
    _activitiesMapViewModel?.refresh();
    if (_tabActivated[_mapTab].value) _activitiesViewModel.load();
    navigator.pushReplacement<void, void>(
      activityDetailsRoute(
        activityId: activity.id,
        clock: widget.activityClock,
        repository: _activityRepository,
        enrollmentViewModel: _enrollmentViewModel,
        ratingBuilder: _buildRating,
        canEdit: _canEdit,
        canReport: _canReportActivity,
        onReport: _reportActivity,
        onEdit: _editActivity,
        onCancel: _cancelActivity,
        onOpenChat: _openActivityChat,
        onCreatorSelected: _creatorProfileOpener,
      ),
    );
  }

  Widget _buildSectionNavigator(int index, WidgetBuilder rootBuilder) {
    final key = _sectionNavigatorKeys[index];
    return TickerMode(
      enabled: _selectedIndex == index,
      child: NavigatorPopHandler<void>(
        enabled: _selectedIndex == index,
        onPopWithResult: (_) {
          if (_selectedIndex == index &&
              (key.currentState?.canPop() ?? false)) {
            key.currentState!.pop();
          }
        },
        child: Navigator(
          key: key,
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (context) => ValueListenableBuilder<bool>(
              valueListenable: _tabActivated[index],
              builder: (context, active, _) =>
                  active ? rootBuilder(context) : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionRoot(int index, Widget child) {
    final appBar = switch (index) {
      // El mapa porta la seva pròpia capçalera amb els filtres, i Avisos la
      // seva amb el botó de marcar-ho tot com a llegit (#373).
      _mapTab || 3 => null,
      _homeTab => AppBar(
        leading: IconButton(
          onPressed: _openCreateActivity,
          tooltip: context.l10n.actCreate,
          icon: const Icon(Icons.add),
        ),
        title: const APropLogo(height: 40),
        centerTitle: true,
        actions: [
          IconButton(
            key: const ValueKey('discover-search'),
            onPressed: _openDiscoverySearch,
            tooltip: context.l10n.discoverSearchField,
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      _ => AppBar(title: Text(_title(context, index)), centerTitle: false),
    };
    final assistantButton = FloatingActionButton.extended(
      heroTag: 'assistant-$index',
      onPressed: _openAssistant,
      tooltip: context.l10n.assistantOpenTooltip,
      icon: const Icon(Icons.smart_toy_outlined, size: 20),
      label: Text(context.l10n.assistantTitle),
    );
    return Scaffold(
      appBar: appBar,
      body: child,
      // Només a Inici (#317): al Mapa el botó tapava els marcadors.
      floatingActionButton: index == _homeTab ? assistantButton : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selectedIndex,
          sizing: StackFit.expand,
          children: [
            _buildSectionNavigator(
              _homeTab,
              (context) => _sectionRoot(
                _homeTab,
                DiscoverScreen(
                  key: ValueKey(_discoverGeneration),
                  userId: widget.user.id,
                  repository: widget.discoveryRepository,
                  enrollmentViewModel: _enrollmentViewModel,
                  onActivitySelected: _openActivityDetails,
                ),
              ),
            ),
            _buildSectionNavigator(
              1,
              (context) => _sectionRoot(
                1,
                AgendaScreen(
                  userId: _enrollmentUserId,
                  enrollmentRepository: widget.enrollmentRepository,
                  activityRepository: _activityRepository,
                  plannedDayRepository:
                      widget.plannedDayRepository ??
                      const SharedPreferencesPlannedDayRepository(),
                  googleCalendarExport: _googleCalendarExport,
                  onActivitySelected: _openActivityDetails,
                  activitiesChanged: _activitiesChanged,
                  activityStateChanges: _enrollmentViewModel,
                  isActivityWithdrawn: _enrollmentViewModel.isWithdrawn,
                  participationActionBuilder: (activity) => EnrollmentAction(
                    viewModel: _enrollmentViewModel,
                    activityId: activity.id,
                    activityTitle: activity.title,
                    state: activity.state,
                  ),
                  ratingBuilder: _buildRating,
                  attendanceViewModel: _attendanceViewModel,
                  now: widget.now,
                ),
              ),
            ),
            _buildSectionNavigator(
              _mapTab,
              (context) => _sectionRoot(
                _mapTab,
                ActivitiesScreen(
                  viewModel: _activitiesViewModel,
                  enrollmentViewModel: _enrollmentViewModel,
                  onActivitySelected: _openActivityDetails,
                  mapViewModel: _activitiesMapViewModel,
                  userLocationViewModel: _userLocationViewModel,
                  onSearchPressed: _openDiscoverySearch,
                  onMapActivitySelected: (activityId) => _openActivityDetails(
                    activityId,
                    repository: widget.activityMapRepository,
                  ),
                ),
              ),
            ),
            _buildSectionNavigator(
              3,
              (context) => _sectionRoot(
                3,
                NotificationsScreen(
                  userId: widget.user.id,
                  repository: widget.notificationRepository,
                  friendshipRepository: widget.friendshipRepository,
                  reload: _noticesChanged,
                  // Qui s'hi havia apuntat sap per l'avís que s'ha cancel·lat
                  // (#47): ja no s'hi pot tornar a apuntar.
                  onActivitiesWithdrawn: (ids) {
                    for (final id in ids) {
                      _enrollmentViewModel.markWithdrawn(id);
                    }
                  },
                  onActivitiesCancelled: (ids) {
                    for (final id in ids) {
                      _enrollmentViewModel.markCancelled(id);
                    }
                  },
                  onActivitySelected: (id) {
                    // A late read confirmation must not open another tab's route.
                    if (_selectedIndex == 3) _openActivityDetails(id);
                  },
                  onPersonSelected: widget.publicProfileRepository == null
                      ? null
                      : (id) {
                          if (_selectedIndex == 3) _openUserProfile(id);
                        },
                  onOwnProfileSelected: () {
                    if (_selectedIndex == 3) _selectDestination(_profileTab);
                  },
                ),
              ),
            ),
            _buildSectionNavigator(
              4,
              (context) => ProfileScreen(
                viewModel: _profileViewModel,
                onFindPeople:
                    widget.userSearchRepository == null ||
                        widget.publicProfileRepository == null
                    ? null
                    : () => _openDiscoverySearch(people: true),
                onSettingsPressed: _openProfileSettings,
                onXpHistoryPressed: widget.xpHistoryRepository == null
                    ? null
                    : _openXpHistory,
                onSharePressed: widget.user.username?.isNotEmpty == true
                    ? _shareOwnProfile
                    : null,
                onActivitySelected: _openActivityDetails,
                onFriendsPressed: widget.friendsRepository == null
                    ? null
                    : () {
                        // Only from the root of Perfil, once per tap.
                        final navigator =
                            _sectionNavigatorKeys[4].currentState!;
                        if (_selectedIndex == 4 && !navigator.canPop()) {
                          _openFriendsList();
                        }
                      },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _isAssistantOpen
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectDestination,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: context.l10n.navHome,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.calendar_month_outlined),
                  selectedIcon: const Icon(Icons.calendar_month),
                  label: context.l10n.navAgenda,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.map_outlined),
                  selectedIcon: const Icon(Icons.map),
                  label: context.l10n.navMap,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.notifications_outlined),
                  selectedIcon: const Icon(Icons.notifications),
                  label: context.l10n.navNotifications,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline),
                  selectedIcon: const Icon(Icons.person),
                  label: context.l10n.navProfile,
                ),
              ],
            ),
    );
  }
}

//Para el menu de navegación inferior, se ha utilizado un IndexedStack para mantener el estado de cada pantalla mientras se navega entre ellas. Esto permite que los usuarios puedan volver a una pantalla anterior sin perder su estado actual.
