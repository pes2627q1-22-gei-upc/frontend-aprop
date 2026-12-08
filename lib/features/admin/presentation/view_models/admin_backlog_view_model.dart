import 'package:flutter/foundation.dart';

import '../../models/admin_event.dart';
import '../../models/admin_moderation_failure.dart';
import '../../repositories/admin_events_repository.dart';

class AdminBacklogViewModel extends ChangeNotifier {
  AdminBacklogViewModel({required this._repository, this._isSessionCurrent});

  final AdminEventsRepository _repository;
  final bool Function()? _isSessionCurrent;
  bool _current(int revision) =>
      !_disposed &&
      revision == _revision &&
      (_isSessionCurrent?.call() ?? true);
  AdminEventFilter _filter = const AdminEventFilter();
  List<AdminEvent> _events = const [];
  AdminModerationFailure? _failure;
  int? _nextPage = 0;
  int? _total;
  int? _pendingCount;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _disposed = false;
  int _revision = 0;

  AdminEventFilter get filter => _filter;
  List<AdminEvent> get events => _events;
  AdminModerationFailure? get failure => _failure;
  int? get total => _total;
  int? get pendingCount => _pendingCount;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _nextPage != null;

  Future<void> apply(AdminEventFilter filter) async {
    if (!_current(_revision)) return;
    _filter = filter;
    await refresh();
  }

  Future<void> refresh() async {
    if (!_current(_revision)) return;
    final revision = ++_revision;
    _isLoading = true;
    _isLoadingMore = false;
    _events = const [];
    _total = null;
    _pendingCount = null;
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
      // Bound each interaction to five requests. Empty filtered pages are not
      // a global empty state while a server cursor still exists (DP-100).
      for (var scanned = 0; scanned < 5; scanned++) {
        final page = _nextPage;
        if (page == null) break;
        final result = await _repository.getEvents(
          _filter,
          page: page,
          isCurrent: () => _current(revision),
        );
        if (!_current(revision)) return;
        if (result.nextPage != null && result.nextPage! <= page) {
          throw AdminModerationFailure.invalidResponse;
        }
        _nextPage = result.nextPage;
        _pendingCount = result.pendingCount;
        _total = result.total;
        final knownIds = _events.map((event) => event.id).toSet();
        final added = result.events.where((event) => knownIds.add(event.id));
        _events = List.unmodifiable([..._events, ...added]);
        if (result.events.isNotEmpty || result.nextPage == null) break;
      }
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
