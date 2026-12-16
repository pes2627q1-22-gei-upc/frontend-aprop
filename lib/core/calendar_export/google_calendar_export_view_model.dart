import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../l10n/app_localizations.dart';
import 'google_calendar_export.dart';
import 'google_calendar_export_repository.dart';

/// Coordinates manual export and automatic enrolment/unenrolment sync with
/// Google Calendar.
// TODO(DP-113): Automatic sync state is persisted locally per account until the
// backend supports offline Google Calendar synchronization on `develop`.
class GoogleCalendarExportViewModel extends ChangeNotifier {
  GoogleCalendarExportViewModel({
    required this.repository,
    this.userId = '',
    this.linkStorage,
  });

  final GoogleCalendarExportRepository repository;
  final String userId;
  final GoogleCalendarLinkStorage? linkStorage;

  bool _isExporting = false;
  bool _isUpdatingAutoSync = false;
  bool _isAutoSyncEnabled = false;
  bool _needsReauthorization = false;
  bool _isDisposed = false;
  int _linkStateVersion = 0;
  final Map<String, Future<void>> _syncQueues = {};

  bool get isExporting => _isExporting;
  bool get isAutoSyncEnabled => _isAutoSyncEnabled;
  bool get isUpdatingAutoSync => _isUpdatingAutoSync;
  bool get needsReauthorization => _needsReauthorization;
  bool get isBusy => _isExporting || _isUpdatingAutoSync;

  /// Loads the persisted per-account automatic sync preference, if available.
  Future<void> loadLinkState() async {
    final storage = linkStorage;
    if (_isDisposed || storage == null || userId.isEmpty) return;
    final version = _linkStateVersion;
    final stored = await storage.loadAutoSyncEnabled(userId);
    if (_isDisposed || version != _linkStateVersion || stored == null) return;
    _isAutoSyncEnabled = stored;
    notifyListeners();
  }

  /// Requests OAuth consent if needed and exports pending enrollments to
  /// Google Calendar. Prevents overlapping runs and ignores late results after
  /// disposal.
  ///
  /// Manual export never enables automatic sync implicitly; linking is an
  /// explicit user action via [setAutoSyncEnabled].
  Future<GoogleCalendarExportOutcome> exportToGoogleCalendar() async {
    if (_isDisposed || isBusy) {
      return const GoogleCalendarExportIgnored();
    }

    _isExporting = true;
    notifyListeners();

    try {
      final result = await repository.exportAgenda();
      if (_isDisposed) return const GoogleCalendarExportIgnored();
      if (result == null) return const GoogleCalendarExportCancelled();
      _needsReauthorization = false;
      return GoogleCalendarExportSuccess(result);
    } on GoogleCalendarExportException catch (error) {
      if (_isDisposed) return const GoogleCalendarExportIgnored();
      if (_isAutoSyncEnabled &&
          error.code == GoogleCalendarExportErrorCode.unauthorized) {
        _needsReauthorization = true;
      }
      return GoogleCalendarExportFailure(error.code);
    } catch (_) {
      if (_isDisposed) return const GoogleCalendarExportIgnored();
      return const GoogleCalendarExportFailure(
        GoogleCalendarExportErrorCode.unexpected,
      );
    } finally {
      _isExporting = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  /// Enables or disables automatic Google Calendar sync for this account.
  ///
  /// Enabling requests interactive OAuth consent and exports pending agenda
  /// plans before turning automatic sync on. If consent is cancelled or fails,
  /// the switch remains off.
  Future<GoogleCalendarExportOutcome> setAutoSyncEnabled(bool enabled) async {
    if (_isDisposed || isBusy) {
      return const GoogleCalendarExportIgnored();
    }
    if (enabled == _isAutoSyncEnabled && !(enabled && _needsReauthorization)) {
      return const GoogleCalendarExportIgnored();
    }

    if (!enabled) {
      _linkStateVersion++;
      _isAutoSyncEnabled = false;
      _needsReauthorization = false;
      await _saveLinkState(false);
      if (_isDisposed) return const GoogleCalendarExportIgnored();
      notifyListeners();
      return const GoogleCalendarAutoSyncDisabled();
    }

    _isUpdatingAutoSync = true;
    notifyListeners();

    try {
      final result = await repository.exportAgenda();
      if (_isDisposed) return const GoogleCalendarExportIgnored();
      if (result == null) return const GoogleCalendarExportCancelled();
      _linkStateVersion++;
      _isAutoSyncEnabled = true;
      _needsReauthorization = false;
      await _saveLinkState(true);
      if (_isDisposed) return const GoogleCalendarExportIgnored();
      return GoogleCalendarExportSuccess(result);
    } on GoogleCalendarExportException catch (error) {
      if (_isDisposed) return const GoogleCalendarExportIgnored();
      if (_isAutoSyncEnabled &&
          error.code == GoogleCalendarExportErrorCode.unauthorized) {
        _needsReauthorization = true;
      }
      return GoogleCalendarExportFailure(error.code);
    } catch (_) {
      if (_isDisposed) return const GoogleCalendarExportIgnored();
      return const GoogleCalendarExportFailure(
        GoogleCalendarExportErrorCode.unexpected,
      );
    } finally {
      _isUpdatingAutoSync = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  /// Silently creates or updates a single event in Google Calendar after an
  /// enrolment is confirmed, when automatic sync is enabled.
  ///
  /// Operations for the same [GoogleCalendarEventData.activityId] are
  /// serialized so rapid enrol/unenrol sequences stay ordered. Failures are
  /// handled non-blockingly and never disrupt the enrolment itself.
  Future<bool> syncEnrolledEvent(GoogleCalendarEventData event) {
    if (_isDisposed || !_isAutoSyncEnabled) {
      return Future.value(false);
    }
    return _enqueueActivitySync(
      event.activityId,
      () => repository.syncEnrolledEvent(event),
    );
  }

  /// Silently removes an activity's event from Google Calendar after an
  /// unenrolment is confirmed, when automatic sync is enabled.
  Future<bool> syncUnenrolledEvent({
    required String userId,
    required String activityId,
  }) {
    if (_isDisposed || !_isAutoSyncEnabled) {
      return Future.value(false);
    }
    return _enqueueActivitySync(
      activityId,
      () => repository.removeUnenrolledEvent(
        userId: userId,
        activityId: activityId,
      ),
    );
  }

  Future<bool> _enqueueActivitySync(
    String activityId,
    Future<bool> Function() action,
  ) {
    final previous = _syncQueues[activityId] ?? Future<void>.value();
    final completer = Completer<bool>();
    final next = previous.whenComplete(() async {
      if (_isDisposed || !_isAutoSyncEnabled) {
        completer.complete(false);
        return;
      }
      var synced = false;
      try {
        synced = await action();
        if (!_isDisposed) {
          _needsReauthorization = !synced;
        }
      } on GoogleCalendarExportException catch (error) {
        if (!_isDisposed &&
            error.code == GoogleCalendarExportErrorCode.unauthorized) {
          _needsReauthorization = true;
        }
      } catch (_) {
        // Automatic sync must never break enrollment or unenrollment.
      } finally {
        if (!_isDisposed) notifyListeners();
        completer.complete(synced);
      }
    });
    _syncQueues[activityId] = next;
    unawaited(
      next.whenComplete(() {
        if (identical(_syncQueues[activityId], next)) {
          _syncQueues.remove(activityId);
        }
      }),
    );
    return completer.future;
  }

  Future<void> _saveLinkState(bool enabled) async {
    final storage = linkStorage;
    if (storage == null || userId.isEmpty) return;
    try {
      await storage.saveAutoSyncEnabled(userId, enabled);
    } catch (_) {
      // Never hide a confirmed export/toggle if local storage fails.
    }
  }

  /// Formats a user-facing non-blocking message for [outcome].
  ///
  /// When some plans fail, the message is a warning that includes the exported,
  /// skipped and failed counts.
  static String? formatMessage(
    AppLocalizations l10n,
    GoogleCalendarExportOutcome outcome,
  ) => switch (outcome) {
    GoogleCalendarExportIgnored() => null,
    GoogleCalendarAutoSyncDisabled() => l10n.googleCalendarAutoSyncDisabled,
    GoogleCalendarExportCancelled() => l10n.googleCalendarExportCancelled,
    GoogleCalendarExportSuccess(:final result) =>
      result.failed > 0
          ? l10n.googleCalendarExportPartialFailure(
              result.failed,
              result.exported,
              result.skipped,
            )
          : switch ((result.exported, result.skipped)) {
              (0, 0) => l10n.googleCalendarExportEmpty,
              (0, final skipped) => l10n.googleCalendarExportAllSkipped(
                skipped,
              ),
              (final exported, 0) => l10n.googleCalendarExportSuccess(exported),
              (final exported, final skipped) =>
                l10n.googleCalendarExportSuccessWithSkipped(
                  exported,
                  l10n.googleCalendarExportSkippedCount(skipped),
                ),
            },
    GoogleCalendarExportFailure(:final code) => switch (code) {
      GoogleCalendarExportErrorCode.invalidRequest =>
        l10n.googleCalendarExportInvalidRequest,
      GoogleCalendarExportErrorCode.unauthorized =>
        l10n.googleCalendarExportUnauthorized,
      GoogleCalendarExportErrorCode.sessionExpired =>
        l10n.googleCalendarExportSessionExpired,
      GoogleCalendarExportErrorCode.googleUnavailable =>
        l10n.googleCalendarExportGoogleUnavailable,
      GoogleCalendarExportErrorCode.network =>
        l10n.googleCalendarExportNetworkError,
      GoogleCalendarExportErrorCode.authorizationFailed =>
        l10n.googleCalendarExportAuthError,
      GoogleCalendarExportErrorCode.unavailable =>
        l10n.googleCalendarExportUnavailable,
      GoogleCalendarExportErrorCode.unexpected =>
        l10n.googleCalendarExportUnexpectedError,
    },
  };

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
