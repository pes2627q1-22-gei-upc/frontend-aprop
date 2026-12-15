import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/app_notification.dart';
import '../../repositories/notification_repository.dart';
import '../../../profile/models/received_friend_request.dart';
import '../../../profile/repositories/friendship_repository.dart';
import '../../../../core/l10n/locale_controller.dart';

/// Inbox state for a single signed-in account. Contains no navigation/widgets.
class NotificationsViewModel extends ChangeNotifier {
  NotificationsViewModel({
    required this.userId,
    required this._repository,
    DateTime Function()? now,
    this.friendshipRepository,
  }) : _now = now ?? DateTime.now {
    _friendChanges = friendshipRepository?.watchChanges(userId).listen((
      change,
    ) {
      if (_isDisposed) return;
      for (final notice in _notifications.where(
        (n) => n.requestId == change.request.id,
      )) {
        _responseErrors.remove(notice.id);
      }
      _replaceWhere(
        (n) => n.requestId == change.request.id,
        (n) => n.resolveRequest(change.status, markRead: false),
      );
      notifyListeners();
    });
    _blockChanges = friendshipRepository?.watchBlocks(userId).listen((_) {
      if (_isDisposed) return;
      _notifications = List.unmodifiable(_notifications.map(_reconcile));
      notifyListeners();
    });
  }
  final FriendshipRepository? friendshipRepository;
  StreamSubscription<FriendRequestResolution>? _friendChanges;
  StreamSubscription<void>? _blockChanges;
  bool isPersonBlocked(String? id) =>
      id != null && friendshipRepository?.isBlocked(userId, id) == true;

  AppNotification _reconcile(AppNotification notice) {
    final resolution = friendshipRepository
        ?.resolutions(userId)
        .where((r) => r.request.id == notice.requestId)
        .firstOrNull;
    return resolution == null
        ? notice
        : notice.resolveRequest(resolution.status, markRead: false);
  }

  final String userId;
  final NotificationRepository _repository;
  final DateTime Function() _now;
  List<AppNotification> _notifications = const [];
  NotificationCategory? _filter;
  final Set<String> _reading = {};
  final Set<String> _responding = {};
  final Map<String, String> _errors = {};
  final Map<String, String> _responseErrors = {};
  bool _isLoading = false;
  bool _isMarkingAll = false;
  String? _markAllError;
  bool _hasLoaded = false;
  bool _isDisposed = false;
  String? _errorMessage;

  List<AppNotification> get notifications => _notifications;
  List<AppNotification> get visibleNotifications => List.unmodifiable(
    _notifications.where((n) => _filter == null || n.category == _filter),
  );
  NotificationCategory? get filter => _filter;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;
  DateTime get today {
    final now = _now().toLocal();
    return DateTime(now.year, now.month, now.day);
  }

  /// Whether the visible list has notices that can be marked as read.
  bool get hasUnreadVisible =>
      visibleNotifications.any((n) => !n.isRead && !_reading.contains(n.id));
  bool get isMarkingAll => _isMarkingAll;
  String? get markAllError => _markAllError;

  bool isReading(String id) => _reading.contains(id);
  bool isResponding(String requestId) => _responding.contains(requestId);
  String? errorFor(String id) => _responseErrors[id] ?? _errors[id];

  void selectFilter(NotificationCategory? category) {
    if (_isDisposed || category == _filter) return;
    _filter = category;
    notifyListeners();
  }

  Future<void> load() async {
    // A refresh cannot overwrite a concurrent read/response confirmation.
    if (_isDisposed ||
        _isLoading ||
        _reading.isNotEmpty ||
        _responding.isNotEmpty) {
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _repository.getNotifications(userId);
      if (_isDisposed) return;
      final now = _now();
      final received =
          result
              .map(_reconcile)
              .where((n) => !n.receivedAt.isAfter(now))
              .toList()
            ..sort((a, b) {
              final time = b.receivedAt.compareTo(a.receivedAt);
              return time == 0 ? a.id.compareTo(b.id) : time;
            });
      _notifications = List.unmodifiable(received);
      _hasLoaded = true;
      _errors.clear();
      _responseErrors.clear();
    } catch (_) {
      if (!_isDisposed) {
        _errorMessage = currentL10n.notifLoadError;
      }
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  AppNotification? _find(String id) =>
      _notifications.where((n) => n.id == id).firstOrNull;

  Future<bool> markAsRead(String id) async {
    final notice = _find(id);
    if (_isDisposed ||
        _isLoading ||
        notice == null ||
        _reading.contains(id) ||
        _responding.contains(notice.requestId)) {
      return false;
    }
    if (notice.isRead) return true;
    _reading.add(id);
    _errors.remove(id);
    notifyListeners();
    try {
      await _repository.markAsRead(userId: userId, notificationId: id);
      if (_isDisposed) return false;
      _replaceWhere((n) => n.id == id, (n) => n.markRead());
      return true;
    } catch (_) {
      if (!_isDisposed) {
        _errors[id] = currentL10n.notifMarkReadError;
      }
      return false;
    } finally {
      if (!_isDisposed) {
        _reading.remove(id);
        notifyListeners();
      }
    }
  }

  /// Marks every unread notice of the current filter as read (Issue #373).
  ///
  /// Each notice is marked on its own: the backend's bulk route also marks
  /// reminders scheduled for later, which would then arrive already read.
  // TODO(DP-023): switch to one request if the bulk route skips future ones.
  Future<void> markAllAsRead() async {
    if (_isDisposed || _isLoading || _isMarkingAll) return;
    final ids = [
      for (final notice in visibleNotifications)
        if (!notice.isRead &&
            !_reading.contains(notice.id) &&
            !(notice.requestId != null &&
                _responding.contains(notice.requestId)))
          notice.id,
    ];
    if (ids.isEmpty) return;
    _isMarkingAll = true;
    _markAllError = null;
    _reading.addAll(ids);
    for (final id in ids) {
      _errors.remove(id);
    }
    notifyListeners();
    final read = <String>{};
    await Future.wait([
      for (final id in ids)
        _repository
            .markAsRead(userId: userId, notificationId: id)
            .then((_) => read.add(id), onError: (_) => false),
    ]);
    if (_isDisposed) return;
    _replaceWhere((n) => read.contains(n.id), (n) => n.markRead());
    if (read.length < ids.length) {
      _markAllError = currentL10n.notifMarkAllReadError;
    }
    _reading.removeAll(ids);
    _isMarkingAll = false;
    notifyListeners();
  }

  Future<void> respond(String id, {required bool accept}) async {
    final notice = _find(id);
    if (_isDisposed ||
        _isLoading ||
        notice == null ||
        isPersonBlocked(notice.person?.id) ||
        _reading.contains(id) ||
        notice.requestStatus != FriendRequestStatus.pending ||
        _responding.contains(notice.requestId)) {
      return;
    }
    final requestId = notice.requestId!;
    _responding.add(requestId);
    _responseErrors.remove(id);
    notifyListeners();
    try {
      final status = await _repository.respondToFriendRequest(
        userId: userId,
        requestId: requestId,
        accept: accept,
      );
      if (_isDisposed) return;
      if (status == FriendRequestStatus.pending) {
        throw StateError('Unconfirmed response.');
      }
      _replaceWhere(
        (n) => n.requestId == requestId,
        (n) => n.resolveRequest(status, markRead: friendshipRepository == null),
      );
    } catch (_) {
      if (!_isDisposed) {
        _responseErrors[id] = currentL10n.notifRespondError;
      }
    } finally {
      if (!_isDisposed) {
        _responding.remove(requestId);
        notifyListeners();
      }
    }
    // Acceptance and reading are separate server writes. A read failure must
    // never make a confirmed friendship appear to have failed.
    if (!_isDisposed &&
        _find(id)?.requestStatus != FriendRequestStatus.pending &&
        _find(id)?.isRead == false) {
      await markAsRead(id);
    }
  }

  void _replaceWhere(
    bool Function(AppNotification) matches,
    AppNotification Function(AppNotification) replace,
  ) {
    _notifications = List.unmodifiable(
      _notifications.map((n) => matches(n) ? replace(n) : n),
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_friendChanges?.cancel());
    unawaited(_blockChanges?.cancel());
    super.dispose();
  }
}
