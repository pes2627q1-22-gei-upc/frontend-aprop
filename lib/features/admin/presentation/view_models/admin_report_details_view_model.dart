import 'package:flutter/foundation.dart';

import '../../models/admin_report.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_reports_repository.dart';

class AdminReportDetailsViewModel extends ChangeNotifier {
  AdminReportDetailsViewModel({
    required this._repository,
    required this.reportId,
    required this.moderatorId,
    this._isSessionCurrent,
    this._onInvalidated,
  });
  final AdminReportsRepository _repository;
  final int reportId;
  final String moderatorId;
  final bool Function()? _isSessionCurrent;

  /// Session-owned cache invalidation, not a result rendered by this disposed view.
  /// A committed/ambiguous POST must refresh its owner even after its route closes.
  final VoidCallback? _onInvalidated;
  AdminReport? _report;
  AdminReportResult? _result;
  AdminModerationFailure? _failure;
  bool _isLoading = false,
      _isSaving = false,
      _mustReload = false,
      _needsReconciliation = false,
      _disposed = false;
  int _revision = 0, _changeVersion = 0;
  bool _current(int revision) =>
      !_disposed &&
      revision == _revision &&
      (_isSessionCurrent?.call() ?? true);
  AdminReport? get report => _report;
  AdminReportResult? get result => _result;
  AdminModerationFailure? get failure => _failure;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  int get changeVersion => _changeVersion;
  bool get canResolve =>
      _current(_revision) &&
      !_isLoading &&
      !_isSaving &&
      !_mustReload &&
      (_report?.canResolve(moderatorId) ?? false);
  Future<void> load() async {
    if (!_current(_revision) || _isLoading || _isSaving) return;
    final revision = ++_revision;
    _isLoading = true;
    _failure = null;
    notifyListeners();
    try {
      final report = await _repository.getReport(
        reportId,
        isCurrent: () => _current(revision),
      );
      if (!_current(revision)) return;
      _report = report;
      _mustReload = false;
      if (_needsReconciliation) {
        _needsReconciliation = false;
        _changeVersion++;
        _onInvalidated?.call();
      }
    } catch (error) {
      if (_current(revision)) {
        _failure = _typed(error);
        _mustReload = true;
      }
    } finally {
      if (_current(revision)) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> resolve(AdminReportDecision decision, String resolution) async {
    if (!canResolve) return false;
    final reason = resolution.trim();
    if (reason.isEmpty || reason.runes.length > 1000) {
      _failure = AdminModerationFailure.invalidInput;
      notifyListeners();
      return false;
    }
    final original = _report!;
    final revision = ++_revision;
    _isSaving = true;
    _failure = null;
    _result = null;
    _needsReconciliation = true;
    notifyListeners();
    try {
      final result = await _repository.resolve(
        original,
        moderatorId: moderatorId,
        decision: decision,
        resolution: reason,
        isCurrent: () => _current(revision),
      );
      if (!_current(revision)) return false;
      _report = result.report;
      _result = result;
      _needsReconciliation = false;
      _changeVersion++;
      return true;
    } catch (error) {
      if (_current(revision)) {
        _failure = _typed(error);
        _mustReload = true;
      }
      return false;
    } finally {
      if (_current(revision)) {
        _isSaving = false;
        notifyListeners();
      }
      if ((_isSessionCurrent?.call() ?? true) &&
          _failure?.rejectsAccess != true) {
        _onInvalidated?.call();
      }
    }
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
