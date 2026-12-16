import 'dart:async';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/widgets.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/l10n/pending_language.dart';
import '../../../../core/calendar_export/google_calendar_export.dart';
import '../../../../core/calendar_export/google_calendar_export_view_model.dart';
import '../../../../core/theme/theme_mode_controller.dart';
import '../../models/profile_settings.dart';
import '../../models/notification_preferences.dart';
import '../../repositories/profile_settings_repository.dart';
import '../../repositories/user_blocking_repository.dart';

class ProfileSettingsViewModel extends ChangeNotifier {
  ProfileSettingsViewModel({
    required this.userId,
    required this.repository,
    required this.onSignOut,
    this.onDeleteAccount,
    this.localeController,
    this.themeModeController,
    this.blockingRepository,
    this.googleCalendarExport,
  }) {
    googleCalendarExport?.addListener(_onGoogleCalendarExportChanged);
    themeModeController?.addListener(_onThemeModeChanged);
    _blockChanges = blockingRepository?.watchBlocks(userId).listen((_) {
      if (!_isDisposed) notifyListeners();
    });
  }

  final UserBlockingRepository? blockingRepository;
  StreamSubscription<void>? _blockChanges;
  bool _loadingBlocks = false;
  String? _blocksError;
  int? get blockedUserCount =>
      blockingRepository?.cachedBlockedUsers(userId)?.length;
  String? get blocksError => _blocksError;

  Future<void> _loadBlocks() async {
    if (_isDisposed || _loadingBlocks || blockingRepository == null) return;
    _loadingBlocks = true;
    _blocksError = null;
    try {
      await blockingRepository!.getBlockedUsers(userId);
    } catch (_) {
      if (!_isDisposed) _blocksError = currentL10n.blockedLoadError;
    } finally {
      if (!_isDisposed) {
        _loadingBlocks = false;
        notifyListeners();
      }
    }
  }

  final LocaleController? localeController;

  /// Tema de l'app (#29): es guarda al dispositiu i s'aplica a l'instant.
  final ThemeModeController? themeModeController;
  final String userId;
  final ProfileSettingsRepository repository;
  final Future<void> Function() onSignOut;

  /// Esborra el compte i tanca la sessió (#10). Sense, l'opció és pendent.
  final Future<void> Function()? onDeleteAccount;

  /// Exporta l'agenda personal a Google Calendar (#201). Sense, l'opció és
  /// pendent.
  /// Owned by the caller and shared with the Agenda; not disposed here.
  final GoogleCalendarExportViewModel? googleCalendarExport;
  ProfileSettings? _settings;
  NotificationPreferences? _notifications;
  bool _isLoadingNotifications = false;
  String? _notificationsError;
  bool _isLoading = false;
  bool _isSigningOut = false;
  bool _isDeletingAccount = false;
  bool _isDisposed = false;
  ProfilePreference? _savingPreference;
  bool _savingAdvanceDays = false;
  String? _advanceDaysError;
  int? _failedAdvanceDays;
  String? _errorMessage;
  String? _actionError;
  String? _languageError;
  String? _preferenceError;
  ({ProfilePreference preference, bool enabled})? _failedPreferenceChange;

  ProfileSettings? get settings => _settings;
  NotificationPreferences? get notificationPreferences => _notifications;
  bool get isLoadingNotifications => _isLoadingNotifications;
  String? get notificationsError => _notificationsError;
  bool supports(ProfilePreference preference) =>
      repository.supportedPreferences.contains(preference) &&
      (preference == ProfilePreference.showMyPlans ||
          (_notifications?.supports(preference) ?? false));

  bool preferenceValue(ProfilePreference preference) =>
      preference == ProfilePreference.showMyPlans
      ? _settings!.showMyPlans
      : _notifications!.valueOf(preference);
  bool get persistsPreferences => repository.persistsPreferences;
  bool get hasLocaleController => localeController != null;
  bool get hasThemeModeController => themeModeController != null;
  ThemeMode get themeMode => themeModeController?.mode ?? ThemeMode.system;
  bool get isLoading => _isLoading;
  bool get isSigningOut => _isSigningOut;
  bool get canDeleteAccount => onDeleteAccount != null;
  bool get isDeletingAccount => _isDeletingAccount;
  bool get canExportGoogleCalendar => googleCalendarExport != null;
  bool get isExportingGoogleCalendar =>
      googleCalendarExport?.isExporting ?? false;
  bool get isGoogleCalendarAutoSyncEnabled =>
      googleCalendarExport?.isAutoSyncEnabled ?? false;
  bool get isUpdatingGoogleCalendarAutoSync =>
      googleCalendarExport?.isUpdatingAutoSync ?? false;
  bool get googleCalendarNeedsReauthorization =>
      googleCalendarExport?.needsReauthorization ?? false;
  // Language sync runs in the background; it does not own other controls.
  bool get _isBusyExceptCalendarExport =>
      _savingPreference != null ||
      _savingAdvanceDays ||
      _isSigningOut ||
      _isDeletingAccount;
  bool get isBusy =>
      _isBusyExceptCalendarExport ||
      isExportingGoogleCalendar ||
      isUpdatingGoogleCalendarAutoSync;
  ProfilePreference? get savingPreference => _savingPreference;

  /// Confirmed days of notice, or null when unknown (control not offered).
  int? get advanceDays => _notifications?.advanceDays;
  bool get isSavingAdvanceDays => _savingAdvanceDays;
  String? get advanceDaysError => _advanceDaysError;
  bool get canRetryAdvanceDays =>
      _failedAdvanceDays != null && canUpdateAdvanceDays(_failedAdvanceDays!);

  bool canUpdateAdvanceDays(int days) =>
      !_isDisposed &&
      !isBusy &&
      !_isLoadingNotifications &&
      advanceDays != null &&
      days >= NotificationPreferences.minAdvanceDays &&
      days <= NotificationPreferences.maxAdvanceDays;
  String? get errorMessage => _errorMessage;
  // A background sync result must not hide a sign-out/deletion failure.
  String? get actionError => _actionError ?? _languageError;
  String? get preferenceError => _preferenceError;
  ProfilePreference? get failedPreference =>
      _failedPreferenceChange?.preference;
  bool get canRetryPreference =>
      _failedPreferenceChange != null &&
      canUpdatePreference(_failedPreferenceChange!.preference);

  bool canUpdatePreference(ProfilePreference preference) =>
      !_isDisposed &&
      !isBusy &&
      (preference == ProfilePreference.showMyPlans
          ? !_isLoading && _settings != null
          : !_isLoadingNotifications && _notifications != null) &&
      supports(preference);

  Future<void> loadNotificationPreferences() async {
    if (_isDisposed ||
        _isLoadingNotifications ||
        isBusy ||
        !repository.supportedPreferences.any(
          NotificationPreferences.types.contains,
        )) {
      return;
    }
    _isLoadingNotifications = true;
    _notificationsError = null;
    notifyListeners();
    try {
      final result = await repository.getNotificationPreferences(userId);
      if (_isDisposed) return;
      _notifications = result;
      _advanceDaysError = null;
      _failedAdvanceDays = null;
      if (_failedPreferenceChange?.preference !=
          ProfilePreference.showMyPlans) {
        _preferenceError = null;
        _failedPreferenceChange = null;
      }
    } catch (_) {
      if (!_isDisposed) {
        _notificationsError = currentL10n.settingsNotificationsLoadError;
      }
    } finally {
      if (!_isDisposed) {
        _isLoadingNotifications = false;
        notifyListeners();
      }
    }
  }

  Future<void> load() async {
    if (_isDisposed || _isLoading || isBusy) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    unawaited(_loadBlocks());
    unawaited(loadNotificationPreferences());
    try {
      final result = await repository.getSettings(userId);
      if (!_isDisposed) {
        _settings = result;
        if (_failedPreferenceChange?.preference ==
            ProfilePreference.showMyPlans) {
          _preferenceError = null;
          _failedPreferenceChange = null;
        }
      }
    } catch (_) {
      if (!_isDisposed) {
        _errorMessage = currentL10n.settingsLoadError;
      }
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> updatePreference(
    ProfilePreference preference,
    bool enabled,
  ) async {
    if (!canUpdatePreference(preference) ||
        preferenceValue(preference) == enabled) {
      return;
    }
    _savingPreference = preference;
    _actionError = null;
    _preferenceError = null;
    _failedPreferenceChange = null;
    notifyListeners();
    try {
      if (preference == ProfilePreference.showMyPlans) {
        final result = await repository.updatePreference(
          userId: userId,
          preference: preference,
          enabled: enabled,
        );
        if (result.showMyPlans != enabled) {
          throw StateError('The requested preference was not confirmed');
        }
        if (!_isDisposed) _settings = result;
      } else {
        final result = await repository.updateNotificationPreference(
          userId: userId,
          preference: preference,
          enabled: enabled,
        );
        if (result.valueOf(preference) != enabled) {
          throw StateError('The requested preference was not confirmed');
        }
        if (!_isDisposed) {
          _notifications = result;
          _notificationsError = null;
        }
      }
    } catch (_) {
      if (!_isDisposed) {
        _preferenceError = currentL10n.settingsSaveError;
        _failedPreferenceChange = (preference: preference, enabled: enabled);
      }
    } finally {
      if (!_isDisposed) {
        _savingPreference = null;
        notifyListeners();
      }
    }
  }

  /// Saves the days of notice. The shown value stays the confirmed one until
  /// the server confirms; a failure keeps it and allows a retry.
  Future<void> updateAdvanceDays(int days) async {
    if (!canUpdateAdvanceDays(days) || days == advanceDays) return;
    _savingAdvanceDays = true;
    _advanceDaysError = null;
    _failedAdvanceDays = null;
    notifyListeners();
    try {
      final result = await repository.updateAdvanceDays(
        userId: userId,
        days: days,
      );
      if (result.advanceDays != days) {
        throw StateError('The requested advance days were not confirmed');
      }
      if (!_isDisposed) {
        _notifications = result;
        _notificationsError = null;
      }
    } catch (_) {
      if (!_isDisposed) {
        _advanceDaysError = currentL10n.settingsSaveError;
        _failedAdvanceDays = days;
      }
    } finally {
      if (!_isDisposed) {
        _savingAdvanceDays = false;
        notifyListeners();
      }
    }
  }

  Future<void> retryAdvanceDays() async {
    final days = _failedAdvanceDays;
    if (days == null || !canRetryAdvanceDays) return;
    await updateAdvanceDays(days);
  }

  /// Repeats the failed intent, without inverting the last confirmed value.
  Future<void> retryPreference() async {
    final change = _failedPreferenceChange;
    if (change == null || !canRetryPreference) return;
    await updatePreference(change.preference, change.enabled);
  }

  /// Applies the theme to the whole app at once and stores it on the device.
  Future<void> changeThemeMode(ThemeMode mode) async {
    if (_isDisposed || _isSigningOut || _isDeletingAccount) return;
    await themeModeController?.setMode(mode);
  }

  void _onThemeModeChanged() {
    if (!_isDisposed) notifyListeners();
  }

  /// Applies the language to the whole app at once (and stores it locally),
  /// then tells the account. A failed sync keeps the new language.
  int _languageRequest = 0;
  Future<void> _languageQueue = Future.value();

  Future<void> changeLanguage(Locale locale) async {
    final controller = localeController;
    if (_isDisposed ||
        controller == null ||
        _savingPreference != null ||
        _savingAdvanceDays ||
        _isSigningOut ||
        _isDeletingAccount ||
        isExportingGoogleCalendar ||
        isUpdatingGoogleCalendarAutoSync) {
      return;
    }
    final request = ++_languageRequest;
    final previousWrite = _languageQueue;
    final completed = Completer<void>();
    _languageQueue = completed.future;
    _languageError = null;
    notifyListeners();
    try {
      await controller.setLocale(locale);
      String? error;
      try {
        await previousWrite;
        if (request != _languageRequest || _isDisposed) return;
        final pending = PendingLanguage();
        await pending.save(userId, locale.languageCode);
        if (request != _languageRequest || _isDisposed) return;
        await repository.updateLanguage(
          userId: userId,
          language: locale.languageCode,
        );
        if (request == _languageRequest) {
          await pending.clearIfMatches(userId, locale.languageCode);
        }
      } catch (_) {
        error = currentL10n.settingsLanguageSyncError;
      }
      // A newer change owns the result; an older one must not overwrite it.
      if (!_isDisposed && request == _languageRequest) _languageError = error;
    } finally {
      completed.complete();
      if (!_isDisposed) notifyListeners();
    }
  }

  Future<void> signOut() async {
    if (_isDisposed || isBusy) return;
    _isSigningOut = true;
    _actionError = null;
    notifyListeners();
    try {
      await onSignOut();
    } catch (_) {
      if (!_isDisposed) {
        _actionError = currentL10n.settingsSignOutError;
      }
    } finally {
      if (!_isDisposed) {
        _isSigningOut = false;
        notifyListeners();
      }
    }
  }

  /// Només es crida després de la confirmació del diàleg. Si va bé, la
  /// sessió es tanca i AuthGate mostra l'inici de sessió; si falla, el compte
  /// es conserva i es pot tornar a provar.
  Future<void> deleteAccount() async {
    final delete = onDeleteAccount;
    if (_isDisposed || isBusy || delete == null) return;
    _isDeletingAccount = true;
    _actionError = null;
    notifyListeners();
    try {
      await delete();
    } catch (_) {
      if (!_isDisposed) {
        _actionError = currentL10n.settingsDeleteAccountError;
      }
    } finally {
      if (!_isDisposed) {
        _isDeletingAccount = false;
        notifyListeners();
      }
    }
  }

  /// Exporta les inscripcions de l'Agenda cap a Google Calendar (#201).
  /// Si falla Google Calendar API, la resta de Configuració continua operativa.
  Future<GoogleCalendarExportOutcome> exportToGoogleCalendar() {
    final exporter = googleCalendarExport;
    if (_isDisposed || exporter == null || _isBusyExceptCalendarExport) {
      return Future.value(const GoogleCalendarExportIgnored());
    }
    return exporter.exportToGoogleCalendar();
  }

  /// Activa o desactiva la sincronització automàtica amb Google Calendar (#375).
  Future<GoogleCalendarExportOutcome> setGoogleCalendarAutoSyncEnabled(
    bool enabled,
  ) {
    final exporter = googleCalendarExport;
    if (_isDisposed || exporter == null || _isBusyExceptCalendarExport) {
      return Future.value(const GoogleCalendarExportIgnored());
    }
    return exporter.setAutoSyncEnabled(enabled);
  }

  void _onGoogleCalendarExportChanged() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    googleCalendarExport?.removeListener(_onGoogleCalendarExportChanged);
    themeModeController?.removeListener(_onThemeModeChanged);
    unawaited(_blockChanges?.cancel());
    super.dispose();
  }
}
