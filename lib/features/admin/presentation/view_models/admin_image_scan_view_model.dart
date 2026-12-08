import 'package:flutter/foundation.dart';

import '../../models/admin_event.dart';
import '../../models/admin_image_scan.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_image_analyzer.dart';
import '../../repositories/admin_image_scans_repository.dart';

/// One cancellable local analysis at a time; the server alone confirms the flag.
class AdminImageScanViewModel extends ChangeNotifier {
  AdminImageScanViewModel({
    required this._analyzer,
    required this._repository,
    required this.moderatorId,
    bool Function()? isSessionCurrent,
  }) : _session = isSessionCurrent;
  final AdminImageAnalyzer _analyzer;
  final AdminImageScansRepository _repository;
  final String moderatorId;
  final bool Function()? _session;
  AdminImageAnalysis? _task;
  int _revision = 0;
  bool _disposed = false;
  int? _eventId;
  bool _saving = false;
  bool _needsRefresh = false;
  bool get needsRefresh => _needsRefresh;
  AdminImageAnalysisFailure? _analysisFailure;
  AdminModerationFailure? _failure;
  AdminEvent? _confirmed;
  int? get eventId => _eventId;
  bool get isBusy => _eventId != null;
  bool get isSaving => _saving;
  AdminImageAnalysisFailure? get analysisFailure => _analysisFailure;
  AdminModerationFailure? get failure => _failure;
  AdminEvent? get confirmed => _confirmed;
  bool _current(int revision) =>
      !_disposed && _revision == revision && (_session?.call() ?? true);

  Future<bool> scan(AdminEvent event) async {
    if (isBusy || _needsRefresh || !_current(_revision)) return false;
    _analysisFailure = null;
    _failure = null;
    _confirmed = null;
    if (event.isOwn(moderatorId) || event.isWithdrawn) {
      _failure = event.isOwn(moderatorId)
          ? AdminModerationFailure.ownEvent
          : AdminModerationFailure.conflict;
      notifyListeners();
      return false;
    }
    final revision = ++_revision;
    _eventId = event.id;
    _saving = false;
    notifyListeners();
    try {
      final task = _analyzer.start(event.image);
      _task = task;
      final predictions = await task.result;
      if (!_current(revision)) return false;
      if (!AdminImagePrediction.valid(predictions)) {
        throw AdminImageAnalysisFailure.invalidResult;
      }
      _saving = true;
      notifyListeners();
      final saved = await _repository.save(
        event.id,
        event.image,
        predictions,
        isCurrent: () => _current(revision),
      );
      if (!_current(revision)) return false;
      if (saved.id != event.id ||
          saved.image != event.image ||
          saved.imageScanned != true ||
          saved.imageWarning == null) {
        throw AdminModerationFailure.invalidResponse;
      }
      _confirmed = saved;
      return true;
    } catch (error) {
      if (!_current(revision)) return false;
      if (error is AdminImageAnalysisFailure) {
        _analysisFailure = error;
      } else {
        _needsRefresh = _saving;
        _failure = error is AdminModerationFailure
            ? error
            : AdminModerationFailure.unexpected;
      }
      return false;
    } finally {
      if (_current(revision)) {
        _task = null;
        _eventId = null;
        _saving = false;
        notifyListeners();
      }
    }
  }

  void resetAfterRefresh() {
    if (_disposed || isBusy) return;
    _needsRefresh = false;
    _failure = null;
    _analysisFailure = null;
    _confirmed = null;
    notifyListeners();
  }

  void cancel() {
    if (_disposed || _saving) return;
    _revision++;
    _task?.cancel();
    _task = null;
    _eventId = null;
    _analysisFailure = null;
    _failure = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    _task?.cancel();
    super.dispose();
  }
}
