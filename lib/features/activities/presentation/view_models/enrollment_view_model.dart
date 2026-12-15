import '../../models/activity.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../repositories/enrollment_repository.dart';
import '../../../../core/l10n/locale_controller.dart';

/// How long a plan removed from a list can still be recovered with «Desfer».
const unenrollUndoDelay = Duration(seconds: 5);

/// One presentation state per signed-in user, shared by list and details.
class EnrollmentViewModel extends ChangeNotifier {
  EnrollmentViewModel({
    required this.userId,
    required this._repository,
    this.onEnrolled,
    this.onUnenrolled,
  });

  final String userId;
  final EnrollmentRepository _repository;

  /// Optional non-blocking hook called after an enrolment is confirmed.
  final Future<void> Function(String activityId)? onEnrolled;

  /// Optional non-blocking hook called after an unenrolment is confirmed.
  final Future<void> Function(String activityId)? onUnenrolled;
  StreamSubscription<Set<String>>? _subscription;
  Set<String> _enrolledActivityIds = const {};
  final Set<String> _pendingActivityIds = {};
  final Set<String> _unenrollingActivityIds = {};

  /// Confirmed terminal states learned from details, received notice context
  /// or a signup refusal. Signup IDs remain independent and are not deleted.
  final Map<String, ActivityState> _terminalStates = {};
  final Map<String, String> _errors = {};
  final Map<String, String> _unenrollErrors = {};

  /// Plans removed with [unenrollLater]: they already look removed, but the
  /// backend is only told when the timer ends. The timer is no longer active
  /// while that request is being sent.
  final Map<String, Timer> _deferredUnenrolls = {};
  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _isDisposed = false;
  int _subscriptionVersion = 0;
  String? _loadError;

  Set<String> get enrolledActivityIds => _deferredUnenrolls.isEmpty
      ? _enrolledActivityIds
      : Set.unmodifiable(
          _enrolledActivityIds.where((id) => !isUnenrollDeferred(id)),
        );
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get loadError => _loadError;
  bool isEnrolled(String id) =>
      _enrolledActivityIds.contains(id) && !isUnenrollDeferred(id);

  /// True from [unenrollLater] until the backend has answered.
  bool isUnenrollDeferred(String id) => _deferredUnenrolls.containsKey(id);
  bool isEnrolling(String id) => _pendingActivityIds.contains(id);
  bool isUnenrolling(String id) => _unenrollingActivityIds.contains(id);
  String? errorFor(String id) => _errors[id] ?? _unenrollErrors[id];

  /// Cancel·lada per qui l'ha creada: ja no s'hi pot apuntar ningú.
  bool isCancelled(String id) => _terminalStates[id] == ActivityState.cancelled;
  bool isWithdrawn(String id) => _terminalStates[id] == ActivityState.withdrawn;
  bool isUnavailable(String id) => _terminalStates.containsKey(id);
  Set<String> get withdrawnActivityIds => Set.unmodifiable(
    _terminalStates.entries
        .where((e) => e.value == ActivityState.withdrawn)
        .map((e) => e.key),
  );

  ActivityState stateFor(
    String id, {
    ActivityState fallback = ActivityState.active,
  }) {
    if (isWithdrawn(id) || fallback == ActivityState.withdrawn) {
      return ActivityState.withdrawn;
    }
    if (isCancelled(id) || fallback == ActivityState.cancelled) {
      return ActivityState.cancelled;
    }
    return ActivityState.active;
  }

  void markWithdrawn(String id) => _markState(id, ActivityState.withdrawn);

  void _markState(String id, ActivityState state) {
    if (_isDisposed ||
        _terminalStates[id] == state ||
        (isWithdrawn(id) && state == ActivityState.cancelled)) {
      return;
    }
    _terminalStates[id] = state;
    // Keep the confirmed signup/history; a pending removal is not a request
    // to change enrollment once the activity has become unavailable.
    _deferredUnenrolls.remove(id)?.cancel();
    notifyListeners();
  }

  /// Marca l'activitat com a cancel·lada a totes les pantalles.
  void markCancelled(String id) {
    _markState(id, ActivityState.cancelled);
  }

  Future<void> load() async {
    if (_isDisposed || _isLoading) return;
    final version = ++_subscriptionVersion;
    _isLoading = true;
    _loadError = null;
    notifyListeners();

    try {
      await _subscription?.cancel();
      if (_isDisposed || version != _subscriptionVersion) return;
      _subscription = _repository
          .watchEnrolledActivityIds(userId)
          .listen(
            (ids) {
              if (_isDisposed || version != _subscriptionVersion) return;
              _enrolledActivityIds = Set.unmodifiable(ids);
              _hasLoaded = true;
              _isLoading = false;
              _loadError = null;
              // Each error stops applying once the plan reaches the state the
              // failed action wanted.
              _errors.removeWhere((id, _) => ids.contains(id));
              _unenrollErrors.removeWhere((id, _) => !ids.contains(id));
              notifyListeners();
            },
            onError: (Object error, StackTrace stackTrace) =>
                _onReadError(version),
            onDone: () => _onReadError(version),
          );
    } catch (_) {
      _onReadError(version);
    }
  }

  void _onReadError(int version) {
    if (_isDisposed || version != _subscriptionVersion) return;
    _isLoading = false;
    _loadError = currentL10n.enrollLoadError;
    notifyListeners();
  }

  Future<void> enroll(
    String activityId, {
    ActivityState state = ActivityState.active,
  }) async {
    if (_isDisposed ||
        stateFor(activityId, fallback: state) != ActivityState.active) {
      return;
    }
    // Joining again while «Desfer» is still possible is the same as undoing:
    // the backend never heard about the removal.
    if (isUnenrollDeferred(activityId)) {
      undoUnenroll(activityId);
      return;
    }
    if (_isDisposed ||
        isUnavailable(activityId) ||
        !_hasLoaded ||
        _isLoading ||
        _loadError != null ||
        isEnrolled(activityId) ||
        isEnrolling(activityId) ||
        isUnenrolling(activityId)) {
      return;
    }

    _pendingActivityIds.add(activityId);
    _errors.remove(activityId);
    notifyListeners();
    try {
      await _repository.enroll(userId: userId, activityId: activityId);
      if (_isDisposed) return;
      _enrolledActivityIds = Set.unmodifiable({
        ..._enrolledActivityIds,
        activityId,
      });
      _errors.remove(activityId);
      unawaited(_notifyEnrolled(activityId));
    } on ActivityWithdrawnFailure {
      if (_isDisposed) return;
      _markState(activityId, ActivityState.withdrawn);
    } on ActivityCancelledFailure {
      // Cancel·lada mentre es mirava: totes les pantalles la marquen.
      if (_isDisposed) return;
      _markState(activityId, ActivityState.cancelled);
    } catch (_) {
      if (_isDisposed) return;
      _errors[activityId] = currentL10n.enrollSignUpError;
    } finally {
      if (!_isDisposed) {
        _pendingActivityIds.remove(activityId);
        notifyListeners();
      }
    }
  }

  /// Removes a confirmed plan. The screen asks the user first, so an
  /// accidental tap does not remove it.
  Future<void> unenroll(String activityId) async {
    if (!_canUnenroll(activityId)) return;

    _unenrollingActivityIds.add(activityId);
    _unenrollErrors.remove(activityId);
    notifyListeners();
    try {
      await _sendUnenroll(activityId);
    } finally {
      if (!_isDisposed) {
        _unenrollingActivityIds.remove(activityId);
        notifyListeners();
      }
    }
  }

  /// Removes a plan from the lists at once, without asking, and tells the
  /// backend after [delay] unless [undoUnenroll] is called first.
  void unenrollLater(String activityId, {Duration delay = unenrollUndoDelay}) {
    if (!_canUnenroll(activityId)) return;

    _unenrollErrors.remove(activityId);
    _deferredUnenrolls[activityId] = Timer(delay, () async {
      try {
        await _sendUnenroll(activityId);
      } finally {
        if (!_isDisposed) {
          _deferredUnenrolls.remove(activityId);
          notifyListeners();
        }
      }
    });
    notifyListeners();
  }

  /// Keeps a plan removed with [unenrollLater]. Too late once the request has
  /// been sent.
  void undoUnenroll(String activityId) {
    final timer = _deferredUnenrolls[activityId];
    if (_isDisposed || timer == null || !timer.isActive) return;
    timer.cancel();
    _deferredUnenrolls.remove(activityId);
    notifyListeners();
  }

  bool _canUnenroll(String activityId) =>
      !_isDisposed &&
      _hasLoaded &&
      !_isLoading &&
      !isUnavailable(activityId) &&
      _loadError == null &&
      isEnrolled(activityId) &&
      !isEnrolling(activityId) &&
      !isUnenrolling(activityId);

  Future<void> _sendUnenroll(String activityId) async {
    try {
      await _repository.unenroll(userId: userId, activityId: activityId);
      if (_isDisposed) return;
      _enrolledActivityIds = Set.unmodifiable(
        _enrolledActivityIds.where((id) => id != activityId),
      );
      unawaited(_notifyUnenrolled(activityId));
    } catch (_) {
      if (_isDisposed) return;
      _unenrollErrors[activityId] = currentL10n.enrollLeaveError;
    }
  }

  Future<void> _notifyEnrolled(String activityId) async {
    final callback = onEnrolled;
    if (callback == null) return;
    try {
      await callback(activityId);
    } catch (_) {
      // Side effects (such as automatic calendar sync) must never disrupt
      // confirmed enrolments.
    }
  }

  Future<void> _notifyUnenrolled(String activityId) async {
    final callback = onUnenrolled;
    if (callback == null) return;
    try {
      await callback(activityId);
    } catch (_) {
      // Side effects (such as automatic calendar sync) must never disrupt
      // confirmed unenrolments.
    }
  }

  @override
  void dispose() {
    // Removals still waiting for «Desfer» go ahead: the user already saw the
    // plan disappear (for example, before signing out).
    for (final MapEntry(key: activityId, value: timer)
        in _deferredUnenrolls.entries) {
      if (!timer.isActive) continue;
      timer.cancel();
      unawaited(
        _repository
            .unenroll(userId: userId, activityId: activityId)
            .then((_) => _notifyUnenrolled(activityId))
            .catchError((Object _) {}),
      );
    }
    _isDisposed = true;
    _subscriptionVersion++;
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
