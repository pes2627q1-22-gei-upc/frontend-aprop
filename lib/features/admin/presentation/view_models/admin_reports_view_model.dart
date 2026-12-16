import 'package:flutter/foundation.dart';

import '../../models/admin_report.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_reports_repository.dart';

class AdminReportsViewModel extends ChangeNotifier {
  AdminReportsViewModel({required this._repository, this._isSessionCurrent});

  final AdminReportsRepository _repository;
  final bool Function()? _isSessionCurrent;
  bool _current(int revision) =>
      !_disposed &&
      revision == _revision &&
      (_isSessionCurrent?.call() ?? true);
  AdminReportFilter _filter = const AdminReportFilter();
  List<AdminReport> _reports = const [];
  AdminModerationFailure? _failure;
  int? _nextPage = 0;
  int? _total;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _disposed = false;
  int _revision = 0;

  AdminReportFilter get filter => _filter;
  List<AdminReport> get reports => _reports;
  AdminModerationFailure? get failure => _failure;
  int? get total => _total;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _nextPage != null;

  Future<void> apply(AdminReportFilter filter) async {
    if (!_current(_revision)) return;
    _filter = filter;
    await refresh();
  }

  Future<void> refresh() async {
    if (!_current(_revision)) return;
    final revision = ++_revision;
    _isLoading = true;
    _isLoadingMore = false;
    _reports = const [];
    _total = null;
    _nextPage = 0;
    _failure = null;
    notifyListeners();
    await _read(revision);
  }

  Future<void> loadMore() async {
    if (!_current(_revision) ||
        _isLoading ||
        _isLoadingMore ||
        _nextPage == null) {
      return;
    }
    _isLoadingMore = true;
    _failure = null;
    notifyListeners();
    await _read(_revision);
  }

  Future<void> _read(int revision) async {
    try {
      final page = _nextPage;
      if (page == null) return;
      final result = await _repository.getReports(
        _filter,
        page: page,
        isCurrent: () => _current(revision),
      );
      if (!_current(revision)) return;
      if (result.nextPage != null && result.nextPage! <= page) {
        throw AdminModerationFailure.invalidResponse;
      }
      _nextPage = result.nextPage;
      _total = result.total;
      final ids = _reports.map((user) => user.id).toSet();
      _reports = List.unmodifiable([
        ..._reports,
        ...result.reports.where((user) => ids.add(user.id)),
      ]);
    } catch (error) {
      if (!_current(revision)) return;
      _failure = error is AdminModerationFailure
          ? error
          : AdminModerationFailure.unexpected;
    } finally {
      if (_current(revision)) {
        _isLoading = false;
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    super.dispose();
  }
}
