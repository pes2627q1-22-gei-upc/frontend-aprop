import 'package:flutter/foundation.dart';

import '../../models/admin_event.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_events_repository.dart';

class AdminEventDetailsViewModel extends ChangeNotifier {
  AdminEventDetailsViewModel({
    required this._repository,
    required this.eventId,
    required this.moderatorId,
    this._isSessionCurrent,
  });

  final AdminEventsRepository _repository;
  final bool Function()? _isSessionCurrent;
  bool _current(int revision) =>
      !_disposed &&
      revision == _revision &&
      (_isSessionCurrent?.call() ?? true);
  final int eventId;
  final String moderatorId;
  AdminEventDetail? _detail;
  AdminModerationFailure? _failure;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _mustReload = false;
  bool _reportsCurrent = true;
  bool _disposed = false;
  int _revision = 0;

  AdminEventDetail? get detail => _detail;
  AdminModerationFailure? get failure => _failure;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get reportsCurrent => _reportsCurrent;
  bool get canWithdraw =>
      _current(_revision) &&
      !_isLoading &&
      !_isSaving &&
      !_mustReload &&
      _detail != null &&
      !_detail!.event.isWithdrawn &&
      !_detail!.event.isOwn(moderatorId);
  bool get canApprove =>
      canWithdraw && _detail!.event.reviewStatus == AdminReviewStatus.pending;

  Future<void> load() async {
    if (!_current(_revision) || _isSaving || _isLoading) return;
    final revision = ++_revision;
    _isLoading = true;
    _failure = null;
    notifyListeners();
    try {
      final result = await _repository.getEvent(
        eventId,
        isCurrent: () => _current(revision),
      );
      if (!_current(revision)) return;
      _detail = result;
      _reportsCurrent = true;
      _mustReload = false;
    } catch (error) {
      if (!_current(revision)) return;
      _mustReload = true;
      _failure = _typed(error);
    } finally {
      if (_current(revision)) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> approve() async {
    if (!canApprove) return false;
    return _save(
      (isCurrent) => _repository.approve(eventId, isCurrent: isCurrent),
    );
  }

  Future<bool> withdraw(String reason) async {
    if (!canWithdraw) return false;
    if (reason.trim().isEmpty || reason.trim().runes.length > 1000) {
      _failure = AdminModerationFailure.invalidInput;
      notifyListeners();
      return false;
    }
    return _save(
      (isCurrent) => _repository.withdraw(
        eventId,
        reason: reason.trim(),
        isCurrent: isCurrent,
      ),
    );
  }

  Future<bool> _save(
    Future<AdminEvent> Function(bool Function() isCurrent) operation,
  ) async {
    _isSaving = true;
    _failure = null;
    final revision = ++_revision;
    notifyListeners();
    var confirmed = false;
    try {
      final event = await operation(() => _current(revision));
      if (!_current(revision)) return false;
      confirmed = true;
      _detail = AdminEventDetail(event: event, reports: const []);
      _reportsCurrent = false;
      // Refresh reports after the confirmed write. A failed follow-up read
      // never turns a successful mutation into a retry of the POST.
      notifyListeners();
      final refreshed = await _repository.getEvent(
        eventId,
        isCurrent: () => _current(revision),
      );
      if (!_current(revision)) return false;
      _detail = refreshed;
      _reportsCurrent = true;
    } catch (error) {
      if (!_current(revision)) return false;
      _failure = _typed(error);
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
