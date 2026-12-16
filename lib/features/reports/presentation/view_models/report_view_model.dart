import 'package:flutter/foundation.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/report_target.dart';
import '../../repositories/report_repository.dart';

class ReportViewModel extends ChangeNotifier {
  ReportViewModel({
    required this.target,
    required this.accountId,
    required this._repository,
  });
  final ReportTarget target;
  final String accountId;
  final ReportRepository _repository;
  String _reason = '';
  ReportFailureKind? _failure;
  bool _isSubmitting = false;
  bool _submitted = false;
  bool _disposed = false;

  String get reason => _reason;
  bool get isSubmitting => _isSubmitting;
  bool get submitted => _submitted;
  bool get alreadyPending => _failure == ReportFailureKind.alreadyPending;
  bool get canSubmit =>
      !_disposed &&
      !_isSubmitting &&
      !_submitted &&
      !alreadyPending &&
      validReportReason(_reason);
  String? get reasonError => _reason.trim().runes.length > reportReasonLimit
      ? currentL10n.reportReasonTooLong
      : null;
  String? get errorMessage => switch (_failure) {
    null => null,
    ReportFailureKind.alreadyPending => currentL10n.reportAlreadyPending,
    ReportFailureKind.notFound => currentL10n.reportTargetMissing,
    ReportFailureKind.notAllowed => currentL10n.reportNotAllowed,
    ReportFailureKind.invalidReason => currentL10n.reportReasonInvalid,
    ReportFailureKind.unauthenticated => currentL10n.reportSessionExpired,
    ReportFailureKind.uncertain => currentL10n.reportUncertain,
  };

  void setReason(String value) {
    if (_disposed ||
        _isSubmitting ||
        _submitted ||
        alreadyPending ||
        value == _reason) {
      return;
    }
    _reason = value;
    _failure = null;
    notifyListeners();
  }

  Future<bool> submit() async {
    if (!canSubmit) return false;
    _isSubmitting = true;
    _failure = null;
    notifyListeners();
    try {
      await _repository.submit(
        accountId: accountId,
        target: target,
        reason: _reason.trim(),
      );
      if (_disposed) return false;
      _submitted = true;
      _reason = '';
      return true;
    } on ReportFailure catch (error) {
      if (!_disposed) _failure = error.kind;
      return false;
    } catch (_) {
      if (!_disposed) _failure = ReportFailureKind.uncertain;
      return false;
    } finally {
      if (!_disposed) {
        _isSubmitting = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
