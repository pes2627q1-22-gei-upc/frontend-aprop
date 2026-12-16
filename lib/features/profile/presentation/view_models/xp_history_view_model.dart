import 'package:flutter/foundation.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/xp_history.dart';
import '../../repositories/xp_history_repository.dart';

class XpHistoryViewModel extends ChangeNotifier {
  XpHistoryViewModel({required this.userId, required this.repository});

  final String userId;
  final XpHistoryRepository repository;
  static const pageSize = 20;

  List<XpHistoryEntry>? _entries;
  int _total = 0;
  int _nextPage = 0;
  int _revision = 0;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isDisposed = false;
  String? _errorMessage;
  String? _loadMoreError;

  List<XpHistoryEntry>? get entries => _entries;
  int get total => _total;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  String? get loadMoreError => _loadMoreError;
  bool get hasMore => _entries != null && _nextPage * pageSize < _total;

  bool _isCurrent(int revision) => !_isDisposed && revision == _revision;

  Future<void> load() async {
    if (_isDisposed || _isLoading) return;
    final revision = ++_revision;
    _isLoading = true;
    _isLoadingMore = false;
    _errorMessage = null;
    _loadMoreError = null;
    notifyListeners();
    try {
      final page = await repository.getHistory(
        userId: userId,
        pageSize: pageSize,
      );
      if (!_isCurrent(revision)) return;
      _entries = List.unmodifiable(page.items);
      _total = page.total;
      _nextPage = 1;
    } catch (_) {
      if (_isCurrent(revision)) {
        _errorMessage = currentL10n.xpHistoryLoadError;
      }
    } finally {
      if (_isCurrent(revision)) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (_isDisposed || _isLoading || _isLoadingMore || !hasMore) return;
    final revision = _revision;
    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();
    try {
      final page = await repository.getHistory(
        userId: userId,
        pageNum: _nextPage,
        pageSize: pageSize,
      );
      if (!_isCurrent(revision)) return;
      // Offset pages have no stable IDs. If awards changed the total while
      // paging, reload page zero instead of merging two different snapshots.
      if (page.total != _total) {
        _isLoadingMore = false;
        await load();
        return;
      }
      if (page.items.isEmpty) throw StateError('Missing XP history page');
      _entries = List.unmodifiable([..._entries!, ...page.items]);
      _nextPage++;
    } catch (_) {
      if (_isCurrent(revision)) {
        _loadMoreError = currentL10n.xpHistoryMoreError;
      }
    } finally {
      if (_isCurrent(revision)) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _revision++;
    super.dispose();
  }
}
