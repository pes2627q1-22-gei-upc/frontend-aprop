import 'package:flutter/foundation.dart';

import '../../models/admin_moderation_failure.dart';
import '../../models/admin_user.dart';
import '../../repositories/admin_users_repository.dart';

class AdminUserDetailsViewModel extends ChangeNotifier {
  AdminUserDetailsViewModel({
    required this._repository,
    required this.userId,
    required this.moderatorId,
    this._isSessionCurrent,
  });
  final AdminUsersRepository _repository;
  final String userId;
  final String moderatorId;
  final bool Function()? _isSessionCurrent;
  AdminUserDetail? _detail;
  AdminUserActionResult? _result;
  AdminModerationFailure? _failure;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _mustReload = false;
  bool _relatedCurrent = true;
  bool _disposed = false;
  int _revision = 0;
  int _changeVersion = 0;
  bool _needsReconciliation = false;
  bool _current(int revision) =>
      !_disposed &&
      revision == _revision &&
      (_isSessionCurrent?.call() ?? true);

  /// Changes confirmed by a write or by a read after an ambiguous write.
  int get changeVersion => _changeVersion;
  AdminUserDetail? get detail => _detail;
  AdminUserActionResult? get result => _result;
  AdminModerationFailure? get failure => _failure;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get relatedCurrent => _relatedCurrent;
  bool get _canChange =>
      _current(_revision) &&
      !_isLoading &&
      !_isSaving &&
      !_mustReload &&
      _detail != null &&
      !_detail!.user.isSelf(moderatorId);
  bool get canDeactivate =>
      _canChange &&
      !_detail!.user.isAdmin &&
      _detail!.user.state == AdminAccountState.active;
  bool get canReactivate =>
      _canChange && _detail!.user.state == AdminAccountState.deactivated;

  Future<void> load() async {
    if (!_current(_revision) || _isLoading || _isSaving) return;
    final revision = ++_revision;
    _isLoading = true;
    _failure = null;
    _result = null;
    notifyListeners();
    try {
      final detail = await _repository.getUser(
        userId,
        isCurrent: () => _current(revision),
      );
      if (!_current(revision)) return;
      _detail = detail;
      _relatedCurrent = true;
      _mustReload = false;
      if (_needsReconciliation) {
        _needsReconciliation = false;
        _changeVersion++;
      }
    } catch (error) {
      if (!_current(revision)) return;
      _failure = _typed(error);
      _mustReload = true;
    } finally {
      if (_current(revision)) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> deactivate(String reason) async {
    if (!canDeactivate) return false;
    final trimmed = reason.trim();
    if (trimmed.isEmpty || trimmed.runes.length > 1000) {
      _failure = AdminModerationFailure.invalidInput;
      notifyListeners();
      return false;
    }
    return _save(
      (current) =>
          _repository.deactivate(userId, reason: trimmed, isCurrent: current),
    );
  }

  Future<bool> reactivate() async {
    if (!canReactivate) return false;
    return _save(
      (current) => _repository.reactivate(userId, isCurrent: current),
    );
  }

  Future<bool> _save(
    Future<AdminUserActionResult> Function(bool Function()) operation,
  ) async {
    final revision = ++_revision;
    _isSaving = true;
    _failure = null;
    _result = null;
    notifyListeners();
    var confirmed = false;
    _needsReconciliation = true;
    try {
      final result = await operation(() => _current(revision));
      if (!_current(revision)) return false;
      confirmed = true;
      _needsReconciliation = false;
      _changeVersion++;
      _result = result;
      _detail = AdminUserDetail(
        user: result.user,
        events: const [],
        reports: const [],
      );
      _relatedCurrent = false;
      notifyListeners();
      // The write is already confirmed. A failed refresh must never repeat it.
      final detail = await _repository.getUser(
        userId,
        isCurrent: () => _current(revision),
      );
      if (!_current(revision)) return false;
      _detail = detail;
      _relatedCurrent = true;
    } catch (error) {
      if (!_current(revision)) return false;
      _failure = _typed(error);
      // A network/protocol failure can occur after the server committed. Require
      // an explicit read before exposing another moderation action.
      _mustReload = true;
    } finally {
      if (_current(revision)) {
        _isSaving = false;
        notifyListeners();
      }
    }
    return confirmed;
  }

  AdminModerationFailure _typed(Object error) => error is AdminModerationFailure
      ? error
      : AdminModerationFailure.unexpected;
  @override
  void dispose() {
    _disposed = true;
    _revision++;
    super.dispose();
  }
}
